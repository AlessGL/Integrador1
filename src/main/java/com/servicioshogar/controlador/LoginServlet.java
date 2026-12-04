package com.servicioshogar.controlador;

import com.servicioshogar.dao.UsuarioDAO;
import com.servicioshogar.modelo.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import org.mindrot.jbcrypt.BCrypt;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Locale;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UsuarioDAO dao = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.getRequestDispatcher("/WEB-INF/vistas/login.jsp")
           .forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String correo = req.getParameter("correo");
        String pass = req.getParameter("password");

        if (correo == null || pass == null ||
                correo.isBlank() || pass.isBlank()) {

            resp.sendRedirect(req.getContextPath() + "/login?error=1");
            return;
        }

        try {
            Usuario u = dao.buscarPorCorreo(
                    correo.trim().toLowerCase(Locale.ROOT)
            );

            boolean ok = u != null
                    && u.getPasswordHash() != null
                    && BCrypt.checkpw(pass, u.getPasswordHash())
                    && "ACTIVO".equals(u.getEstado());

            if (!ok) {
                resp.sendRedirect(req.getContextPath() + "/login?error=1");
                return;
            }

            HttpSession old = req.getSession(false);

            if (old != null) {
                old.invalidate();
            }

            HttpSession ses = req.getSession(true);

            ses.setAttribute("usuarioId", u.getId());
            ses.setAttribute("nombre", u.getNombre());
            ses.setAttribute("rol", u.getRol());
            ses.setMaxInactiveInterval(1800);

            if ("ADMIN".equals(u.getRol())) {
                resp.sendRedirect(req.getContextPath() + "/admin");
            } else {
                resp.sendRedirect(req.getContextPath() + "/panel");
            }

        } catch (SQLException ex) {
            throw new ServletException(
                    "Error al consultar el usuario en Supabase.",
                    ex
            );
        }
    }
}
