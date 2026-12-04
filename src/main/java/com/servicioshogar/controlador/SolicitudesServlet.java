
package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/solicitudes")
public class SolicitudesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req,
                         HttpServletResponse resp)
            throws ServletException, IOException {

        // Verificar sesión
        HttpSession sesion = req.getSession(false);

        if (sesion == null ||
            sesion.getAttribute("usuarioId") == null) {

            resp.sendRedirect(
                req.getContextPath() + "/login.jsp"
            );
            return;
        }

        // Verificar que sea comprador
        if (!"COMPRADOR".equals(sesion.getAttribute("rol"))) {

            resp.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Solo los compradores pueden ver sus solicitudes."
            );
            return;
        }

        // Obtener ID del comprador
        Object idSesion = sesion.getAttribute("usuarioId");

        if (!(idSesion instanceof Number)) {
            resp.sendRedirect(
                req.getContextPath() + "/login.jsp"
            );
            return;
        }

        long compradorId = ((Number) idSesion).longValue();

        // Lista de solicitudes
        List<Map<String, Object>> solicitudes =
            new ArrayList<>();

        // Consulta SQL
        String sql =
            "SELECT so.id, " +
            "so.descripcion_problema, " +
            "so.direccion, " +
            "so.fecha_solicitada, " +
            "so.estado, " +
            "so.precio_acordado, " +
            "so.fecha_creacion, " +
            "se.titulo, " +
            "u.nombre AS proveedor " +
            "FROM solicitudes so " +
            "INNER JOIN servicios se " +
            "ON so.servicio_id = se.id " +
            "INNER JOIN perfiles_proveedor pp " +
            "ON se.proveedor_id = pp.id " +
            "INNER JOIN usuarios u " +
            "ON pp.usuario_id = u.id " +
            "WHERE so.comprador_id = ? " +
            "ORDER BY so.fecha_creacion DESC";

        try (Connection con = Conexion.obtenerConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setLong(1, compradorId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> fila =
                        new HashMap<>();

                    fila.put("id", rs.getLong("id"));

                    fila.put("titulo",
                        rs.getString("titulo"));

                    fila.put("proveedor",
                        rs.getString("proveedor"));

                    fila.put("problema",
                        rs.getString("descripcion_problema"));

                    fila.put("direccion",
                        rs.getString("direccion"));

                    fila.put("fecha",
                        rs.getTimestamp("fecha_solicitada"));

                    fila.put("estado",
                        rs.getString("estado"));

                    fila.put("precio",
                        rs.getBigDecimal("precio_acordado"));

                    solicitudes.add(fila);
                }
            }

            // Enviar solicitudes al JSP
            req.setAttribute("solicitudes", solicitudes);

            // Abrir vista
            req.getRequestDispatcher(
                "/WEB-INF/vistas/solicitudes.jsp"
            ).forward(req, resp);

        } catch (SQLException e) {

            throw new ServletException(
                "No se pudieron cargar tus solicitudes.",
                e
            );
        }
    }
}
