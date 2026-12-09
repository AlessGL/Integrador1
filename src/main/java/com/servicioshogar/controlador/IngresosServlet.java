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
            BigDecimal totalBruto = BigDecimal.ZERO;
            BigDecimal totalComision = BigDecimal.ZERO;
            BigDecimal totalNeto = BigDecimal.ZERO;
            BigDecimal porCobrarNeto = BigDecimal.ZERO;
            List<Map<String, Object>> movimientos = new ArrayList<>();

            String sql = """
                SELECT p.referencia, p.importe, p.metodo, p.fecha_pago,
                       so.id AS solicitud_id, s.titulo AS servicio, u.nombre AS cliente,
                       so.saldo_pagado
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
                        BigDecimal bruto = rs.getBigDecimal("importe");
                        BigDecimal com = bruto.multiply(new BigDecimal("0.10")).setScale(2, RoundingMode.HALF_UP);
                        BigDecimal neto = bruto.subtract(com);
                        totalBruto = totalBruto.add(bruto);
                        totalComision = totalComision.add(com);
                        totalNeto = totalNeto.add(neto);

                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("referencia", rs.getString("referencia"));
                        m.put("bruto", bruto);
                        m.put("comision", com);
                        m.put("neto", neto);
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
                SELECT COALESCE(SUM((so.precio_acordado / 2) * 0.90), 0)
                FROM solicitudes so
                JOIN servicios s ON s.id = so.servicio_id
                JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
                WHERE pp.usuario_id = ? AND so.adelanto_pagado = TRUE AND so.saldo_pagado = FALSE
                """;
            try (PreparedStatement ps = c.prepareStatement(sqlPend)) {
                ps.setLong(1, usuarioId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        porCobrarNeto = rs.getBigDecimal(1).setScale(2, RoundingMode.HALF_UP);
                    }
                }
            }

            req.setAttribute("totalBruto", totalBruto);
            req.setAttribute("totalComision", totalComision);
            req.setAttribute("totalNeto", totalNeto);
            req.setAttribute("porCobrarNeto", porCobrarNeto);
            req.setAttribute("movimientos", movimientos);
            req.getRequestDispatcher("/WEB-INF/vistas/ingresos.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("No se pudieron cargar los ingresos.", e);
        }
    }
}
