
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List,java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>

<%!
private String esc(String s) {
    if (s == null) return "";

    return s.replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
}
%>

<%
String nombre = (String) session.getAttribute("nombre");

List<Map<String, Object>> solicitudes =
    (List<Map<String, Object>>) request.getAttribute("solicitudes");

SimpleDateFormat formato =
    new SimpleDateFormat("dd/MM/yyyy HH:mm");

if (solicitudes == null) {
    solicitudes = java.util.Collections.emptyList();
}
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>Mis solicitudes | ServiciosHogar</title>

    <link rel="stylesheet"
          href="<%=request.getContextPath()%>/css/estilos.css">
</head>

<body>

<header class="navbar">

    <a class="logo"
       href="<%=request.getContextPath()%>/panel">

        <span class="logo-icon">S</span>
        ServiciosHogar

    </a>

    <div>
        Hola, <strong><%=esc(nombre)%></strong> ·

        <a class="green"
           href="<%=request.getContextPath()%>/logout">
            Cerrar sesión
        </a>
    </div>

</header>

<main class="section">

    <span class="eyebrow">MI CUENTA</span>

    <h1>Mis solicitudes</h1>

    <p class="muted">
        Aquí puedes consultar los servicios que has solicitado
        y revisar el estado de cada uno.
    </p>

    <a class="btn btn-outline"
       href="<%=request.getContextPath()%>/panel">

        Volver al panel

    </a>

    <% if (solicitudes.isEmpty()) { %>

        <div class="card" style="margin-top:25px;">

            <h3>Aún no tienes solicitudes</h3>

            <p>
                Cuando contrates un servicio,
                aparecerá aquí.
            </p>

            <a class="btn btn-primary"
               href="<%=request.getContextPath()%>/servicios">

                Explorar servicios

            </a>

        </div>

    <% } else { %>

        <div class="grid" style="margin-top:25px;">

        <% for (Map<String, Object> s : solicitudes) {

            String estado = (String) s.get("estado");

            java.sql.Timestamp fecha =
                (java.sql.Timestamp) s.get("fecha");

            BigDecimal precio =
                (BigDecimal) s.get("precio");

        %>

            <article class="card">

                <h3>
                    <%=esc((String)s.get("titulo"))%>
                </h3>

                <p>
                    <strong>Solicitud N.º:</strong>
                    <%=s.get("id")%>
                </p>

                <p>
                    <strong>Proveedor:</strong>
                    <%=esc((String)s.get("proveedor"))%>
                </p>

                <p>
                    <strong>Problema:</strong>
                    <%=esc((String)s.get("problema"))%>
                </p>

                <p>
                    <strong>Dirección:</strong>
                    <%=esc((String)s.get("direccion"))%>
                </p>

                <p>
                    <strong>Fecha solicitada:</strong>

                    <%=fecha == null
                        ? "No disponible"
                        : formato.format(fecha)%>
                </p>

                <p>
                    <strong>Precio:</strong>

                    S/ <%=precio == null
                        ? "0.00"
                        : precio.toString()%>
                </p>

                <p>
                    <strong>Estado:</strong>

                    <span class="green">
                        <%=esc(estado)%>
                    </span>
                </p>

            </article>

        <% } %>

        </div>

    <% } %>

</main>

</body>
</html>
