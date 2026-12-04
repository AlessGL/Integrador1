
package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/boletas")
public class BoletasServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req,
                        HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession sesion = req.getSession(false);

        if (sesion == null ||
            sesion.getAttribute("usuarioId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        if (!"COMPRADOR".equals(sesion.getAttribute("rol"))) {
            resp.sendError(403,
                "Solo los compradores pueden consultar sus boletas.");
            return;
        }

        long usuarioId =
            (Long) sesion.getAttribute("usuarioId");

        List<Map<String, Object>> lista =
            new ArrayList<>();

        String sql =
            "SELECT b.numero_boleta, b.importe, " +
            "b.fecha_emision, so.id solicitud_id, " +
            "s.titulo, up.nombre proveedor, " +
            "u.nombre comprador " +
            "FROM boletas b " +
            "JOIN solicitudes so ON so.id = b.solicitud_id " +
            "JOIN servicios s ON s.id = so.servicio_id " +
            "JOIN usuarios u ON u.id = so.comprador_id " +
            "JOIN perfiles_proveedor pp " +
            "ON pp.id = s.proveedor_id " +
            "JOIN usuarios up ON up.id = pp.usuario_id " +
            "WHERE so.comprador_id = ? " +
            "ORDER BY b.fecha_emision DESC";

        try (Connection c = Conexion.obtenerConexion();
             PreparedStatement p = c.prepareStatement(sql)) {

            p.setLong(1, usuarioId);

            try (ResultSet rs = p.executeQuery()) {

                while (rs.next()) {
                    Map<String, Object> fila =
                        new HashMap<>();

                    fila.put("numero",
                        rs.getString("numero_boleta"));
                    fila.put("importe",
                        rs.getBigDecimal("importe"));
                    fila.put("fecha",
                        rs.getTimestamp("fecha_emision"));
                    fila.put("solicitud",
                        rs.getLong("solicitud_id"));
                    fila.put("servicio",
                        rs.getString("titulo"));
                    fila.put("proveedor",
                        rs.getString("proveedor"));
                    fila.put("comprador",
                        rs.getString("comprador"));

                    lista.add(fila);
                }
            }

            req.setAttribute("boletas", lista);

            req.getRequestDispatcher(
                "/WEB-INF/vistas/boletas.jsp"
            ).forward(req, resp);

        } catch (SQLException e) {
            throw new ServletException(
                "No se pudieron cargar las boletas.", e);
        }
    }
}
