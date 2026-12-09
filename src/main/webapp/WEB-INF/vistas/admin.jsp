<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal" %>
<%!
    private String esc(Object o) {
        if (o == null) {
            return "";
        }
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    BigDecimal gmvPagado = (BigDecimal) request.getAttribute("gmvPagado");
    BigDecimal gananciaPlataforma = (BigDecimal) request.getAttribute("gananciaPlataforma");
    int totalCompradores = (Integer) request.getAttribute("totalCompradores");
    int compradoresContratando = (Integer) request.getAttribute("compradoresContratando");
    int compradoresConcretados = (Integer) request.getAttribute("compradoresConcretados");
    int provTrabajando = (Integer) request.getAttribute("provTrabajando");
    int provEsperando = (Integer) request.getAttribute("provEsperando");
    int provNoDisponibles = (Integer) request.getAttribute("provNoDisponibles");

    Map<String, Integer> estadosSolicitudes = (Map<String, Integer>) request.getAttribute("estadosSolicitudes");
    Map<String, Integer> topSolicitados = (Map<String, Integer>) request.getAttribute("topSolicitados");
    Map<String, BigDecimal> topRemunerados = (Map<String, BigDecimal>) request.getAttribute("topRemunerados");
    Map<String, BigDecimal> finanzasCategoria = (Map<String, BigDecimal>) request.getAttribute("finanzasCategoria");

    List<Map<String, Object>> proveedores = (List<Map<String, Object>>) request.getAttribute("proveedoresGestion");
    List<Map<String, Object>> transacciones = (List<Map<String, Object>>) request.getAttribute("transaccionesGestion");
    List<Map<String, Object>> categorias = (List<Map<String, Object>>) request.getAttribute("categoriasGestion");
    List<Map<String, Object>> servicios = (List<Map<String, Object>>) request.getAttribute("serviciosGestion");
    List<Map<String, Object>> usuarios = (List<Map<String, Object>>) request.getAttribute("usuariosGestion");
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Panel Administrador | ServiciosHogar</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <style>
            .tabs-bar {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
                margin: 1.5rem 0;
                border-bottom: 2px solid #e2e8f0;
                padding-bottom: 10px;
            }
            .tab-btn {
                background: #fff;
                border: 1px solid #cbd5e1;
                padding: 10px 16px;
                border-radius: 10px;
                font-weight: 700;
                cursor: pointer;
                color: #334155;
                font-size: 13.5px;
            }
            .tab-btn.active {
                background: #18794e;
                color: #fff;
                border-color: #18794e;
            }
            .tab-pane {
                display: none;
            }
            .tab-pane.active {
                display: block;
            }
            .kpi-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
                gap: 1rem;
                margin-bottom: 1.5rem;
            }
            .kpi-card {
                background: #fff;
                border-radius: 12px;
                padding: 1.2rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.06);
                border-left: 4px solid #18794e;
            }
            .kpi-value {
                font-size: 1.85rem;
                font-weight: 800;
                color: #14532d;
                margin: 4px 0;
            }
            .kpi-label {
                font-size: 0.8rem;
                color: #64748b;
                text-transform: uppercase;
                font-weight: 700;
            }
            .charts-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(360px, 1fr));
                gap: 1.5rem;
            }
            .chart-box, .admin-panel {
                background: #fff;
                border-radius: 12px;
                padding: 1.4rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.06);
                margin-bottom: 1.5rem;
            }
            .admin-table {
                width: 100%;
                border-collapse: collapse;
                margin-top: 1rem;
                font-size: 0.9rem;
            }
            .admin-table th, .admin-table td {
                padding: 0.75rem;
                text-align: left;
                border-bottom: 1px solid #e2e8f0;
            }
            .admin-table th {
                background: #f8fafc;
                color: #475569;
                font-weight: 700;
            }
            .badge {
                padding: 0.25rem 0.6rem;
                border-radius: 999px;
                font-size: 0.78rem;
                font-weight: 700;
            }
            .badge-ok {
                background: #dcfce7;
                color: #166534;
            }
            .badge-warn {
                background: #fef3c7;
                color: #92400e;
            }
            .badge-err {
                background: #fee2e2;
                color: #991b1b;
            }
            .btn-sm {
                padding: 0.35rem 0.7rem;
                font-size: 0.8rem;
                border-radius: 6px;
                border: none;
                cursor: pointer;
                font-weight: 600;
            }
            .btn-approve {
                background: #16a34a;
                color: #fff;
            }
            .btn-reject {
                background: #dc2626;
                color: #fff;
            }
            .btn-neutral {
                background: #475569;
                color: #fff;
            }
        </style>
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="${pageContext.request.contextPath}/admin"><span class="logo-icon">S</span>ServiciosHogar <small style="font-size:0.75rem;opacity:0.8;">| ADMIN</small></a>
            <nav>
                <a href="${pageContext.request.contextPath}/admin">Panel Admin</a>
                <a href="${pageContext.request.contextPath}/perfiles">Proveedores</a>
                <a href="${pageContext.request.contextPath}/servicios">Servicios</a>
                <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
            </nav>
        </header>
        <main class="section">
            <span class="eyebrow">CENTRO DE CONTROL EJECUTIVO</span>
            <h1>Panel de Administración General</h1>
            <% if ("1".equals(request.getParameter("ok"))) { %><div class="success">Cambios aplicados correctamente en la base de datos.</div><% }%>

            <div class="tabs-bar">
                <button class="tab-btn active" onclick="abrirTab('tab-finanzas', this)">📊 Resumen y Finanzas</button>
                <button class="tab-btn" onclick="abrirTab('tab-proveedores', this)">👷 Proveedores (<%= provEsperando%> pendientes)</button>
                <button class="tab-btn" onclick="abrirTab('tab-transacciones', this)">💳 Transacciones y Comisiones</button>
                <button class="tab-btn" onclick="abrirTab('tab-catalogo', this)">🗂️ Catálogo y Categorías</button>
                <button class="tab-btn" onclick="abrirTab('tab-usuarios', this)">👥 Control de Usuarios</button>
            </div>

            <div id="tab-finanzas" class="tab-pane active">
                <div class="kpi-grid">
                    <div class="kpi-card"><div class="kpi-label">Ganancia Plataforma (10%)</div><div class="kpi-value">S/ <%= gananciaPlataforma%></div><small class="muted">Comisión neta recaudada</small></div>
                    <div class="kpi-card" style="border-left-color:#0284c7;"><div class="kpi-label">Volumen Bruto Pagado</div><div class="kpi-value" style="color:#0369a1;">S/ <%= gmvPagado%></div><small class="muted">Adelantos + saldos aprobados</small></div>
                    <div class="kpi-card" style="border-left-color:#7c3aed;"><div class="kpi-label">Compradores</div><div class="kpi-value" style="color:#5b21b6;"><%= totalCompradores%></div><small class="muted"><%= compradoresConcretados%> con servicios pagados</small></div>
                    <div class="kpi-card" style="border-left-color:#d97706;"><div class="kpi-label">Proveedores Activos</div><div class="kpi-value" style="color:#b45309;"><%= provTrabajando%></div><small class="muted"><%= provEsperando%> esperando aprobación</small></div>
                </div>
                <div class="charts-grid">
                    <div class="chart-box"><h3>1. Ganancia Plataforma (10%) vs Pago Proveedores (90%)</h3><canvas id="chartFinanzasCat"></canvas></div>
                    <div class="chart-box"><h3>2. Top Servicios Más Solicitados</h3><canvas id="chartTopSolicitados"></canvas></div>
                    <div class="chart-box"><h3>3. Tipos de Servicio Más Remunerados en Total (S/)</h3><canvas id="chartTopRemunerados"></canvas></div>
                    <div class="chart-box"><h3>4. Embudo de Actividad de Compradores</h3><canvas id="chartCompradores"></canvas></div>
                    <div class="chart-box"><h3>5. Disponibilidad de Proveedores</h3><canvas id="chartProveedores"></canvas></div>
                    <div class="chart-box"><h3>6. Estado de Solicitudes</h3><canvas id="chartSolicitudes"></canvas></div>
                </div>
            </div>
            <div id="tab-proveedores" class="tab-pane">
                <section class="admin-panel">
                    <h2>Verificación de Proveedores</h2>
                    <p class="muted">Solo los proveedores aprobados pueden publicar servicios en el catálogo.</p>
                    <div style="overflow-x:auto;">
                        <table class="admin-table">
                            <thead><tr><th>Técnico</th><th>Correo</th><th>Experiencia</th><th>Tarifa</th><th>Estado</th><th>Acciones</th></tr></thead>
                            <tbody>
                                <% for (Map<String, Object> p : proveedores) {
                                        String ver = String.valueOf(p.get("verificacion"));%>
                                <tr>
                                    <td><strong><%= esc(p.get("nombre"))%></strong></td>
                                    <td><%= esc(p.get("correo"))%></td>
                                    <td><%= esc(p.get("experiencia"))%> años</td>
                                    <td>S/ <%= esc(p.get("tarifa"))%></td>
                                    <td><span class="badge <%= "APROBADO".equals(ver) ? "badge-ok" : ("PENDIENTE".equals(ver) ? "badge-warn" : "badge-err")%>"><%= ver%></span></td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/admin" style="display:inline;">
                                            <input type="hidden" name="accion" value="verificar_proveedor">
                                            <input type="hidden" name="perfilId" value="<%= p.get("id")%>">
                                            <% if (!"APROBADO".equals(ver)) { %>
                                            <button class="btn-sm btn-approve" name="estado" value="APROBADO">Aprobar</button>
                                            <% } %>
                                            <% if (!"RECHAZADO".equals(ver)) {%>
                                            <button class="btn-sm btn-reject" name="estado" value="RECHAZADO"><%= "APROBADO".equals(ver) ? "Revocar" : "Rechazar"%></button>
                                            <% } %>
                                        </form>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <div id="tab-transacciones" class="tab-pane">
                <section class="admin-panel">
                    <h2>Auditoría de Pagos y Comisiones (10%)</h2>
                    <div style="overflow-x:auto;">
                        <table class="admin-table">
                            <thead><tr><th>Referencia</th><th>Fecha</th><th>Servicio</th><th>Cliente</th><th>Proveedor</th><th>Pagado (100%)</th><th>Comisión (10%)</th><th>Neto Técnico</th></tr></thead>
                            <tbody>
                                <% for (Map<String, Object> t : transacciones) {%>
                                <tr>
                                    <td><strong><%= esc(t.get("referencia"))%></strong></td>
                                    <td><%= esc(t.get("fecha"))%></td>
                                    <td><%= esc(t.get("servicio"))%></td>
                                    <td><%= esc(t.get("comprador"))%></td>
                                    <td><%= esc(t.get("proveedor"))%></td>
                                    <td>S/ <%= esc(t.get("importe"))%></td>
                                    <td class="green"><strong>+ S/ <%= esc(t.get("comision"))%></strong></td>
                                    <td>S/ <%= esc(t.get("netoProveedor"))%></td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>

            <div id="tab-catalogo" class="tab-pane">
                <section class="admin-panel">
                    <h2>Categorías de Servicio</h2>
                    <form method="post" action="${pageContext.request.contextPath}/admin" style="display:flex; gap:0.5rem; max-width:450px; margin:1rem 0;">
                        <input type="hidden" name="accion" value="crear_categoria">
                        <input class="field" type="text" name="nombre" placeholder="Ej. Cerrajería, Jardinería..." required>
                        <button class="btn btn-primary" type="submit">Agregar</button>
                    </form>
                    <div style="display:flex; flex-wrap:wrap; gap:0.5rem;">
                        <% for (Map<String, Object> cat : categorias) {%>
                        <span class="badge badge-ok" style="font-size:0.88rem; padding:0.4rem 0.85rem;"><%= esc(cat.get("nombre"))%></span>
                        <% } %>
                    </div>
                </section>
                <section class="admin-panel">
                    <h2>Moderación de Servicios Publicados</h2>
                    <div style="overflow-x:auto;">
                        <table class="admin-table">
                            <thead><tr><th>Servicio</th><th>Categoría</th><th>Proveedor</th><th>Precio</th><th>Estado</th><th>Acción</th></tr></thead>
                            <tbody>
                                <% for (Map<String, Object> s : servicios) {
                                        boolean act = (Boolean) s.get("activo");%>
                                <tr>
                                    <td><strong><%= esc(s.get("titulo"))%></strong></td>
                                    <td><%= esc(s.get("categoria"))%></td>
                                    <td><%= esc(s.get("proveedor"))%></td>
                                    <td>S/ <%= esc(s.get("precio"))%></td>
                                    <td><span class="badge <%= act ? "badge-ok" : "badge-err"%>"><%= act ? "ACTIVO" : "OCULTO"%></span></td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/admin" style="display:inline;">
                                            <input type="hidden" name="accion" value="toggle_servicio">
                                            <input type="hidden" name="servicioId" value="<%= s.get("id")%>">
                                            <input type="hidden" name="activo" value="<%= !act%>">
                                            <button class="btn-sm btn-neutral" type="submit"><%= act ? "Ocultar" : "Activar"%></button>
                                        </form>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>
            <div id="tab-usuarios" class="tab-pane">
                <section class="admin-panel">
                    <h2>Control de Cuentas de Usuario</h2>
                    <div style="overflow-x:auto;">
                        <table class="admin-table">
                            <thead><tr><th>Nombre</th><th>Correo</th><th>Rol</th><th>Estado</th><th>Acción</th></tr></thead>
                            <tbody>
                                <% for (Map<String, Object> u : usuarios) {
                                        String est = String.valueOf(u.get("estado"));%>
                                <tr>
                                    <td><%= esc(u.get("nombre"))%></td>
                                    <td><%= esc(u.get("correo"))%></td>
                                    <td><strong><%= esc(u.get("rol"))%></strong></td>
                                    <td><span class="badge <%= "ACTIVO".equals(est) ? "badge-ok" : "badge-err"%>"><%= est%></span></td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/admin" style="display:inline;">
                                            <input type="hidden" name="accion" value="estado_usuario">
                                            <input type="hidden" name="usuarioId" value="<%= u.get("id")%>">
                                            <% if ("ACTIVO".equals(est)) { %>
                                            <button class="btn-sm btn-reject" name="estado" value="BLOQUEADO">Bloquear</button>
                                            <% } else { %>
                                            <button class="btn-sm btn-approve" name="estado" value="ACTIVO">Reactivar</button>
                                            <% } %>
                                        </form>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>
            </div>
        </main>

        <script>
            function abrirTab(id, btn) {
            document.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            document.getElementById(id).classList.add('active');
            btn.classList.add('active');
            }

            new Chart(document.getElementById('chartFinanzasCat'), {
            type: 'bar',
                    data: {
                    labels: [<% for (String k : finanzasCategoria.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [
                            { label: 'Comisión Plataforma (10%)', data: [<% for (BigDecimal v : finanzasCategoria.values()) {%><%= v.multiply(new BigDecimal("0.10")).setScale(2, java.math.RoundingMode.HALF_UP)%>,<% } %>], backgroundColor: '#16a34a' },
                            { label: 'Pago Neto Proveedores (90%)', data: [<% for (BigDecimal v : finanzasCategoria.values()) {%><%= v.multiply(new BigDecimal("0.90")).setScale(2, java.math.RoundingMode.HALF_UP)%>,<% } %>], backgroundColor: '#0284c7' }
                            ]
                    },
                    options: { responsive: true }
            });
            new Chart(document.getElementById('chartTopSolicitados'), {
            type: 'bar',
                    data: {
                    labels: [<% for (String k : topSolicitados.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [{ label: 'Solicitudes', data: [<% for (Integer v : topSolicitados.values()) {%><%= v%>,<% } %>], backgroundColor: '#7c3aed', borderRadius: 6 }]
                    },
                    options: { indexAxis: 'y', responsive: true, plugins: { legend: { display: false } }, scales: { x: { beginAtZero: true, ticks: { stepSize: 1 } } } }
            });
            new Chart(document.getElementById('chartTopRemunerados'), {
            type: 'bar',
                    data: {
                    labels: [<% for (String k : topRemunerados.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [{ label: 'Ingresos Brutos (S/)', data: [<% for (BigDecimal v : topRemunerados.values()) {%><%= v%>,<% }%>], backgroundColor: '#0f766e', borderRadius: 6 }]
                    },
                    options: { indexAxis: 'y', responsive: true, plugins: { legend: { display: false } }, scales: { x: { beginAtZero: true } } }
            });
            new Chart(document.getElementById('chartCompradores'), {
            type: 'bar',
                    data: {
                    labels: ['Registrados', 'Solicitaron', 'Pagaron Adelanto'],
                            datasets: [{ data: [<%= totalCompradores%>, <%= compradoresContratando%>, <%= compradoresConcretados%>], backgroundColor: ['#166534', '#0284c7', '#15803d'], borderRadius: 6 }]
                    },
                    options: { responsive: true, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true, ticks: { stepSize: 1 } } } }
            });
            new Chart(document.getElementById('chartProveedores'), {
            type: 'doughnut',
                    data: {
                    labels: ['Trabajando', 'En Espera', 'No Disponibles'],
                            datasets: [{ data: [<%= provTrabajando%>, <%= provEsperando%>, <%= provNoDisponibles%>], backgroundColor: ['#16a34a', '#f59e0b', '#94a3b8'] }]
                    },
                    options: { responsive: true }
            });
            new Chart(document.getElementById('chartSolicitudes'), {
            type: 'pie',
                    data: {
                    labels: [<% for (String k : estadosSolicitudes.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [{ data: [<% for (Integer v : estadosSolicitudes.values()) {%><%= v%>,<% }%>], backgroundColor: ['#f59e0b', '#0284c7', '#8b5cf6', '#16a34a', '#ef4444', '#64748b'] }]
                    },
                    options: { responsive: true }
            });
        </script>
    </body>
</html>
