<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, java.math.BigDecimal" %>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String nombre = (String) session.getAttribute("nombre");
    String rol = String.valueOf(session.getAttribute("rol"));
    List<Map<String, Object>> solicitudes = (List<Map<String, Object>>) request.getAttribute("solicitudes");
    if (solicitudes == null) {
        solicitudes = Collections.emptyList();
    }
    SimpleDateFormat formato = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Gestión de Solicitudes | ServiciosHogar</title>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/estilos.css">
        <style>
            .zona-bloqueada-wrap {
                position: relative;
                margin-top: 12px;
                border-radius: 12px;
                overflow: hidden;
            }
            .contenido-borroso {
                filter: blur(3.5px);
                opacity: 0.45;
                pointer-events: none;
                user-select: none;
            }
            .aviso-flotante {
                position: absolute;
                inset: 0;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 14px;
                background: rgba(255, 255, 255, 0.55);
                z-index: 5;
            }
            .cuadro-espera {
                background: #ffffff;
                border: 1px solid #cbd5e1;
                box-shadow: 0 10px 25px rgba(15, 23, 42, 0.14);
                border-radius: 12px;
                padding: 16px 18px;
                text-align: center;
                max-width: 290px;
            }
            .cuadro-espera strong {
                display: block;
                color: #0f172a;
                font-size: 14px;
                margin-bottom: 4px;
            }
            .cuadro-espera span {
                display: block;
                color: #475569;
                font-size: 12.5px;
                line-height: 1.45;
            }
        </style>
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="<%=request.getContextPath()%>/panel"><span class="logo-icon">S</span> ServiciosHogar</a>
            <nav>
                <a href="<%=request.getContextPath()%>/panel">Mi panel</a>
                <% if ("COMPRADOR".equals(rol)) {%><a href="<%=request.getContextPath()%>/boletas">Mis boletas</a><% }%>
                <a href="<%=request.getContextPath()%>/logout">Cerrar sesión</a>
            </nav>
        </header>
        <main class="section">
            <span class="eyebrow">CONTRATACIONES Y OFERTAS</span>
            <h1><%= "PROVEEDOR".equals(rol) ? "Solicitudes recibidas" : "Mis solicitudes y ofertas"%></h1>
            <% if ("ok".equals(request.getParameter("creada"))) { %><div class="success">Tu oferta de contratación fue enviada al proveedor.</div><% } %>
            <% if ("1".equals(request.getParameter("ok"))) { %><div class="success">Estado de la solicitud actualizado correctamente.</div><% } %>
            <% if (solicitudes.isEmpty()) { %>
            <div class="card" style="margin-top:20px;"><h3>No hay solicitudes registradas</h3><p class="muted">Cuando se envíen o reciban ofertas aparecerán aquí.</p></div>
            <% } else { %>
            <div class="grid" style="margin-top:20px;">
                <% for (Map<String, Object> s : solicitudes) {
                        long id = (Long) s.get("id");
                        String estado = String.valueOf(s.get("estado"));
                        BigDecimal precio = (BigDecimal) s.get("precio");
                        BigDecimal contraoferta = (BigDecimal) s.get("contraoferta");
                        String notaContra = (String) s.get("notaContraoferta");
                        boolean pagado = Boolean.TRUE.equals(s.get("pagado"));
                        java.sql.Timestamp fecha = (java.sql.Timestamp) s.get("fecha");
                        boolean esperarCliente = "PROVEEDOR".equals(rol) && "PENDIENTE".equals(estado) && contraoferta != null;
                %>
                <article class="card">
                    <span class="tag"><%= ("PENDIENTE".equals(estado) && contraoferta != null) ? "CONTRAOFERTA ENVIADA" : esc(estado)%> <%= pagado ? "· PAGADO" : ""%></span>
                    <h3><%= esc((String) s.get("titulo"))%></h3>
                    <p><strong><%= "PROVEEDOR".equals(rol) ? "Cliente:" : "Proveedor:"%></strong> <%= esc((String) s.get("contraparte"))%></p>
                    <p><strong>Detalle:</strong> <%= esc((String) s.get("problema"))%></p>
                    <p><strong>Dirección:</strong> <%= esc((String) s.get("direccion"))%></p>
                    <p><strong>Fecha:</strong> <%= fecha == null ? "-" : formato.format(fecha)%></p>
                    <p class="price">Oferta inicial del cliente: S/ <%= precio%></p>
                    <% if (contraoferta != null) {%>
                    <div class="alert" style="background:#fef3c7; color:#92400e;">
                        <strong>Contraoferta propuesta: S/ <%= contraoferta%></strong><br><small><%= esc(notaContra)%></small>
                    </div>
                    <% }%>
                    <% if ("PROVEEDOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado)) {%>
                    <div class="<%= esperarCliente ? "zona-bloqueada-wrap" : ""%>">
                        <% if (esperarCliente) {%>
                        <div class="aviso-flotante"><div class="cuadro-espera"><div style="font-size:22px; margin-bottom:4px;">⏳</div><strong>Contraoferta enviada (S/ <%= contraoferta%>)</strong><span>Esperando que el comprador acepte o rechace tu propuesta.</span></div></div>
                        <% }%>
                        <div class="<%= esperarCliente ? "contenido-borroso" : ""%>">
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <button class="btn btn-primary" name="accion" value="aceptar_oferta" <%= esperarCliente ? "disabled" : ""%>>Aceptar oferta</button>
                                <button class="btn btn-outline" name="accion" value="rechazar_oferta" <%= esperarCliente ? "disabled" : ""%>>Rechazar</button>
                            </form>
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <input type="hidden" name="accion" value="enviar_contraoferta">
                                <label>Enviar contraoferta (S/): <input class="field" type="number" name="montoContraoferta" step="0.01" min="1" required placeholder="Nuevo monto" <%= esperarCliente ? "disabled" : ""%>></label>
                                <input class="field" type="text" name="notaContraoferta" placeholder="Motivo o detalle del precio" style="margin-top:6px;" <%= esperarCliente ? "disabled" : ""%>>
                                <button class="btn btn-outline full" type="submit" <%= esperarCliente ? "disabled" : ""%>>Enviar contraoferta</button>
                            </form>
                        </div>
                    </div>
                    <% } else if ("ACEPTADA".equals(estado) && !pagado) { %>
                    <div class="auth-note" style="margin-top:12px; text-align:left;"><strong>Oferta aceptada.</strong> Esperando pago del cliente.</div>
                    <% } else if ("EN_PROCESO".equals(estado)) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary full" name="accion" value="finalizar_servicio">Marcar trabajo como finalizado</button>
                    </form>
                    <% } %>
                    <% } %>
                    <% if ("COMPRADOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado) && contraoferta == null) {%>
                    <div class="auth-note" style="margin-top:12px; text-align:left;"><strong>Esperando respuesta del proveedor.</strong> Tu oferta está en revisión.</div>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:8px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-outline full" name="accion" value="cancelar">Cancelar solicitud</button>
                    </form>
                    <% } else if ("PENDIENTE".equals(estado) && contraoferta != null) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary" name="accion" value="aceptar_contraoferta">Aceptar contraoferta (S/ <%= contraoferta%>)</button>
                        <button class="btn btn-outline" name="accion" value="cancelar">Rechazar y cancelar</button>
                    </form>
                    <% } else if ("ACEPTADA".equals(estado) && !pagado) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="pagar_servicio">
                        <label>Método de pago: <select class="field" name="metodo"><option value="TARJETA">Tarjeta de Débito / Crédito</option><option value="YAPE_PLIN">Yape / Plin</option><option value="TRANSFERENCIA">Transferencia Bancaria</option></select></label>
                        <button class="btn btn-primary full" type="submit">Pagar S/ <%= precio%> y generar boleta</button>
                    </form>
                    <% } else if (pagado) {%>
                    <a class="btn btn-primary full" href="<%=request.getContextPath()%>/boletas" style="margin-top:10px;">Ver / Imprimir Boleta</a>
                    <% } %>
                    <% } %>
                </article>
                <% } %>
            </div>
            <% }%>
        </main>
    </body>
</html>
