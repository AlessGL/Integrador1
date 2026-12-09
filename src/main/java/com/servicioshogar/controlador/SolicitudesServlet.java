package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

@WebServlet("/solicitudes")
public class SolicitudesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuarioId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        long usuarioId = (Long) s.getAttribute("usuarioId");
        String rol = String.valueOf(s.getAttribute("rol"));

        try (Connection c = Conexion.obtenerConexion()) {
            List<Map<String, Object>> lista = new ArrayList<>();
            String sql = "PROVEEDOR".equals(rol)
                    ? """
                  SELECT so.id, s.titulo, u.nombre AS contraparte, so.descripcion_problema,
                         so.direccion, so.fecha_solicitada, so.precio_acordado,
                         so.monto_contraoferta, so.nota_contraoferta, so.estado, so.pagado
                  FROM solicitudes so
                  JOIN servicios s ON s.id = so.servicio_id
                  JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                  JOIN usuarios u ON u.id = so.comprador_id
                  WHERE pp.usuario_id = ?
                  ORDER BY so.fecha_creacion DESC
                  """
                    : """
                  SELECT so.id, s.titulo, up.nombre AS contraparte, so.descripcion_problema,
                         so.direccion, so.fecha_solicitada, so.precio_acordado,
                         so.monto_contraoferta, so.nota_contraoferta, so.estado, so.pagado
                  FROM solicitudes so
                  JOIN servicios s ON s.id = so.servicio_id
                  JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                  JOIN usuarios up ON up.id = pp.usuario_id
                  WHERE so.comprador_id = ?
                  ORDER BY so.fecha_creacion DESC
                  """;

            try (PreparedStatement p = c.prepareStatement(sql)) {
                p.setLong(1, usuarioId);
                try (ResultSet rs = p.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("id", rs.getLong("id"));
                        m.put("titulo", rs.getString("titulo"));
                        m.put("contraparte", rs.getString("contraparte"));
                        m.put("problema", rs.getString("descripcion_problema"));
                        m.put("direccion", rs.getString("direccion"));
                        m.put("fecha", rs.getTimestamp("fecha_solicitada"));
                        m.put("precio", rs.getBigDecimal("precio_acordado"));
                        m.put("contraoferta", rs.getBigDecimal("monto_contraoferta"));
                        m.put("notaContraoferta", rs.getString("nota_contraoferta"));
                        m.put("estado", rs.getString("estado"));
                        m.put("pagado", rs.getBoolean("pagado"));
                        lista.add(m);
                    }
                }
            }
            req.setAttribute("solicitudes", lista);
            req.getRequestDispatcher("/WEB-INF/vistas/solicitudes.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Error al cargar solicitudes.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuarioId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        long usuarioId = (Long) s.getAttribute("usuarioId");
        String rol = String.valueOf(s.getAttribute("rol"));
        String accion = req.getParameter("accion");
        long solicitudId = Long.parseLong(req.getParameter("solicitudId"));

        try (Connection c = Conexion.obtenerConexion()) {
            if ("PROVEEDOR".equals(rol)) {
                if ("aceptar_oferta".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='ACEPTADA', monto_contraoferta=NULL WHERE id=?", solicitudId);
                } else if ("rechazar_oferta".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='RECHAZADA' WHERE id=?", solicitudId);
                } else if ("enviar_contraoferta".equals(accion)) {
                    BigDecimal nuevoMonto = new BigDecimal(req.getParameter("montoContraoferta"));
                    String nota = req.getParameter("notaContraoferta");
                    try (PreparedStatement p = c.prepareStatement(
                            "UPDATE solicitudes SET monto_contraoferta=?, nota_contraoferta=? WHERE id=?")) {
                        p.setBigDecimal(1, nuevoMonto);
                        p.setString(2, nota == null ? "" : nota.trim());
                        p.setLong(3, solicitudId);
                        p.executeUpdate();
                    }
                } else if ("finalizar_servicio".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='FINALIZADA' WHERE id=?", solicitudId);
                }
            } else if ("COMPRADOR".equals(rol)) {
                if ("aceptar_contraoferta".equals(accion)) {
                    ejecutarUpdate(c,
                            "UPDATE solicitudes SET precio_acordado=monto_contraoferta, monto_contraoferta=NULL, estado='ACEPTADA' WHERE id=? AND monto_contraoferta IS NOT NULL",
                            solicitudId);
                } else if ("cancelar".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='CANCELADA' WHERE id=?", solicitudId);
                } else if ("pagar_servicio".equals(accion)) {
                    String metodo = req.getParameter("metodo");
                    if (metodo == null || metodo.isBlank()) {
                        metodo = "TARJETA";
                    }
                    procesarPagoYBoleta(c, solicitudId, usuarioId, metodo);
                    resp.sendRedirect(req.getContextPath() + "/boletas?pago=ok");
                    return;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/solicitudes?ok=1");
        } catch (Exception e) {
            throw new ServletException("Error al actualizar la solicitud.", e);
        }
    }

    private void ejecutarUpdate(Connection c, String sql, long id) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setLong(1, id);
            p.executeUpdate();
        }
    }

    private void procesarPagoYBoleta(Connection c, long solicitudId, long compradorId, String metodo) throws SQLException {
        c.setAutoCommit(false);
        try {
            BigDecimal importe;
            try (PreparedStatement p = c.prepareStatement(
                    "SELECT precio_acordado FROM solicitudes WHERE id=? AND comprador_id=?")) {
                p.setLong(1, solicitudId);
                p.setLong(2, compradorId);
                try (ResultSet rs = p.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("Solicitud no encontrada.");
                    }
                    importe = rs.getBigDecimal(1);
                }
            }

            String ref = "PAG-" + System.currentTimeMillis();
            try (PreparedStatement p = c.prepareStatement(
                    "INSERT INTO pagos(solicitud_id, comprador_id, importe, metodo, estado, referencia) VALUES(?,?,?,?,'APROBADO',?)")) {
                p.setLong(1, solicitudId);
                p.setLong(2, compradorId);
                p.setBigDecimal(3, importe);
                p.setString(4, metodo);
                p.setString(5, ref);
                p.executeUpdate();
            }

            String numBoleta = "B001-" + String.format("%06d", solicitudId);
            try (PreparedStatement p = c.prepareStatement(
                    "INSERT INTO boletas(solicitud_id, numero_boleta, importe) VALUES(?,?,?) ON CONFLICT (solicitud_id) DO NOTHING")) {
                p.setLong(1, solicitudId);
                p.setString(2, numBoleta);
                p.setBigDecimal(3, importe);
                p.executeUpdate();
            }

            try (PreparedStatement p = c.prepareStatement(
                    "UPDATE solicitudes SET pagado=TRUE, estado='EN_PROCESO' WHERE id=?")) {
                p.setLong(1, solicitudId);
                p.executeUpdate();
            }

            c.commit();
        } catch (SQLException ex) {
            c.rollback();
            throw ex;
        } finally {
            c.setAutoCommit(true);
        }
    }
}
