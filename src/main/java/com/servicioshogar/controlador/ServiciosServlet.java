package com.servicioshogar.controlador;

import com.servicioshogar.config.Conexion;
import com.servicioshogar.dao.ServicioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/servicios")
public class ServiciosServlet extends HttpServlet {

    private final ServicioDAO dao = new ServicioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("servicios", dao.listar(req.getParameter("q"), req.getParameter("categoria")));
            req.setAttribute("categorias", dao.categorias());

            HttpSession s = req.getSession(false);
            if (s != null && "PROVEEDOR".equals(s.getAttribute("rol")) && s.getAttribute("usuarioId") != null) {
                long uid = ((Number) s.getAttribute("usuarioId")).longValue();
                req.setAttribute("proveedorAprobado", esProveedorAprobado(uid));
                Map<String, Integer> misCats = obtenerMisCategoriasProveedor(uid);
                req.setAttribute("misCategorias", new ArrayList<>(misCats.keySet()));
                req.setAttribute("categoriaIds", misCats);
            } else {
                req.setAttribute("proveedorAprobado", false);
                req.setAttribute("misCategorias", Collections.emptyList());
                req.setAttribute("categoriaIds", Collections.emptyMap());
            }

            req.getRequestDispatcher("/WEB-INF/vistas/servicios.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("No se pudo cargar el catálogo.", ex);
        }
    }

    private boolean esProveedorAprobado(long usuarioId) throws SQLException {
        try (Connection c = Conexion.obtenerConexion(); PreparedStatement p = c.prepareStatement("SELECT verificacion FROM perfiles_proveedor WHERE usuario_id = ?")) {
            p.setLong(1, usuarioId);
            try (ResultSet r = p.executeQuery()) {
                return r.next() && "APROBADO".equals(r.getString(1));
            }
        }
    }

    private Map<String, Integer> obtenerMisCategoriasProveedor(long usuarioId) throws SQLException {
        Map<String, Integer> mapa = new LinkedHashMap<>();
        String sql = """
            SELECT c.id, c.nombre
            FROM categorias c
            JOIN proveedor_categorias pc ON pc.categoria_id = c.id
            JOIN perfiles_proveedor pp ON pp.id = pc.proveedor_id
            WHERE pp.usuario_id = ?
            ORDER BY c.nombre
            """;
        try (Connection c = Conexion.obtenerConexion(); PreparedStatement p = c.prepareStatement(sql)) {
            p.setLong(1, usuarioId);
            try (ResultSet r = p.executeQuery()) {
                while (r.next()) {
                    mapa.put(r.getString("nombre"), r.getInt("id"));
                }
            }
        }
        return mapa;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("usuarioId") == null
                || !"PROVEEDOR".equals(s.getAttribute("rol"))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Solo proveedores registrados pueden publicar servicios.");
            return;
        }
        req.setCharacterEncoding("UTF-8");
        try {
            long uid = ((Number) s.getAttribute("usuarioId")).longValue();
            if (!esProveedorAprobado(uid)) {
                resp.sendRedirect(req.getContextPath() + "/servicios?error=verificacion");
                return;
            }
            String titulo = req.getParameter("titulo");
            String descripcion = req.getParameter("descripcion");
            String cat = req.getParameter("categoriaId");
            String precio = req.getParameter("precio");

            if (titulo == null || titulo.isBlank() || descripcion == null || descripcion.isBlank()
                    || cat == null || precio == null || new java.math.BigDecimal(precio).signum() <= 0) {
                resp.sendRedirect(req.getContextPath() + "/servicios?error=datos");
                return;
            }

            int catId = Integer.parseInt(cat);
            Map<String, Integer> permitidas = obtenerMisCategoriasProveedor(uid);
            if (!permitidas.containsValue(catId)) {
                resp.sendRedirect(req.getContextPath() + "/servicios?error=perfil");
                return;
            }

            dao.crear(uid, catId, titulo.trim(), descripcion.trim(), new java.math.BigDecimal(precio));
            resp.sendRedirect(req.getContextPath() + "/servicios?publicado=ok");
        } catch (NumberFormatException ex) {
            resp.sendRedirect(req.getContextPath() + "/servicios?error=datos");
        } catch (SQLException ex) {
            throw new ServletException("No se pudo publicar el servicio.", ex);
        }
    }
}
