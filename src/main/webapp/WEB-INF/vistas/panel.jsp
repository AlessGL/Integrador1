<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    String nombre = (String) session.getAttribute("nombre");
    String rol = (String) session.getAttribute("rol");
    if (nombre == null || rol == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Mi panel | ServiciosHogar</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="${pageContext.request.contextPath}/panel"><span class="logo-icon">S</span>ServiciosHogar</a>
            <div>Hola, <strong><%= esc(nombre)%></strong> · <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a></div>
        </header>
        <main class="section">
            <span class="eyebrow">PANEL PERSONAL</span>
            <h1>Bienvenido, <%= esc(nombre)%></h1>
            <p class="muted">Tipo de cuenta: <strong><%= esc(rol)%></strong></p>

            <div class="grid">
                <article class="card">
                    <h3>Perfiles de proveedores</h3>
                    <p>Consulta especialidades, experiencia y puntuaciones para comparar opciones.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/perfiles">Ver proveedores</a>
                </article>
                <article class="card">
                    <h3>Catálogo de servicios</h3>
                    <p>Busca servicios publicados por proveedores.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/servicios">Explorar catálogo</a>
                </article>

                <% if ("PROVEEDOR".equals(rol)) { %>
                <article class="card">
                    <h3>Mi perfil profesional</h3>
                    <p>Selecciona tus oficios, años de experiencia y comentario sobre tu trayectoria.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/mi-perfil">Editar mi perfil</a>
                </article>
                <article class="card">
                    <h3>Solicitudes y ofertas recibidas</h3>
                    <p>Acepta ofertas de clientes, envía contraofertas y finaliza trabajos.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/solicitudes">Gestionar solicitudes</a>
                </article>
                <article class="card">
                    <h3>Publicar un servicio</h3>
                    <p>Agrega una nueva oferta al catálogo.</p>
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/servicios#publicar">Publicar servicio</a>
                </article>
                <% } else if ("COMPRADOR".equals(rol)) { %>
                <article class="card">
                    <h3>Mis solicitudes y ofertas</h3>
                    <p>Revisa contraofertas de proveedores y realiza el pago de tus servicios.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/solicitudes">Ver mis solicitudes</a>
                </article>
                <article class="card">
                    <h3>Mis boletas de pago</h3>
                    <p>Consulta e imprime los comprobantes de tus servicios contratados.</p>
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/boletas">Ver mis boletas</a>
                </article>
                <% } else if ("ADMIN".equals(rol)) { %>
                <article class="card">
                    <h3>Panel de Administración</h3>
                    <p>Estadísticas generales, verificación de proveedores y control de usuarios.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin">Ir al centro de control</a>
                </article>
                <% }%>
            </div>
        </main>
    </body>
</html>
