package com.servicioshogar.controlador;

import com.servicioshogar.dao.PerfilProveedorDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;

@WebServlet("/perfiles")
public class PerfilesServlet extends HttpServlet {
    private final PerfilProveedorDAO dao = new PerfilProveedorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("perfiles", dao.listar());
        } catch (SQLException e) {
            e.printStackTrace();
            getServletContext().log("No se pudieron cargar los perfiles de proveedores", e);
            req.setAttribute("perfiles", Collections.emptyList());
            req.setAttribute("errorPerfiles",
                "Error de base de datos: " + e.getMessage());
        }
        req.getRequestDispatcher("/WEB-INF/vistas/perfiles.jsp").forward(req, resp);
    }
}
