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

@WebServlet("/admin")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!esAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login?error=acceso");
            return;
        }

        try (Connection c = Conexion.obtenerConexion()) {
            BigDecimal gmvPagado = sumar(c, "SELECT COALESCE(SUM(importe), 0) FROM pagos WHERE estado = 'APROBADO'");
            BigDecimal gananciaPlataforma = gmvPagado.multiply(new BigDecimal("0.10")).setScale(2, RoundingMode.HALF_UP);

            req.setAttribute("gmvPagado", gmvPagado);
            req.setAttribute("gananciaPlataforma", gananciaPlataforma);
            req.setAttribute("totalCompradores", contar(c, "SELECT COUNT(*) FROM usuarios WHERE rol = 'COMPRADOR'"));
            req.setAttribute("compradoresContratando", contar(c, "SELECT COUNT(DISTINCT comprador_id) FROM solicitudes"));
            req.setAttribute("compradoresConcretados", contar(c, "SELECT COUNT(DISTINCT comprador_id) FROM solicitudes WHERE adelanto_pagado = TRUE"));

            req.setAttribute("provTrabajando", contar(c, "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'APROBADO' AND disponibilidad = TRUE"));
            req.setAttribute("provEsperando", contar(c, "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'PENDIENTE'"));
            req.setAttribute("provNoDisponibles", contar(c, "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'APROBADO' AND disponibilidad = FALSE"));

            req.setAttribute("estadosSolicitudes", agruparInt(c, "SELECT estado, COUNT(*) FROM solicitudes GROUP BY estado ORDER BY 2 DESC"));
            req.setAttribute("topSolicitados", agruparInt(c,
                    """
                SELECT s.titulo, COUNT(so.id) AS total
                FROM servicios s
                LEFT JOIN solicitudes so ON so.servicio_id = s.id
                GROUP BY s.id, s.titulo
                ORDER BY total DESC, s.titulo LIMIT 5
                """));
            req.setAttribute("topRemunerados", agruparDecimal(c,
                    """
                SELECT cat.nombre, COALESCE(SUM(p.importe), 0) AS total
                FROM categorias cat
                LEFT JOIN servicios s ON s.categoria_id = cat.id
                LEFT JOIN solicitudes so ON so.servicio_id = s.id
                LEFT JOIN pagos p ON p.solicitud_id = so.id AND p.estado = 'APROBADO'
                GROUP BY cat.id, cat.nombre
                ORDER BY total DESC, cat.nombre
                """));
            req.setAttribute("finanzasCategoria", agruparDecimal(c,
                    """
                SELECT cat.nombre, COALESCE(SUM(p.importe), 0) AS total
                FROM categorias cat
                LEFT JOIN servicios s ON s.categoria_id = cat.id
                LEFT JOIN solicitudes so ON so.servicio_id = s.id
                LEFT JOIN pagos p ON p.solicitud_id = so.id AND p.estado = 'APROBADO'
                GROUP BY cat.nombre
                ORDER BY total DESC
                """));

            req.setAttribute("proveedoresGestion", listarProveedores(c));
            req.setAttribute("transaccionesGestion", listarTransacciones(c));
            req.setAttribute("categoriasGestion", listarCategorias(c));
            req.setAttribute("serviciosGestion", listarServicios(c));
            req.setAttribute("usuariosGestion", listarUsuarios(c));

            req.getRequestDispatcher("/WEB-INF/vistas/admin.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Error al cargar panel de administrador.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!esAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        req.setCharacterEncoding("UTF-8");
        String accion = req.getParameter("accion");

        try (Connection c = Conexion.obtenerConexion()) {
            if ("verificar_proveedor".equals(accion)) {
                long perfilId = Long.parseLong(req.getParameter("perfilId"));
                String estado = req.getParameter("estado");
                try (PreparedStatement p = c.prepareStatement("UPDATE perfiles_proveedor SET verificacion = ? WHERE id = ?")) {
                    p.setString(1, estado);
                    p.setLong(2, perfilId);
                    p.executeUpdate();
                }
            } else if ("estado_usuario".equals(accion)) {
                long usuarioId = Long.parseLong(req.getParameter("usuarioId"));
                String estado = req.getParameter("estado");
                try (PreparedStatement p = c.prepareStatement("UPDATE usuarios SET estado = ? WHERE id = ? AND rol <> 'ADMIN'")) {
                    p.setString(1, estado);
                    p.setLong(2, usuarioId);
                    p.executeUpdate();
                }
            } else if ("crear_categoria".equals(accion)) {
                String nombre = req.getParameter("nombre");
                if (nombre != null && !nombre.isBlank()) {
                    try (PreparedStatement p = c.prepareStatement("INSERT INTO categorias (nombre) VALUES (?) ON CONFLICT (nombre) DO NOTHING")) {
                        p.setString(1, nombre.trim());
                        p.executeUpdate();
                    }
                }
            } else if ("toggle_servicio".equals(accion)) {
                long servicioId = Long.parseLong(req.getParameter("servicioId"));
                boolean activo = Boolean.parseBoolean(req.getParameter("activo"));
                try (PreparedStatement p = c.prepareStatement("UPDATE servicios SET activo = ? WHERE id = ?")) {
                    p.setBoolean(1, activo);
                    p.setLong(2, servicioId);
                    p.executeUpdate();
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin?ok=1");
        } catch (SQLException e) {
            throw new ServletException("Error al procesar acción administrativa.", e);
        }
    }

    private boolean esAdmin(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return s != null && "ADMIN".equals(s.getAttribute("rol"));
    }

    private int contar(Connection c, String sql) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            return r.next() ? r.getInt(1) : 0;
        }
    }

    private BigDecimal sumar(Connection c, String sql) throws SQLException {
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            return r.next() ? r.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    private Map<String, Integer> agruparInt(Connection c, String sql) throws SQLException {
        Map<String, Integer> map = new LinkedHashMap<>();
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                map.put(r.getString(1), r.getInt(2));
            }
        }
        return map;
    }

    private Map<String, BigDecimal> agruparDecimal(Connection c, String sql) throws SQLException {
        Map<String, BigDecimal> map = new LinkedHashMap<>();
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                map.put(r.getString(1), r.getBigDecimal(2));
            }
        }
        return map;
    }

    private List<Map<String, Object>> listarProveedores(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT pp.id, u.nombre, u.correo, pp.experiencia_anios, pp.tarifa_referencial, pp.verificacion
            FROM perfiles_proveedor pp JOIN usuarios u ON u.id = pp.usuario_id
            ORDER BY CASE WHEN pp.verificacion = 'PENDIENTE' THEN 0 ELSE 1 END, pp.id DESC
            """;
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", r.getLong("id"));
                m.put("nombre", r.getString("nombre"));
                m.put("correo", r.getString("correo"));
                m.put("experiencia", r.getInt("experiencia_anios"));
                m.put("tarifa", r.getBigDecimal("tarifa_referencial"));
                m.put("verificacion", r.getString("verificacion"));
                list.add(m);
            }
        }
        return list;
    }

    private List<Map<String, Object>> listarTransacciones(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT p.referencia, p.fecha_pago, p.importe, p.metodo, s.titulo AS servicio,
                   uc.nombre AS comprador, up.nombre AS proveedor
            FROM pagos p
            JOIN solicitudes so ON so.id = p.solicitud_id
            JOIN servicios s ON s.id = so.servicio_id
            JOIN usuarios uc ON uc.id = p.comprador_id
            JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
            JOIN usuarios up ON up.id = pp.usuario_id
            WHERE p.estado = 'APROBADO'
            ORDER BY p.fecha_pago DESC LIMIT 30
            """;
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                BigDecimal imp = r.getBigDecimal("importe");
                BigDecimal com = imp.multiply(new BigDecimal("0.10")).setScale(2, RoundingMode.HALF_UP);
                Map<String, Object> m = new HashMap<>();
                m.put("referencia", r.getString("referencia"));
                m.put("fecha", r.getTimestamp("fecha_pago"));
                m.put("importe", imp);
                m.put("comision", com);
                m.put("netoProveedor", imp.subtract(com));
                m.put("metodo", r.getString("metodo"));
                m.put("servicio", r.getString("servicio"));
                m.put("comprador", r.getString("comprador"));
                m.put("proveedor", r.getString("proveedor"));
                list.add(m);
            }
        }
        return list;
    }

    private List<Map<String, Object>> listarCategorias(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (PreparedStatement p = c.prepareStatement("SELECT id, nombre FROM categorias ORDER BY nombre"); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", r.getLong("id"));
                m.put("nombre", r.getString("nombre"));
                list.add(m);
            }
        }
        return list;
    }

    private List<Map<String, Object>> listarServicios(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT s.id, s.titulo, s.precio, s.activo, u.nombre AS proveedor, cat.nombre AS categoria
            FROM servicios s
            JOIN perfiles_proveedor pp ON pp.id = s.proveedor_id
            JOIN usuarios u ON u.id = pp.usuario_id
            JOIN categorias cat ON cat.id = s.categoria_id
            ORDER BY s.id DESC LIMIT 30
            """;
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", r.getLong("id"));
                m.put("titulo", r.getString("titulo"));
                m.put("precio", r.getBigDecimal("precio"));
                m.put("activo", r.getBoolean("activo"));
                m.put("proveedor", r.getString("proveedor"));
                m.put("categoria", r.getString("categoria"));
                list.add(m);
            }
        }
        return list;
    }

    private List<Map<String, Object>> listarUsuarios(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (PreparedStatement p = c.prepareStatement("SELECT id, nombre, correo, rol, estado FROM usuarios WHERE rol <> 'ADMIN' ORDER BY id DESC LIMIT 30"); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", r.getLong("id"));
                m.put("nombre", r.getString("nombre"));
                m.put("correo", r.getString("correo"));
                m.put("rol", r.getString("rol"));
                m.put("estado", r.getString("estado"));
                list.add(m);
            }
        }
        return list;
    }
}
