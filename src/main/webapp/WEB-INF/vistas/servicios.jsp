
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*,java.math.BigDecimal" %>

<%!
private String esc(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
}

private String valor(Object o) {
    return o == null ? "" : esc(String.valueOf(o));
}
%>

<%
List<String> cats =
    (List<String>) request.getAttribute("categorias");

Map<String, Integer> categoriaIds =
    (Map<String, Integer>) request.getAttribute("categoriaIds");

String selected = request.getParameter("categoria");
String q = request.getParameter("q");

List<Map<String, Object>> lista =
    (List<Map<String, Object>>) request.getAttribute("servicios");

String rol = (String) session.getAttribute("rol");
Object usuarioId = session.getAttribute("usuarioId");
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Servicios | ServiciosHogar</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">
</head>

<body>

<header class="navbar">

    <a class="logo"
       href="${pageContext.request.contextPath}/panel">
        <span class="logo-icon">S</span>
        ServiciosHogar
    </a>

    <nav>
        <a href="${pageContext.request.contextPath}/perfiles">
            Proveedores
        </a>

        <a href="${pageContext.request.contextPath}/panel">
            Mi panel
        </a>

        <a href="${pageContext.request.contextPath}/logout">
            Cerrar sesión
        </a>
    </nav>

</header>

<main class="section">

    <span class="eyebrow">CATÁLOGO</span>

    <h1>Encuentra un servicio</h1>

    <p class="muted">
        Busca por nombre, descripción o proveedor
        y filtra por categoría.
    </p>

    <!-- BUSCADOR -->

    <form class="searchbar"
          method="get"
          action="${pageContext.request.contextPath}/servicios">

        <input class="field"
               type="text"
               name="q"
               maxlength="120"
               placeholder="Ej. reparación de lavadora"
               value="<%= esc(q) %>">

        <select class="field" name="categoria">

            <option value="">
                Todas las categorías
            </option>

            <% if (cats != null) {
                for (String c : cats) {
                    if (c != null) {
            %>

                <option value="<%= esc(c) %>"
                    <%= c.equals(selected) ? "selected" : "" %>>
                    <%= esc(c) %>
                </option>

            <%
                    }
                }
            } %>

        </select>

        <button class="btn btn-primary" type="submit">
            Buscar
        </button>

    </form>

    <!-- MENSAJES -->

    <% if ("ok".equals(request.getParameter("publicado"))) { %>

        <div class="success">
            Servicio publicado correctamente.
        </div>

    <% } %>

    <% if ("datos".equals(request.getParameter("error"))) { %>

        <div class="alert">
            Revisa los datos del servicio.
        </div>

    <% } %>

    <% if ("perfil".equals(request.getParameter("error"))) { %>

        <div class="alert">
            Primero completa tu perfil profesional
            para publicar un servicio.
        </div>

    <% } %>

    <!-- LISTADO DE SERVICIOS -->

    <div class="grid">

        <% if (lista == null || lista.isEmpty()) { %>

            <article class="card">

                <h3>Aún no hay servicios publicados</h3>

                <p>
                    Registra un proveedor y publica
                    el primer servicio.
                </p>

            </article>

        <% } else {

            for (Map<String, Object> s : lista) {

                String categoria = valor(s.get("categoria"));
                String titulo = valor(s.get("titulo"));
                String descripcion = valor(s.get("descripcion"));
                String proveedor = valor(s.get("proveedor"));

                Object precio = s.get("precio");
                Object experiencia = s.get("experiencia");
                Object id = s.get("id");
        %>

            <article class="card">

                <span class="tag">
                    <%= categoria %>
                </span>

                <h3>
                    <%= titulo %>
                </h3>

                <p>
                    <%= descripcion %>
                </p>

                <p class="muted">
                    Proveedor:
                    <strong><%= proveedor %></strong>
                </p>

                <p class="price">
                    S/ <%= valor(precio) %>
                </p>

                <p class="muted">
                    Experiencia:
                    <%= valor(experiencia) %> años
                </p>

                <div class="card-actions">

                    <a class="btn btn-outline"
                       href="${pageContext.request.contextPath}/perfiles">
                        Ver perfiles
                    </a>

                    <% if ("COMPRADOR".equals(rol)) { %>

                        <% if (id != null) { %>
                            <a class="btn btn-primary"
                               href="${pageContext.request.contextPath}/contratar?servicio=<%= java.net.URLEncoder.encode(String.valueOf(id), "UTF-8") %>">
                                Contratar
                            </a>
                        <% } %>

                    <% } else if (usuarioId == null) { %>

                        <a class="btn btn-primary"
                           href="${pageContext.request.contextPath}/login">
                            Iniciar sesión para contratar
                        </a>

                    <% } %>

                </div>

            </article>

        <%
            }
        }
        %>

    </div>

    <!-- FORMULARIO PARA PUBLICAR -->

    <% if ("PROVEEDOR".equals(rol)) { %>

        <section class="publish" id="publicar">

            <h2>Publicar un servicio</h2>

            <p class="muted">
                Completa los datos de tu oferta.
            </p>

            <form method="post"
                  action="${pageContext.request.contextPath}/servicios">

                <label>
                    Nombre del servicio

                    <input class="field"
                           type="text"
                           name="titulo"
                           maxlength="120"
                           required>
                </label>

                <label>
                    Descripción

                    <textarea class="field"
                              name="descripcion"
                              rows="4"
                              maxlength="1000"
                              required></textarea>
                </label>

                <label>
                    Categoría

                    <select class="field"
                            name="categoriaId"
                            required>

                        <option value="">
                            Selecciona una categoría
                        </option>

                        <% if (cats != null && categoriaIds != null) {
                            for (String c : cats) {

                                Integer categoriaId =
                                    categoriaIds.get(c);

                                if (categoriaId != null) {
                        %>

                            <option value="<%= categoriaId %>">
                                <%= esc(c) %>
                            </option>

                        <%
                                }
                            }
                        } %>

                    </select>
                </label>

                <label>
                    Precio referencial (S/)

                    <input class="field"
                           type="number"
                           name="precio"
                           min="0.01"
                           max="9999999"
                           step="0.01"
                           required>
                </label>

                <button class="btn btn-primary"
                        type="submit">
                    Publicar servicio
                </button>

            </form>

        </section>

    <% } %>

</main>

</body>
</html>
