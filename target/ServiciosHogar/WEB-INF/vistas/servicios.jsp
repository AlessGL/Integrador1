<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*,java.math.BigDecimal" %>
<%!
private String esc(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
}
private String valor(Object o) { return o == null ? "" : esc(String.valueOf(o)); }
%>
<%
List<String> cats = (List<String>) request.getAttribute("categorias");
List<String> misCats = (List<String>) request.getAttribute("misCategorias");
Map<String, Integer> categoriaIds = (Map<String, Integer>) request.getAttribute("categoriaIds");
boolean proveedorAprobado = Boolean.TRUE.equals(request.getAttribute("proveedorAprobado"));
String selected = request.getParameter("categoria");
String q = request.getParameter("q");
List<Map<String, Object>> lista = (List<Map<String, Object>>) request.getAttribute("servicios");
String rol = (String) session.getAttribute("rol");
Object usuarioId = session.getAttribute("usuarioId");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Servicios | ServiciosHogar</title>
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
            <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
        <% } else if ("PROVEEDOR".equals(rol)) { %>
            <a href="${pageContext.request.contextPath}/solicitudes">Solicitudes</a>
            <a href="${pageContext.request.contextPath}/ingresos">Mis Ingresos</a>
            <a href="${pageContext.request.contextPath}/mi-perfil">Mi Perfil</a>
            <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
        <% } else if ("ADMIN".equals(rol)) { %>
            <a href="${pageContext.request.contextPath}/admin">Panel Admin</a>
            <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
        <% } else { %>
            <a href="${pageContext.request.contextPath}/login">Iniciar sesión</a>
        <% } %>
    </nav>
</header>

<main class="section">
    <span class="eyebrow">CATÁLOGO</span>
    <h1>Encuentra un servicio</h1>
    <p class="muted">Busca por nombre, descripción o proveedor y filtra por categoría.</p>

    <form class="searchbar" method="get" action="${pageContext.request.contextPath}/servicios">
        <input class="field" type="text" name="q" maxlength="120" placeholder="Ej. reparación de lavadora" value="<%= esc(q) %>">
        <select class="field" name="categoria">
            <option value="">Todas las categorías</option>
            <% if (cats != null) { for (String c : cats) { if (c != null) { %>
                <option value="<%= esc(c) %>" <%= c.equals(selected) ? "selected" : "" %>><%= esc(c) %></option>
            <% } } } %>
        </select>
        <button class="btn btn-primary" type="submit">Buscar</button>
    </form>

    <% if ((q != null && !q.isBlank()) || (selected != null && !selected.isBlank())) { %>
        <div style="margin-bottom: 16px;">
            <a class="btn btn-outline" href="${pageContext.request.contextPath}/servicios">← Ver todos los servicios</a>
        </div>
    <% } %>

    <% if ("ok".equals(request.getParameter("publicado"))) { %><div class="success">Servicio publicado correctamente.</div><% } %>
    <% if ("datos".equals(request.getParameter("error"))) { %><div class="alert">Revisa los datos del servicio.</div><% } %>
    <% if ("perfil".equals(request.getParameter("error"))) { %><div class="alert">Solo puedes publicar servicios dentro de tus especialidades registradas en Mi Perfil Profesional.</div><% } %>
    <% if ("verificacion".equals(request.getParameter("error"))) { %><div class="alert">Tu cuenta de proveedor aún está pendiente de aprobación por el Administrador.</div><% } %>

    <div class="grid">
        <% if (lista == null || lista.isEmpty()) { %>
            <article class="card"><h3>No hay servicios para mostrar</h3><p>Prueba limpiando los filtros o publica un servicio nuevo.</p></article>
        <% } else { for (Map<String, Object> s : lista) { Object id = s.get("id"); %>
            <article class="card">
                <span class="tag"><%= valor(s.get("categoria")) %></span>
                <h3><%= valor(s.get("titulo")) %></h3>
                <p><%= valor(s.get("descripcion")) %></p>
                <p class="muted">Proveedor: <strong><%= valor(s.get("proveedor")) %></strong></p>
                <p class="price">S/ <%= valor(s.get("precio")) %></p>
                <p class="muted">Experiencia: <%= valor(s.get("experiencia")) %> años</p>
                <div class="card-actions">
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/perfiles">Ver perfiles</a>
                    <% if ("COMPRADOR".equals(rol) && id != null) { %>
                        <a class="btn btn-primary" href="${pageContext.request.contextPath}/contratar?servicio=<%= java.net.URLEncoder.encode(String.valueOf(id), "UTF-8") %>">Contratar</a>
                    <% } else if (usuarioId == null) { %>
                        <a class="btn btn-primary" href="${pageContext.request.contextPath}/login">Iniciar sesión para contratar</a>
                    <% } %>
                </div>
            </article>
        <% } } %>
    </div>

    <% if ("PROVEEDOR".equals(rol)) { %>
        <section class="publish" id="publicar">
            <h2>Publicar un servicio</h2>
            <% if (!proveedorAprobado) { %>
                <div class="alert" style="background:#fef3c7; color:#92400e;">
                    <strong>Cuenta pendiente de verificación por el Administrador.</strong><br>
                    Una vez que el Administrador apruebe tu perfil técnico, podrás publicar servicios aquí. Mientras tanto, completa tus especialidades en Mi Perfil.
                </div>
                <a class="btn btn-outline" href="${pageContext.request.contextPath}/mi-perfil">Ir a Mi Perfil Profesional</a>
            <% } else if (misCats == null || misCats.isEmpty()) { %>
                <div class="alert" style="background:#fef3c7; color:#92400e;">
                    <strong>Aún no has seleccionado tus especialidades.</strong><br>
                    Para publicar un servicio, primero marca tus oficios en tu perfil profesional.
                </div>
                <a class="btn btn-primary" href="${pageContext.request.contextPath}/mi-perfil">Configurar mis especialidades</a>
            <% } else { %>
                <p class="muted">Solo puedes publicar servicios correspondientes a las especialidades registradas en tu perfil.</p>
                <form method="post" action="${pageContext.request.contextPath}/servicios" onsubmit="this.querySelector('button[type=submit]').disabled=true;">
                    <label>Nombre del servicio<input class="field" type="text" name="titulo" maxlength="120" required></label>
                    <label>Descripción<textarea class="field" name="descripcion" rows="4" maxlength="1000" required></textarea></label>
                    <label>Categoría (Tus especialidades registradas)
                        <select class="field" name="categoriaId" required>
                            <option value="">Selecciona una de tus especialidades</option>
                            <% if (categoriaIds != null) { for (String c : misCats) { Integer cid = categoriaIds.get(c); if (cid != null) { %>
                                <option value="<%= cid %>"><%= esc(c) %></option>
                            <% } } } %>
                        </select>
                    </label>
                    <label>Precio referencial (S/)<input class="field" type="number" name="precio" min="0.01" max="9999999" step="0.01" required></label>
                    <button class="btn btn-primary" type="submit">Publicar servicio</button>
                </form>
            <% } %>
        </section>
    <% } %>
</main>
</body>
</html>
