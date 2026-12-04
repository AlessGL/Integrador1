package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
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
            // 1. KPIs
            req.setAttribute("totalCompradores", contar(c,
                    "SELECT COUNT(*) FROM usuarios WHERE rol = 'COMPRADOR'"));
            req.setAttribute("compradoresContratando", contar(c,
                    "SELECT COUNT(DISTINCT comprador_id) FROM solicitudes"));
            req.setAttribute("compradoresConcretados", contar(c,
                    "SELECT COUNT(DISTINCT comprador_id) FROM solicitudes WHERE estado IN ('ACEPTADA','EN_PROCESO','FINALIZADA')"));

            req.setAttribute("provTrabajando", contar(c,
                    "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'APROBADO' AND disponibilidad = TRUE"));
            req.setAttribute("provEsperando", contar(c,
                    "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'PENDIENTE'"));
            req.setAttribute("provNoDisponibles", contar(c,
                    "SELECT COUNT(*) FROM perfiles_proveedor WHERE verificacion = 'APROBADO' AND disponibilidad = FALSE"));

            req.setAttribute("totalIngresos", sumarIngresos(c));

            // 2. Datos para Gráficos
            req.setAttribute("estadosSolicitudes", agrupar(c,
                    "SELECT estado, COUNT(*) AS total FROM solicitudes GROUP BY estado ORDER BY total DESC"));
            req.setAttribute("demandaCategorias", agrupar(c,
                    """
                SELECT cat.nombre, COUNT(sol.id) AS total
                FROM categorias cat
                LEFT JOIN servicios srv ON srv.categoria_id = cat.id
                LEFT JOIN solicitudes sol ON sol.servicio_id = srv.id
                GROUP BY cat.nombre
                ORDER BY total DESC
                """));

            // 3. Listas para Gestión Administrativa
            req.setAttribute("proveedoresGestion", listarProveedores(c));
            req.setAttribute("usuariosGestion", listarUsuarios(c));
            req.setAttribute("categoriasGestion", listarCategorias(c));
            req.setAttribute("serviciosGestion", listarServicios(c));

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
                String estado = req.getParameter("estado"); // APROBADO o RECHAZADO
                try (PreparedStatement p = c.prepareStatement(
                        "UPDATE perfiles_proveedor SET verificacion = ? WHERE id = ?")) {
                    p.setString(1, estado);
                    p.setLong(2, perfilId);
                    p.executeUpdate();
                }
            } else if ("estado_usuario".equals(accion)) {
                long usuarioId = Long.parseLong(req.getParameter("usuarioId"));
                String estado = req.getParameter("estado"); // ACTIVO o BLOQUEADO
                try (PreparedStatement p = c.prepareStatement(
                        "UPDATE usuarios SET estado = ? WHERE id = ? AND rol <> 'ADMIN'")) {
                    p.setString(1, estado);
                    p.setLong(2, usuarioId);
                    p.executeUpdate();
                }
            } else if ("crear_categoria".equals(accion)) {
                String nombre = req.getParameter("nombre");
                if (nombre != null && !nombre.isBlank()) {
                    try (PreparedStatement p = c.prepareStatement(
                            "INSERT INTO categorias (nombre) VALUES (?) ON CONFLICT (nombre) DO NOTHING")) {
                        p.setString(1, nombre.trim());
                        p.executeUpdate();
                    }
                }
            } else if ("toggle_servicio".equals(accion)) {
                long servicioId = Long.parseLong(req.getParameter("servicioId"));
                boolean activo = Boolean.parseBoolean(req.getParameter("activo"));
                try (PreparedStatement p = c.prepareStatement(
                        "UPDATE servicios SET activo = ? WHERE id = ?")) {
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

    private BigDecimal sumarIngresos(Connection c) throws SQLException {
        String sql = "SELECT COALESCE(SUM(precio_acordado), 0) FROM solicitudes WHERE estado IN ('ACEPTADA','EN_PROCESO','FINALIZADA')";
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            return r.next() ? r.getBigDecimal(1) : BigDecimal.ZERO;
        }
    }

    private Map<String, Integer> agrupar(Connection c, String sql) throws SQLException {
        Map<String, Integer> map = new LinkedHashMap<>();
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
            while (r.next()) {
                map.put(r.getString(1), r.getInt(2));
            }
        }
        return map;
    }

    private List<Map<String, Object>> listarProveedores(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = """
            SELECT pp.id, u.nombre, u.correo, pp.experiencia_anios, pp.tarifa_referencial, pp.verificacion
            FROM perfiles_proveedor pp
            JOIN usuarios u ON u.id = pp.usuario_id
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

    private List<Map<String, Object>> listarUsuarios(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, nombre, correo, rol, estado FROM usuarios WHERE rol <> 'ADMIN' ORDER BY id DESC LIMIT 20";
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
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

    private List<Map<String, Object>> listarCategorias(Connection c) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, nombre FROM categorias ORDER BY nombre";
        try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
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
            ORDER BY s.id DESC LIMIT 20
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

}
