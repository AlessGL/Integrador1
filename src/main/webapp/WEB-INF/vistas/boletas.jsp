
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>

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
List<Map<String, Object>> boletas =
    (List<Map<String, Object>>) request.getAttribute("boletas");
%>

<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">

<title>Mis boletas | ServiciosHogar</title>

<link rel="stylesheet"
 href="${pageContext.request.contextPath}/css/estilos.css">

<style>
.boleta {
    background: white;
    border: 1px solid #dce5df;
    border-radius: 12px;
    padding: 25px;
    max-width: 650px;
    margin-bottom: 20px;
}
.boleta h2 {
    text-align: center;
}
.boleta .total {
    font-size: 24px;
    font-weight: bold;
}
@media print {
    .navbar, .no-print, .section > .eyebrow,
    .section > h1, .section > p {
        display: none !important;
    }
    body {
        background: white;
    }
    .boleta {
        border: 1px solid #999;
        page-break-inside: avoid;
    }
}
</style>
</head>

<body>

<header class="navbar no-print">
    <a class="logo"
       href="${pageContext.request.contextPath}/panel">
        ServiciosHogar
    </a>

    <a href="${pageContext.request.contextPath}/panel">
        Volver al panel
    </a>
</header>

<main class="section">

    <span class="eyebrow">COMPROBANTES DEL SERVICIO</span>
    <h1>Mis boletas</h1>

    <p class="muted">
        Consulta e imprime las boletas de tus servicios finalizados.
    </p>

    <% if (boletas == null || boletas.isEmpty()) { %>

        <article class="card">
            <h3>Aún no tienes boletas</h3>
            <p>
                Se generarán cuando el proveedor finalice
                una solicitud.
            </p>
        </article>

    <% } else {
        for (Map<String, Object> b : boletas) {
    %>

        <article class="boleta">

            <h2>ServiciosHogar</h2>
            <p style="text-align:center">
                BOLETA INTERNA DE SERVICIO
            </p>

            <hr>

            <p>
                <strong>Número:</strong>
                <%= esc((String)b.get("numero")) %>
            </p>

            <p>
                <strong>Fecha de emisión:</strong>
                <%= b.get("fecha") %>
            </p>

            <p>
                <strong>Cliente:</strong>
                <%= esc((String)b.get("comprador")) %>
            </p>

            <p>
                <strong>Proveedor:</strong>
                <%= esc((String)b.get("proveedor")) %>
            </p>

            <p>
                <strong>Servicio:</strong>
                <%= esc((String)b.get("servicio")) %>
            </p>

            <p>
                <strong>Solicitud:</strong>
                #<%= b.get("solicitud") %>
            </p>

            <hr>

            <p class="total">
                Total: S/ <%= b.get("importe") %>
            </p>

            <p class="muted">
                Comprobante interno de la plataforma.
                No es un comprobante electrónico autorizado por SUNAT.
            </p>

            <div class="no-print">
                <button class="btn btn-primary"
                        onclick="window.print()">
                    Imprimir / Guardar PDF
                </button>
            </div>

        </article>

    <%  }
       } %>

</main>

</body>
</html>
