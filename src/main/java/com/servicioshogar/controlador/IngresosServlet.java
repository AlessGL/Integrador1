package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;

@WebServlet("/ingresos")
public class IngresosServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuarioId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        if (!"PROVEEDOR".equals(s.getAttribute("rol"))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Solo los proveedores pueden consultar sus ingresos.");
            return;
        }
        long usuarioId = ((Number) s.getAttribute("usuarioId")).longValue();

        try (Connection c = Conexion.obtenerConexion()) {
            BigDecimal totalCobrado = BigDecimal.ZERO;
            BigDecimal porCobrar = BigDecimal.ZERO;
            List<Map<String, Object>> movimientos = new ArrayList<>();

            String sql = """
                SELECT p.id, p.referencia, p.importe, p.metodo, p.fecha_pago,
                       so.id AS solicitud_id, s.titulo AS servicio, u.nombre AS cliente,
                       so.precio_acordado, so.adelanto_pagado, so.saldo_pagado
                FROM pagos p
                JOIN solicitudes so ON so.id = p.solicitud_id
                JOIN servicios s ON s.id = so.servicio_id
                JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                JOIN usuarios u ON u.id = so.comprador_id
                WHERE pp.usuario_id = ? AND p.estado = 'APROBADO'
                ORDER BY p.fecha_pago DESC
                """;

            try (PreparedStatement ps = c.prepareStatement(sql)) {
                ps.setLong(1, usuarioId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        BigDecimal imp = rs.getBigDecimal("importe");
                        totalCobrado = totalCobrado.add(imp);
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("referencia", rs.getString("referencia"));
                        m.put("importe", imp);
                        m.put("metodo", rs.getString("metodo"));
                        m.put("fecha", rs.getTimestamp("fecha_pago"));
                        m.put("solicitudId", rs.getLong("solicitud_id"));
                        m.put("servicio", rs.getString("servicio"));
                        m.put("cliente", rs.getString("cliente"));
                        m.put("completo", rs.getBoolean("saldo_pagado"));
                        movimientos.add(m);
                    }
                }
            }

            String sqlPend = """
                SELECT COALESCE(SUM(so.precio_acordado / 2), 0)
                FROM solicitudes so
                JOIN servicios s ON s.id = so.servicio_id
                JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                WHERE pp.usuario_id = ? AND so.adelanto_pagado = TRUE AND so.saldo_pagado = FALSE
                """;
            try (PreparedStatement ps = c.prepareStatement(sqlPend)) {
                ps.setLong(1, usuarioId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        porCobrar = rs.getBigDecimal(1);
                    }
                }
            }

            req.setAttribute("totalCobrado", totalCobrado);
            req.setAttribute("porCobrar", porCobrar);
            req.setAttribute("movimientos", movimientos);
            req.getRequestDispatcher("/WEB-INF/vistas/ingresos.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("No se pudieron cargar los ingresos.", e);
        }
    }
}
