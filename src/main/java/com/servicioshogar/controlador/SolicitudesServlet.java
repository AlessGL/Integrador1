package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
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
        long usuarioId = ((Number) s.getAttribute("usuarioId")).longValue();
        String rol = String.valueOf(s.getAttribute("rol"));

        try (Connection c = Conexion.obtenerConexion()) {
            List<Map<String, Object>> lista = new ArrayList<>();
            String sql = "PROVEEDOR".equals(rol)
                    ? """
                  SELECT so.id, s.titulo, u.nombre AS contraparte, u.telefono AS telefono_contraparte,
                         so.descripcion_problema, so.direccion, so.fecha_solicitada,
                         so.precio_acordado, so.monto_contraoferta, so.nota_contraoferta,
                         so.turno_negociacion, so.estado, so.adelanto_pagado, so.saldo_pagado,
                         COALESCE((SELECT ROUND(AVG(rc.puntuacion)::numeric, 1) FROM resenas_comprador rc WHERE rc.comprador_id = u.id), 0) AS rep_cliente,
                         (SELECT COUNT(*) FROM resenas_comprador rc WHERE rc.comprador_id = u.id) AS total_rep_cliente,
                         (SELECT rc.comentario FROM resenas_comprador rc WHERE rc.comprador_id = u.id ORDER BY rc.fecha DESC LIMIT 1) AS ultima_alerta_cliente,
                         EXISTS(SELECT 1 FROM resenas_comprador rc WHERE rc.solicitud_id = so.id) AS ya_califico_proveedor
                  FROM solicitudes so
                  JOIN servicios s ON s.id = so.servicio_id
                  JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                  JOIN usuarios u ON u.id = so.comprador_id
                  WHERE pp.usuario_id = ?
                  ORDER BY so.fecha_creacion DESC
                  """
                    : """
                  SELECT so.id, s.titulo, up.nombre AS contraparte, up.telefono AS telefono_contraparte,
                         so.descripcion_problema, so.direccion, so.fecha_solicitada,
                         so.precio_acordado, so.monto_contraoferta, so.nota_contraoferta,
                         so.turno_negociacion, so.estado, so.adelanto_pagado, so.saldo_pagado,
                         EXISTS(SELECT 1 FROM resenas r WHERE r.solicitud_id = so.id) AS ya_califico_comprador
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
                        BigDecimal precio = rs.getBigDecimal("precio_acordado");
                        BigDecimal mitad = precio.divide(new BigDecimal("2"), 2, RoundingMode.HALF_UP);
                        m.put("id", rs.getLong("id"));
                        m.put("titulo", rs.getString("titulo"));
                        m.put("contraparte", rs.getString("contraparte"));
                        m.put("telefono", rs.getString("telefono_contraparte"));
                        m.put("problema", rs.getString("descripcion_problema"));
                        m.put("direccion", rs.getString("direccion"));
                        m.put("fecha", rs.getTimestamp("fecha_solicitada"));
                        m.put("precio", precio);
                        m.put("mitad", mitad);
                        m.put("contraoferta", rs.getBigDecimal("monto_contraoferta"));
                        m.put("notaContraoferta", rs.getString("nota_contraoferta"));
                        m.put("turno", rs.getString("turno_negociacion"));
                        m.put("estado", rs.getString("estado"));
                        m.put("adelantoPagado", rs.getBoolean("adelanto_pagado"));
                        m.put("saldoPagado", rs.getBoolean("saldo_pagado"));
                        if ("PROVEEDOR".equals(rol)) {
                            m.put("repCliente", rs.getDouble("rep_cliente"));
                            m.put("totalRepCliente", rs.getInt("total_rep_cliente"));
                            m.put("ultimaAlerta", rs.getString("ultima_alerta_cliente"));
                            m.put("yaCalifico", rs.getBoolean("ya_califico_proveedor"));
                        } else {
                            m.put("yaCalifico", rs.getBoolean("ya_califico_comprador"));
                        }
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
        long usuarioId = ((Number) s.getAttribute("usuarioId")).longValue();
        String rol = String.valueOf(s.getAttribute("rol"));
        String accion = req.getParameter("accion");
        long solicitudId = Long.parseLong(req.getParameter("solicitudId"));

        try (Connection c = Conexion.obtenerConexion()) {
            if ("PROVEEDOR".equals(rol)) {
                if ("aceptar_oferta".equals(accion)) {
                    ejecutarUpdate(c,
                            "UPDATE solicitudes SET estado='ACEPTADA', monto_contraoferta=NULL, turno_negociacion='COMPRADOR' WHERE id=?",
                            solicitudId);
                } else if ("rechazar_oferta".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='RECHAZADA' WHERE id=?", solicitudId);
                } else if ("enviar_contraoferta".equals(accion)) {
                    BigDecimal nuevoMonto = new BigDecimal(req.getParameter("montoContraoferta"));
                    String nota = req.getParameter("notaContraoferta");
                    try (PreparedStatement p = c.prepareStatement(
                            "UPDATE solicitudes SET monto_contraoferta=?, nota_contraoferta=?, turno_negociacion='COMPRADOR' WHERE id=?")) {
                        p.setBigDecimal(1, nuevoMonto);
                        p.setString(2, nota == null ? "" : nota.trim());
                        p.setLong(3, solicitudId);
                        p.executeUpdate();
                    }
                } else if ("finalizar_servicio".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='FINALIZADA' WHERE id=?", solicitudId);
                } else if ("calificar_comprador".equals(accion)) {
                    int puntos = Integer.parseInt(req.getParameter("puntuacion"));
                    String comentario = req.getParameter("comentario");
                    guardarResenaComprador(c, solicitudId, usuarioId, puntos, comentario);
                }
            } else if ("COMPRADOR".equals(rol)) {
                if ("aceptar_contraoferta".equals(accion)) {
                    ejecutarUpdate(c,
                            "UPDATE solicitudes SET precio_acordado=monto_contraoferta, monto_contraoferta=NULL, estado='ACEPTADA' WHERE id=? AND monto_contraoferta IS NOT NULL",
                            solicitudId);
                } else if ("contraoferta_comprador".equals(accion)) {
                    BigDecimal nuevaOferta = new BigDecimal(req.getParameter("nuevaOferta"));
                    String nota = req.getParameter("notaOferta");
                    try (PreparedStatement p = c.prepareStatement(
                            "UPDATE solicitudes SET precio_acordado=?, monto_contraoferta=NULL, nota_contraoferta=?, turno_negociacion='PROVEEDOR' WHERE id=?")) {
                        p.setBigDecimal(1, nuevaOferta);
                        p.setString(2, nota == null ? "Nueva oferta del cliente" : nota.trim());
                        p.setLong(3, solicitudId);
                        p.executeUpdate();
                    }
                } else if ("cancelar".equals(accion)) {
                    ejecutarUpdate(c, "UPDATE solicitudes SET estado='CANCELADA' WHERE id=?", solicitudId);
                } else if ("pagar_adelanto".equals(accion)) {
                    String metodo = req.getParameter("metodo");
                    procesarPagoHito(c, solicitudId, usuarioId, metodo, true);
                    resp.sendRedirect(req.getContextPath() + "/boletas?pago=adelanto");
                    return;
                } else if ("pagar_saldo".equals(accion)) {
                    String metodo = req.getParameter("metodo");
                    procesarPagoHito(c, solicitudId, usuarioId, metodo, false);
                    resp.sendRedirect(req.getContextPath() + "/boletas?pago=saldo");
                    return;
                } else if ("calificar_proveedor".equals(accion)) {
                    int puntos = Integer.parseInt(req.getParameter("puntuacion"));
                    String comentario = req.getParameter("comentario");
                    guardarResenaProveedor(c, solicitudId, usuarioId, puntos, comentario);
                }
            }
            resp.sendRedirect(req.getContextPath() + "/solicitudes?ok=1");
        } catch (Exception e) {
            throw new ServletException("Error al procesar la acción en solicitudes.", e);
        }
    }

    private void ejecutarUpdate(Connection c, String sql, long id) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setLong(1, id);
            p.executeUpdate();
        }
    }

    private void procesarPagoHito(Connection c, long solicitudId, long compradorId, String metodo, boolean esAdelanto) throws SQLException {
        if (metodo == null || metodo.isBlank()) {
            metodo = "TARJETA";
        }
        c.setAutoCommit(false);
        try {
            BigDecimal total;
            try (PreparedStatement p = c.prepareStatement(
                    "SELECT precio_acordado FROM solicitudes WHERE id=? AND comprador_id=?")) {
                p.setLong(1, solicitudId);
                p.setLong(2, compradorId);
                try (ResultSet rs = p.executeQuery()) {
                    if (!rs.next()) {
                        throw new SQLException("Solicitud no encontrada.");
                    }
                    total = rs.getBigDecimal(1);
                }
            }
            BigDecimal mitad = total.divide(new BigDecimal("2"), 2, RoundingMode.HALF_UP);
            BigDecimal montoPagar = esAdelanto ? mitad : total.subtract(mitad);
            String concepto = esAdelanto ? "PAGO 1: ADELANTO (50%)" : "PAGO 2: SALDO FINAL (50%)";
            String sufijo = esAdelanto ? "-A" : "-B";

            String ref = "PAG-" + System.currentTimeMillis();
            try (PreparedStatement p = c.prepareStatement(
                    "INSERT INTO pagos(solicitud_id, comprador_id, importe, metodo, estado, referencia) VALUES(?,?,?,?,'APROBADO',?)")) {
                p.setLong(1, solicitudId);
                p.setLong(2, compradorId);
                p.setBigDecimal(3, montoPagar);
                p.setString(4, metodo);
                p.setString(5, ref);
                p.executeUpdate();
            }

            String numBoleta = "B001-" + String.format("%06d", solicitudId) + sufijo;
            try (PreparedStatement p = c.prepareStatement(
                    "INSERT INTO boletas(solicitud_id, numero_boleta, importe, concepto) VALUES(?,?,?,?) ON CONFLICT (numero_boleta) DO NOTHING")) {
                p.setLong(1, solicitudId);
                p.setString(2, numBoleta);
                p.setBigDecimal(3, montoPagar);
                p.setString(4, concepto);
                p.executeUpdate();
            }

            String updateSol = esAdelanto
                    ? "UPDATE solicitudes SET adelanto_pagado=TRUE, pagado=TRUE, estado='EN_PROCESO' WHERE id=?"
                    : "UPDATE solicitudes SET saldo_pagado=TRUE WHERE id=?";
            ejecutarUpdate(c, updateSol, solicitudId);

            c.commit();
        } catch (SQLException ex) {
            c.rollback();
            throw ex;
        } finally {
            c.setAutoCommit(true);
        }
    }

    private void guardarResenaProveedor(Connection c, long solicitudId, long compradorId, int puntos, String comentario) throws SQLException {
        String sql = """
            INSERT INTO resenas(solicitud_id, comprador_id, proveedor_id, puntuacion, comentario)
            SELECT so.id, ?, s.proveedor_id, ?, ?
            FROM solicitudes so JOIN servicios s ON s.id = so.servicio_id
            WHERE so.id = ? AND so.comprador_id = ?
            ON CONFLICT (solicitud_id) DO NOTHING
            """;
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setLong(1, compradorId);
            p.setInt(2, Math.max(1, Math.min(5, puntos)));
            p.setString(3, comentario == null ? "" : comentario.trim());
            p.setLong(4, solicitudId);
            p.setLong(5, compradorId);
            p.executeUpdate();
        }
    }

    private void guardarResenaComprador(Connection c, long solicitudId, long usuarioProveedorId, int puntos, String comentario) throws SQLException {
        String sql = """
            INSERT INTO resenas_comprador(solicitud_id, proveedor_id, comprador_id, puntuacion, comentario)
            SELECT so.id, pp.id, so.comprador_id, ?, ?
            FROM solicitudes so
            JOIN servicios s ON s.id = so.servicio_id
            JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
            WHERE so.id = ? AND pp.usuario_id = ?
            ON CONFLICT (solicitud_id) DO NOTHING
            """;
        try (PreparedStatement p = c.prepareStatement(sql)) {
            p.setInt(1, Math.max(1, Math.min(5, puntos)));
            p.setString(2, comentario == null ? "" : comentario.trim());
            p.setLong(3, solicitudId);
            p.setLong(4, usuarioProveedorId);
            p.executeUpdate();
        }
    }
}
