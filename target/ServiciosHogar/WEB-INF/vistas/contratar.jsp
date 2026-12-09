<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String titulo = (String) request.getAttribute("titulo");
    String proveedor = (String) request.getAttribute("proveedor");
    String descripcionServicio = (String) request.getAttribute("descripcionServicio");
    Object precio = request.getAttribute("precio");
    Object servicioId = request.getAttribute("servicioId");
    if (titulo == null) {
        titulo = "Solicitar servicio";
    }
    if (proveedor == null) {
        proveedor = "Proveedor no disponible";
    }
    if (descripcionServicio == null) {
        descripcionServicio = "";
    }
    if (precio == null) {
        precio = "0.00";
    }
    if (servicioId == null)
        servicioId = "";
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Solicitar servicio | ServiciosHogar</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="${pageContext.request.contextPath}/panel"><span class="logo-icon">S</span>ServiciosHogar</a>
            <nav><a href="${pageContext.request.contextPath}/servicios">Volver al catálogo</a></nav>
        </header>
        <main class="section">
            <section class="auth-card" style="max-width:680px;margin:auto">
                <span class="eyebrow">NUEVA OFERTA DE CONTRATACIÓN</span>
                <h1 style="text-align:left"><%= titulo%></h1>
                <p class="muted">Proveedor: <strong><%= proveedor%></strong></p>
                <p><%= descripcionServicio%></p>
                <p class="price">Tarifa referencial: S/ <%= precio%></p>

                <% if (request.getParameter("error") != null) { %>
                <div class="alert">Completa todos los campos para continuar.</div>
                <% }%>

                <form method="post" action="${pageContext.request.contextPath}/contratar">
                    <input type="hidden" name="servicioId" value="<%= servicioId%>">
                    <label>Describe qué necesitas reparar o realizar
                        <textarea class="field" name="problema" rows="4" required placeholder="Cuéntanos cuál es el problema..."></textarea>
                    </label>
                    <label>Dirección donde se realizará el servicio
                        <input class="field" type="text" name="direccion" maxlength="250" required placeholder="Dirección completa">
                    </label>
                    <label>Fecha y hora preferida
                        <input class="field" type="datetime-local" name="fecha" required>
                    </label>
                    <label>Tu oferta de presupuesto (S/)
                        <input class="field" type="number" name="oferta" min="1" step="0.01" value="<%= precio%>" required>
                    </label>
                    <button class="btn btn-primary full" type="submit">Enviar oferta de contratación</button>
                </form>
                <p class="muted">El proveedor podrá aceptar tu oferta o enviarte una contraoferta.</p>
            </section>
        </main>
    </body>
</html>