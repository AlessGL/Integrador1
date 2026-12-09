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
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="<%=request.getContextPath()%>/panel"><span class="logo-icon">S</span> ServiciosHogar</a>
            <nav>
                <a href="<%=request.getContextPath()%>/panel">Mi panel</a>
                <% if ("COMPRADOR".equals(rol)) {%>
                <a href="<%=request.getContextPath()%>/boletas">Mis boletas</a>
                <% }%>
                <a href="<%=request.getContextPath()%>/logout">Cerrar sesión</a>
            </nav>
        </header>

        <main class="section">
            <span class="eyebrow">CONTRATACIONES Y OFERTAS</span>
            <h1><%= "PROVEEDOR".equals(rol) ? "Solicitudes recibidas" : "Mis solicitudes y ofertas"%></h1>

            <% if ("ok".equals(request.getParameter("creada"))) { %>
            <div class="success">Tu oferta de contratación fue enviada al proveedor.</div>
            <% } %>
            <% if ("1".equals(request.getParameter("ok"))) { %>
            <div class="success">Estado de la solicitud actualizado correctamente.</div>
            <% } %>

            <% if (solicitudes.isEmpty()) { %>
            <div class="card" style="margin-top:20px;">
                <h3>No hay solicitudes registradas</h3>
                <p class="muted">Cuando se envíen o reciban ofertas de servicio aparecerán aquí.</p>
            </div>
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
                %>
                <article class="card">
                    <span class="tag"><%= esc(estado)%> <%= pagado ? "· PAGADO" : ""%></span>
                    <h3><%= esc((String) s.get("titulo"))%></h3>
                    <p><strong><%= "PROVEEDOR".equals(rol) ? "Cliente:" : "Proveedor:"%></strong> <%= esc((String) s.get("contraparte"))%></p>
                    <p><strong>Detalle:</strong> <%= esc((String) s.get("problema"))%></p>
                    <p><strong>Dirección:</strong> <%= esc((String) s.get("direccion"))%></p>
                    <p><strong>Fecha:</strong> <%= fecha == null ? "-" : formato.format(fecha)%></p>
                    <p class="price">Oferta actual: S/ <%= precio%></p>

                    <% if (contraoferta != null) {%>
                    <div class="alert" style="background:#fef3c7; color:#92400e;">
                        <strong>Contraoferta del proveedor: S/ <%= contraoferta%></strong><br>
                        <small><%= esc(notaContra)%></small>
                    </div>
                    <% } %>

                    <% if ("PROVEEDOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado)) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary" name="accion" value="aceptar_oferta">Aceptar oferta</button>
                        <button class="btn btn-outline" name="accion" value="rechazar_oferta">Rechazar</button>
                    </form>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="enviar_contraoferta">
                        <label>Enviar contraoferta (S/):
                            <input class="field" type="number" name="montoContraoferta" step="0.01" min="1" required placeholder="Nuevo monto">
                        </label>
                        <input class="field" type="text" name="notaContraoferta" placeholder="Motivo o detalle del precio" style="margin-top:6px;">
                        <button class="btn btn-outline full" type="submit">Enviar contraoferta</button>
                    </form>
                    <% } else if ("EN_PROCESO".equals(estado)) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary full" name="accion" value="finalizar_servicio">Marcar trabajo como finalizado</button>
                    </form>
                    <% } %>
                    <% } %>

                    <% if ("COMPRADOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado) && contraoferta != null) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary" name="accion" value="aceptar_contraoferta">Aceptar contraoferta (S/ <%= contraoferta%>)</button>
                        <button class="btn btn-outline" name="accion" value="cancelar">Cancelar</button>
                    </form>
                    <% } else if ("ACEPTADA".equals(estado) && !pagado) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="pagar_servicio">
                        <label>Método de pago:
                            <select class="field" name="metodo">
                                <option value="TARJETA">Tarjeta de Débito / Crédito</option>
                                <option value="YAPE_PLIN">Yape / Plin</option>
                                <option value="TRANSFERENCIA">Transferencia Bancaria</option>
                            </select>
                        </label>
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
