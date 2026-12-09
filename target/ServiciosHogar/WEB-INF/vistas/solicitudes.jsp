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
                padding: 14px 16px;
                text-align: center;
                max-width: 280px;
            }
            .cuadro-espera strong {
                display: block;
                color: #0f172a;
                font-size: 13.5px;
                margin-bottom: 4px;
            }
            .cuadro-espera span {
                display: block;
                color: #475569;
                font-size: 12px;
                line-height: 1.45;
            }
            .rep-cliente {
                background: #f8fafc;
                border: 1px solid #e2e8f0;
                border-radius: 10px;
                padding: 10px 12px;
                margin: 10px 0;
                font-size: 12.5px;
            }
        </style>
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="<%=request.getContextPath()%>/panel"><span class="logo-icon">S</span>ServiciosHogar</a>
            <nav>
                <a href="<%=request.getContextPath()%>/perfiles">Proveedores</a>
                <a href="<%=request.getContextPath()%>/servicios">Servicios</a>
                <% if ("COMPRADOR".equals(rol)) {%>
                <a href="<%=request.getContextPath()%>/solicitudes">Mis Solicitudes</a>
                <a href="<%=request.getContextPath()%>/boletas">Mis Boletas</a>
                <% } else if ("PROVEEDOR".equals(rol)) {%>
                <a href="<%=request.getContextPath()%>/solicitudes">Solicitudes</a>
                <a href="<%=request.getContextPath()%>/ingresos">Mis Ingresos</a>
                <a href="<%=request.getContextPath()%>/mi-perfil">Mi Perfil</a>
                <% }%>
                <a class="green" href="<%=request.getContextPath()%>/logout">Cerrar sesión</a>
            </nav>
        </header>
        <main class="section">
            <span class="eyebrow">CONTRATACIONES, PAGOS 50/50 Y RESEÑAS</span>
            <h1><%= "PROVEEDOR".equals(rol) ? "Solicitudes recibidas" : "Mis solicitudes y ofertas"%></h1>
            <% if ("ok".equals(request.getParameter("creada"))) { %><div class="success">Tu oferta de contratación fue enviada al proveedor.</div><% } %>
            <% if ("1".equals(request.getParameter("ok"))) { %><div class="success">Actualización registrada correctamente.</div><% } %>
            <% if (solicitudes.isEmpty()) { %>
            <div class="card" style="margin-top:20px;"><h3>No hay solicitudes registradas</h3><p class="muted">Cuando se envíen o reciban ofertas de servicio aparecerán aquí.</p></div>
            <% } else { %>
            <div class="grid" style="margin-top:20px;">
                <% for (Map<String, Object> s : solicitudes) {
                        long id = (Long) s.get("id");
                        String estado = String.valueOf(s.get("estado"));
                        String turno = String.valueOf(s.get("turno"));
                        BigDecimal precio = (BigDecimal) s.get("precio");
                        BigDecimal mitad = (BigDecimal) s.get("mitad");
                        BigDecimal contraoferta = (BigDecimal) s.get("contraoferta");
                        String notaContra = (String) s.get("notaContraoferta");
                        boolean adelantoPagado = Boolean.TRUE.equals(s.get("adelantoPagado"));
                        boolean saldoPagado = Boolean.TRUE.equals(s.get("saldoPagado"));
                        boolean yaCalifico = Boolean.TRUE.equals(s.get("yaCalifico"));
                        java.sql.Timestamp fecha = (java.sql.Timestamp) s.get("fecha");
                        boolean bloqueoProveedor = "PROVEEDOR".equals(rol) && "PENDIENTE".equals(estado) && "COMPRADOR".equals(turno);
                        boolean bloqueoComprador = "COMPRADOR".equals(rol) && "PENDIENTE".equals(estado) && "PROVEEDOR".equals(turno);
                %>
                <article class="card">
                    <span class="tag"><%= esc(estado)%> <%= saldoPagado ? "· 100% PAGADO" : (adelantoPagado ? "· 50% ADELANTO PAGADO" : "")%></span>
                    <%
                        int pasoActual = 1;
                        if ("ACEPTADA".equals(estado))
                            pasoActual = 2;
                        else if ("EN_PROCESO".equals(estado))
                            pasoActual = 3;
                        else if ("FINALIZADA".equals(estado))
                            pasoActual = 4;
                    %>
                    <div style="display:flex; gap:4px; margin:10px 0; font-size:11px; font-weight:700; text-align:center;">
                        <div style="flex:1; padding:5px; border-radius:6px; background:<%= pasoActual >= 1 ? "#dcfce7; color:#166534;" : "#f1f5f9; color:#94a3b8;"%>">1. Oferta</div>
                        <div style="flex:1; padding:5px; border-radius:6px; background:<%= pasoActual >= 2 ? "#dcfce7; color:#166534;" : "#f1f5f9; color:#94a3b8;"%>">2. Adelanto 50%</div>
                        <div style="flex:1; padding:5px; border-radius:6px; background:<%= pasoActual >= 3 ? "#dcfce7; color:#166534;" : "#f1f5f9; color:#94a3b8;"%>">3. En Curso</div>
                        <div style="flex:1; padding:5px; border-radius:6px; background:<%= pasoActual >= 4 ? "#dcfce7; color:#166534;" : "#f1f5f9; color:#94a3b8;"%>">4. Finalizado</div>
                    </div>
                    <h3><%= esc((String) s.get("titulo"))%></h3>
                    <p><strong><%= "PROVEEDOR".equals(rol) ? "Cliente:" : "Proveedor:"%></strong> <%= esc((String) s.get("contraparte"))%></p>
                    <% if ("PROVEEDOR".equals(rol)) {
                            double repCli = ((Number) s.get("repCliente")).doubleValue();
                            int totRep = ((Number) s.get("totalRepCliente")).intValue();
                            String alerta = (String) s.get("ultimaAlerta");
                    %>
                    <div class="rep-cliente">
                        <strong>Reputación del cliente:</strong>
                        <%= totRep == 0 ? "Cliente nuevo (sin calificaciones previas)" : "★ " + repCli + " / 5 (" + totRep + " evaluaciones)"%>
                        <% if (alerta != null && !alerta.isBlank()) {%><br><span class="muted">Última nota: "<%= esc(alerta)%>"</span><% } %>
                    </div>
                    <% }%>
                    <p><strong>Detalle:</strong> <%= esc((String) s.get("problema"))%></p>
                    <p><strong>Dirección:</strong> <%= esc((String) s.get("direccion"))%></p>
                    <% String tel = (String) s.get("telefono");
                        if (adelantoPagado && tel != null && !tel.isBlank()) {%>
                    <p style="color:#166534;"><strong>Teléfono de contacto:</strong> <%= esc(tel)%></p>
                    <% }%>
                    <p><strong>Fecha:</strong> <%= fecha == null ? "-" : formato.format(fecha)%></p>
                    <p class="price">Oferta actual: S/ <%= precio%></p>
                    <% if (contraoferta != null) {%>
                    <div class="alert" style="background:#fef3c7; color:#92400e;"><strong>Contraoferta del proveedor: S/ <%= contraoferta%></strong><br><small><%= esc(notaContra)%></small></div>
                        <% } else if (notaContra != null && !notaContra.isBlank() && "PENDIENTE".equals(estado)) {%>
                    <div class="auth-note" style="text-align:left; margin:8px 0;"><strong>Nota del cliente:</strong> <%= esc(notaContra)%></div>
                    <% } %>

                    <% if ("PROVEEDOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado)) {%>
                    <div class="<%= bloqueoProveedor ? "zona-bloqueada-wrap" : ""%>">
                        <% if (bloqueoProveedor) {%>
                        <div class="aviso-flotante"><div class="cuadro-espera"><div style="font-size:20px;">⏳</div><strong>Contraoferta enviada (S/ <%= contraoferta%>)</strong><span>Esperando que el cliente acepte, cancele o envíe una nueva oferta.</span></div></div>
                        <% }%>
                        <div class="<%= bloqueoProveedor ? "contenido-borroso" : ""%>">
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <button class="btn btn-primary" name="accion" value="aceptar_oferta" <%= bloqueoProveedor ? "disabled" : ""%>>Aceptar oferta (S/ <%= precio%>)</button>
                                <button class="btn btn-outline" name="accion" value="rechazar_oferta" <%= bloqueoProveedor ? "disabled" : ""%>>Rechazar</button>
                            </form>
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <input type="hidden" name="accion" value="enviar_contraoferta">
                                <label>Enviar contraoferta (S/): <input class="field" type="number" name="montoContraoferta" step="0.01" min="1" required placeholder="Nuevo monto" <%= bloqueoProveedor ? "disabled" : ""%>></label>
                                <input class="field" type="text" name="notaContraoferta" placeholder="Motivo del presupuesto" style="margin-top:6px;" <%= bloqueoProveedor ? "disabled" : ""%>>
                                <button class="btn btn-outline full" type="submit" <%= bloqueoProveedor ? "disabled" : ""%>>Enviar contraoferta</button>
                            </form>
                        </div>
                    </div>
                    <% } else if ("ACEPTADA".equals(estado) && !adelantoPagado) {%>
                    <div class="auth-note" style="margin-top:12px; text-align:left;"><strong>Trato cerrado.</strong> Esperando pago del 50% de adelanto (S/ <%= mitad%>) para iniciar.</div>
                    <% } else if ("EN_PROCESO".equals(estado)) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-primary full" name="accion" value="finalizar_servicio">Marcar trabajo como finalizado</button>
                    </form>
                    <% } else if ("FINALIZADA".equals(estado) && !yaCalifico) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="calificar_comprador">
                        <strong>Evaluar profesionalismo del cliente</strong>
                        <select class="field" name="puntuacion" style="margin-top:6px;">
                            <option value="5">★★★★★ (5 - Excelente cliente)</option>
                            <option value="4">★★★★☆ (4 - Muy bueno)</option>
                            <option value="3">★★★☆☆ (3 - Regular)</option>
                            <option value="2">★★☆☆☆ (2 - Poco claro / demoras)</option>
                            <option value="1">★☆☆☆☆ (1 - Alerta para otros proveedores)</option>
                        </select>
                        <input class="field" type="text" name="comentario" required placeholder="Comentario sobre puntualidad de pago y trato..." style="margin-top:6px;">
                        <button class="btn btn-primary full" type="submit">Publicar evaluación del cliente</button>
                    </form>
                    <% } %>
                    <% }%>
                    <% if ("COMPRADOR".equals(rol)) { %>
                    <% if ("PENDIENTE".equals(estado)) {%>
                    <div class="<%= bloqueoComprador ? "zona-bloqueada-wrap" : ""%>">
                        <% if (bloqueoComprador) {%>
                        <div class="aviso-flotante"><div class="cuadro-espera"><div style="font-size:20px;">⏳</div><strong>Oferta enviada (S/ <%= precio%>)</strong><span>Esperando que el proveedor acepte o envíe una contraoferta.</span></div></div>
                        <% }%>
                        <div class="<%= bloqueoComprador ? "contenido-borroso" : ""%>">
                            <% if (contraoferta != null) {%>
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <button class="btn btn-primary full" name="accion" value="aceptar_contraoferta" <%= bloqueoComprador ? "disabled" : ""%>>Aceptar contraoferta (S/ <%= contraoferta%>)</button>
                            </form>
                            <% }%>
                            <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:10px; padding-top:10px; border-top:1px solid #eee;">
                                <input type="hidden" name="solicitudId" value="<%= id%>">
                                <input type="hidden" name="accion" value="contraoferta_comprador">
                                <label>Realizar nueva contraoferta (S/): <input class="field" type="number" name="nuevaOferta" step="0.01" min="1" required placeholder="Tu nuevo monto" <%= bloqueoComprador ? "disabled" : ""%>></label>
                                <input class="field" type="text" name="notaOferta" placeholder="Comentario opcional" style="margin-top:6px;" <%= bloqueoComprador ? "disabled" : ""%>>
                                <button class="btn btn-outline full" type="submit" <%= bloqueoComprador ? "disabled" : ""%>>Enviar nueva oferta</button>
                            </form>
                        </div>
                    </div>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:8px;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <button class="btn btn-outline full" name="accion" value="cancelar">Cancelar solicitud</button>
                    </form>
                    <% } else if ("ACEPTADA".equals(estado) && !adelantoPagado) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="pagar_adelanto">
                        <label>Pago 1 (50% Adelanto para iniciar):
                            <select class="field" name="metodo"><option value="TARJETA">Tarjeta</option><option value="YAPE_PLIN">Yape / Plin</option><option value="TRANSFERENCIA">Transferencia</option></select>
                        </label>
                        <button class="btn btn-primary full" type="submit">Pagar 50% Adelanto (S/ <%= mitad%>)</button>
                    </form>
                    <% } else if ("EN_PROCESO".equals(estado)) {%>
                    <div class="auth-note" style="margin-top:10px; text-align:left;"><strong>Trabajo en curso.</strong> Adelanto del 50% pagado. Al terminar el técnico, habilitará el pago del 50% restante.</div>
                    <a class="btn btn-outline full" href="<%=request.getContextPath()%>/boletas" style="margin-top:8px;">Ver Boleta de Adelanto</a>
                    <% } else if ("FINALIZADA".equals(estado) && !saldoPagado) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="pagar_saldo">
                        <label>Pago 2 (50% Saldo Final tras entrega):
                            <select class="field" name="metodo"><option value="TARJETA">Tarjeta</option><option value="YAPE_PLIN">Yape / Plin</option><option value="TRANSFERENCIA">Transferencia</option></select>
                        </label>
                        <button class="btn btn-primary full" type="submit">Pagar 50% Restante (S/ <%= precio.subtract(mitad)%>)</button>
                    </form>
                    <% } else if ("FINALIZADA".equals(estado) && saldoPagado) {%>
                    <a class="btn btn-outline full" href="<%=request.getContextPath()%>/boletas" style="margin-top:8px;">Ver / Imprimir Boletas (50% + 50%)</a>
                    <% if (!yaCalifico) {%>
                    <form method="post" action="<%=request.getContextPath()%>/solicitudes" style="margin-top:12px; padding-top:10px; border-top:1px solid #eee;">
                        <input type="hidden" name="solicitudId" value="<%= id%>">
                        <input type="hidden" name="accion" value="calificar_proveedor">
                        <strong>Calificar servicio del proveedor</strong>
                        <select class="field" name="puntuacion" style="margin-top:6px;">
                            <option value="5">★★★★★ (5 - Excelente trabajo)</option>
                            <option value="4">★★★★☆ (4 - Muy bueno)</option>
                            <option value="3">★★★☆☆ (3 - Aceptable)</option>
                            <option value="2">★★☆☆☆ (2 - Deficiente)</option>
                            <option value="1">★☆☆☆☆ (1 - Mal servicio)</option>
                        </select>
                        <input class="field" type="text" name="comentario" required placeholder="Cuéntanos cómo fue la atención y calidad..." style="margin-top:6px;">
                        <button class="btn btn-primary full" type="submit">Publicar reseña</button>
                    </form>
                    <% } %>
                    <% } %>
                    <% } %>
                </article>
                <% } %>
            </div>
            <% }%>
        </main>
    </body>
</html>
