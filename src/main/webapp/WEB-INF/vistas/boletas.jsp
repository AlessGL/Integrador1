<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    List<Map<String, Object>> boletas = (List<Map<String, Object>>) request.getAttribute("boletas");
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Mis boletas | ServiciosHogar</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
        <style>
            .boleta {
                background: white;
                border: 1px solid #dce5df;
                border-radius: 14px;
                padding: 25px;
                max-width: 650px;
                margin-bottom: 22px;
                box-shadow: 0 6px 18px rgba(0,0,0,0.04);
            }
            .boleta h2 {
                text-align: center;
                margin-bottom: 4px;
            }
            .boleta .total {
                font-size: 22px;
                font-weight: bold;
                color: #18794e;
            }
            @media print {
                .navbar, .no-print, .section > .eyebrow, .section > h1, .section > p, .success {
                    display: none !important;
                }
                body {
                    background: white;
                }
                .boleta {
                    border: 1px solid #999;
                    page-break-inside: avoid;
                    box-shadow: none;
                }
            }
        </style>
    </head>
    <body>
        <header class="navbar no-print">
            <a class="logo" href="${pageContext.request.contextPath}/panel"><span class="logo-icon">S</span>ServiciosHogar</a>
            <nav>
                <a href="${pageContext.request.contextPath}/perfiles">Proveedores</a>
                <a href="${pageContext.request.contextPath}/servicios">Servicios</a>
                <a href="${pageContext.request.contextPath}/solicitudes">Mis Solicitudes</a>
                <a href="${pageContext.request.contextPath}/boletas">Mis Boletas</a>
                <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
            </nav>
        </header>

        <main class="section">
            <span class="eyebrow">COMPROBANTES DEL SERVICIO</span>
            <h1>Mis boletas de pago</h1>
            <p class="muted">Consulta e imprime tus comprobantes por adelanto (50%) y saldo final (50%).</p>

            <% if ("adelanto".equals(request.getParameter("pago"))) { %>
            <div class="success">¡Pago del 50% de adelanto registrado! El proveedor ya puede iniciar el trabajo.</div>
            <% } else if ("saldo".equals(request.getParameter("pago"))) { %>
            <div class="success">¡Pago del 50% restante completado! Ya puedes calificar al proveedor en Mis Solicitudes.</div>
            <% } %>

            <% if (boletas == null || boletas.isEmpty()) { %>
            <article class="card">
                <h3>Aún no tienes boletas</h3>
                <p>Se generarán automáticamente cuando realices el pago del adelanto o del saldo final de una solicitud.</p>
            </article>
            <% } else {
                for (Map<String, Object> b : boletas) {
            %>
            <article class="boleta">
                <h2>ServiciosHogar</h2>
                <p style="text-align:center; font-weight:700; color:#18794e; margin-top:0;">
                    BOLETA INTERNA · <%= esc((String) b.get("concepto"))%>
                </p>
                <hr>
                <p><strong>Número de comprobante:</strong> <%= esc((String) b.get("numero"))%></p>
                <p><strong>Fecha de emisión:</strong> <%= b.get("fecha")%></p>
                <p><strong>Cliente:</strong> <%= esc((String) b.get("comprador"))%></p>
                <p><strong>Proveedor:</strong> <%= esc((String) b.get("proveedor"))%></p>
                <p><strong>Servicio:</strong> <%= esc((String) b.get("servicio"))%> (Solicitud #<%= b.get("solicitud")%>)</p>
                <p><strong>Monto total acordado del servicio:</strong> S/ <%= b.get("totalServicio")%></p>
                <hr>
                <p class="total">Importe pagado en este comprobante: S/ <%= b.get("importe")%></p>
                <p class="muted">Comprobante interno de la plataforma ServiciosHogar. No es un comprobante electrónico autorizado por SUNAT.</p>
                <div class="no-print" style="display:flex; gap:10px; margin-top:14px;">
                    <button class="btn btn-primary" onclick="window.print()">Imprimir / Guardar PDF</button>
                    <a class="btn btn-outline" href="${pageContext.request.contextPath}/solicitudes">Volver a Mis Solicitudes</a>
                </div>
            </article>
            <% }
        }%>
        </main>
    </body>
</html>
