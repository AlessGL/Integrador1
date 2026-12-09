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
            <nav>
                <a href="${pageContext.request.contextPath}/perfiles">Proveedores</a>
                <a href="${pageContext.request.contextPath}/servicios">Servicios</a>
                <% if ("COMPRADOR".equals(rol)) { %>
                <a href="${pageContext.request.contextPath}/solicitudes">Mis Solicitudes</a>
                <a href="${pageContext.request.contextPath}/boletas">Mis Boletas</a>
                <% } else if ("PROVEEDOR".equals(rol)) { %>
                <a href="${pageContext.request.contextPath}/solicitudes">Solicitudes</a>
                <a href="${pageContext.request.contextPath}/ingresos">Mis Ingresos</a>
                <a href="${pageContext.request.contextPath}/mi-perfil">Mi Perfil</a>
                <% } else if ("ADMIN".equals(rol)) { %>
                <a href="${pageContext.request.contextPath}/admin">Panel Admin</a>
                <% }%>
                <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
            </nav>
        </header>

        <main class="section">
            <span class="eyebrow">PANEL PERSONAL</span>
            <h1>Bienvenido, <%= esc(nombre)%></h1>
            <p class="muted">Tipo de cuenta: <strong><%= esc(rol)%></strong></p>

            <div class="grid">
                <article class="card">
                    <h3>Perfiles de proveedores</h3>
                    <p>Consulta especialidades, experiencia y puntuaciones reales de los técnicos.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/perfiles">Ver proveedores</a>
                </article>
                <article class="card">
                    <h3>Catálogo de servicios</h3>
                    <p>Explora servicios publicados por categoría o busca un trabajo específico.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/servicios">Explorar catálogo</a>
                </article>

                <% if ("PROVEEDOR".equals(rol)) { %>
                <article class="card">
                    <h3>Solicitudes y contraofertas</h3>
                    <p>Negocia presupuestos, inicia trabajos tras el adelanto del 50% y califica clientes.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/solicitudes">Gestionar solicitudes</a>
                </article>
                <article class="card">
                    <h3>Mis pagos e ingresos</h3>
                    <p>Revisa los adelantos del 50% cobrados, saldos pendientes y total ganado.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/ingresos">Ver mis ingresos</a>
                </article>
                <article class="card">
                    <h3>Mi perfil profesional</h3>
                    <p>Actualiza tus oficios, años de experiencia y comentario sobre tu trayectoria.</p>
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/mi-perfil">Editar mi perfil</a>
                </article>
                <article class="card">
                    <h3>Publicar un servicio</h3>
                    <p>Agrega una nueva oferta dentro de tus especialidades registradas.</p>
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/servicios#publicar">Publicar servicio</a>
                </article>
                <% } else if ("COMPRADOR".equals(rol)) { %>
                <article class="card">
                    <h3>Mis solicitudes y ofertas</h3>
                    <p>Negocia precios por turnos, paga en 2 partes (50% / 50%) y califica al proveedor.</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/solicitudes">Ver mis solicitudes</a>
                </article>
                <article class="card">
                    <h3>Mis boletas de pago</h3>
                    <p>Consulta e imprime tus comprobantes de adelanto (50%) y saldo final (50%).</p>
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
