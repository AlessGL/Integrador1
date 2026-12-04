<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal" %>
<%!
    private String esc(Object o) {
        if (o == null) {
            return "";
        }
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>
<%
    int totalCompradores = (Integer) request.getAttribute("totalCompradores");
    int compradoresContratando = (Integer) request.getAttribute("compradoresContratando");
    int compradoresConcretados = (Integer) request.getAttribute("compradoresConcretados");
    int provTrabajando = (Integer) request.getAttribute("provTrabajando");
    int provEsperando = (Integer) request.getAttribute("provEsperando");
    int provNoDisponibles = (Integer) request.getAttribute("provNoDisponibles");
    BigDecimal totalIngresos = (BigDecimal) request.getAttribute("totalIngresos");

    Map<String, Integer> estadosSolicitudes = (Map<String, Integer>) request.getAttribute("estadosSolicitudes");
    Map<String, Integer> demandaCategorias = (Map<String, Integer>) request.getAttribute("demandaCategorias");

    List<Map<String, Object>> proveedores = (List<Map<String, Object>>) request.getAttribute("proveedoresGestion");
    List<Map<String, Object>> usuarios = (List<Map<String, Object>>) request.getAttribute("usuariosGestion");
    List<Map<String, Object>> categorias = (List<Map<String, Object>>) request.getAttribute("categoriasGestion");
    List<Map<String, Object>> servicios = (List<Map<String, Object>>) request.getAttribute("serviciosGestion");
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
            .kpi-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
                gap: 1rem;
                margin: 1.5rem 0;
            }
            .kpi-card {
                background: #fff;
                border-radius: 12px;
                padding: 1.25rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.06);
                border-left: 4px solid #166534;
            }
            .kpi-value {
                font-size: 2rem;
                font-weight: 700;
                color: #14532d;
                margin: 0.25rem 0;
            }
            .kpi-label {
                font-size: 0.85rem;
                color: #64748b;
                text-transform: uppercase;
                letter-spacing: 0.05em;
            }
            .charts-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(380px, 1fr));
                gap: 1.5rem;
                margin: 1.5rem 0 2.5rem;
            }
            .chart-box, .admin-panel {
                background: #fff;
                border-radius: 12px;
                padding: 1.5rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.06);
                margin-bottom: 1.5rem;
            }
            .admin-table {
                width: 100%;
                border-collapse: collapse;
                margin-top: 1rem;
                font-size: 0.92rem;
            }
            .admin-table th, .admin-table td {
                padding: 0.75rem;
                text-align: left;
                border-bottom: 1px solid #e2e8f0;
            }
            .admin-table th {
                background: #f8fafc;
                color: #475569;
                font-weight: 600;
            }
            .badge {
                padding: 0.25rem 0.6rem;
                border-radius: 999px;
                font-size: 0.78rem;
                font-weight: 600;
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
            <a class="logo" href="${pageContext.request.contextPath}/admin">
                <span class="logo-icon">S</span> ServiciosHogar <small style="font-size:0.75rem;opacity:0.8;">| ADMIN</small>
            </a>
            <nav>
                <a href="#estadisticas">Estadísticas</a>
                <a href="#proveedores">Proveedores</a>
                <a href="#categorias">Categorías</a>
                <a href="#usuarios">Usuarios</a>
                <a href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
            </nav>
        </header>

        <main class="section" id="estadisticas">
            <span class="eyebrow">CENTRO DE CONTROL</span>
            <h1>Panel de Administración General</h1>

            <% if ("1".equals(request.getParameter("ok"))) { %>
            <div class="success">Cambios guardados correctamente en la base de datos.</div>
            <% }%>

            <div class="kpi-grid">
                <div class="kpi-card">
                    <div class="kpi-label">Compradores</div>
                    <div class="kpi-value"><%= totalCompradores%></div>
                    <small class="muted"><%= compradoresContratando%> solicitaron servicios</small>
                </div>
                <div class="kpi-card" style="border-left-color: #0284c7;">
                    <div class="kpi-label">Proveedores Trabajando</div>
                    <div class="kpi-value"><%= provTrabajando%></div>
                    <small class="muted">Aprobados y disponibles</small>
                </div>
                <div class="kpi-card" style="border-left-color: #d97706;">
                    <div class="kpi-label">En Espera de Aprobación</div>
                    <div class="kpi-value"><%= provEsperando%></div>
                    <small class="muted">Solicitudes de técnicos</small>
                </div>
                <div class="kpi-card" style="border-left-color: #7c3aed;">
                    <div class="kpi-label">Volumen Acordado</div>
                    <div class="kpi-value">S/ <%= totalIngresos%></div>
                    <small class="muted">Servicios aceptados/finalizados</small>
                </div>
            </div>

            <div class="charts-grid">
                <div class="chart-box">
                    <h3>1. Embudo de Actividad de Compradores</h3>
                    <canvas id="chartCompradores"></canvas>
                </div>
                <div class="chart-box">
                    <h3>2. Estado de Proveedores</h3>
                    <canvas id="chartProveedores"></canvas>
                </div>
                <div class="chart-box">
                    <h3>3. Estado de Solicitudes</h3>
                    <canvas id="chartSolicitudes"></canvas>
                </div>
                <div class="chart-box">
                    <h3>4. Demanda por Categoría</h3>
                    <canvas id="chartCategorias"></canvas>
                </div>
            </div>
            <section class="admin-panel" id="proveedores">
                <h2>Verificación de Proveedores</h2>
                <p class="muted">Aprueba o rechaza a los técnicos registrados para que aparezcan en el catálogo.</p>
                <div style="overflow-x:auto;">
                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Técnico</th>
                                <th>Correo</th>
                                <th>Experiencia</th>
                                <th>Tarifa</th>
                                <th>Estado</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> p : proveedores) {
                                    String ver = String.valueOf(p.get("verificacion"));
                            %>
                            <tr>
                                <td><strong><%= esc(p.get("nombre"))%></strong></td>
                                <td><%= esc(p.get("correo"))%></td>
                                <td><%= esc(p.get("experiencia"))%> años</td>
                                <td>S/ <%= esc(p.get("tarifa"))%></td>
                                <td>
                                    <span class="badge <%= "APROBADO".equals(ver) ? "badge-ok" : ("PENDIENTE".equals(ver) ? "badge-warn" : "badge-err")%>">
                                        <%= ver%>
                                    </span>
                                </td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/admin" style="display:inline;">
                                        <input type="hidden" name="accion" value="verificar_proveedor">
                                        <input type="hidden" name="perfilId" value="<%= p.get("id")%>">
                                        <button class="btn-sm btn-approve" name="estado" value="APROBADO">Aprobar</button>
                                        <button class="btn-sm btn-reject" name="estado" value="RECHAZADO">Rechazar</button>
                                    </form>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </section>

            <section class="admin-panel" id="categorias">
                <h2>Categorías de Servicio</h2>
                <p class="muted">Agrega nuevas especialidades disponibles para los proveedores.</p>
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

            <section class="admin-panel" id="servicios">
                <h2>Moderación de Servicios Publicados</h2>
                <div style="overflow-x:auto;">
                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Servicio</th>
                                <th>Categoría</th>
                                <th>Proveedor</th>
                                <th>Precio</th>
                                <th>Visibilidad</th>
                                <th>Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> s : servicios) {
                                    boolean act = (Boolean) s.get("activo");
                            %>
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

            <section class="admin-panel" id="usuarios">
                <h2>Control de Cuentas de Usuario</h2>
                <div style="overflow-x:auto;">
                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Nombre</th>
                                <th>Correo</th>
                                <th>Rol</th>
                                <th>Estado</th>
                                <th>Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map<String, Object> u : usuarios) {
                                    String est = String.valueOf(u.get("estado"));
                            %>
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
                            <% }%>
                        </tbody>
                    </table>
                </div>
            </section>
        </main>

        <script>
            new Chart(document.getElementById('chartCompradores'), {
            type: 'bar',
                    data: {
                    labels: ['Registrados', 'Solicitaron Servicio', 'Servicio Concretado'],
                            datasets: [{
                            label: 'Compradores',
                                    data: [<%= totalCompradores%>, <%= compradoresContratando%>, <%= compradoresConcretados%>],
                                    backgroundColor: ['#166534', '#0284c7', '#15803d'],
                                    borderRadius: 6
                            }]
                    },
                    options: { responsive: true, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true, ticks: { stepSize: 1 } } } }
            });
            new Chart(document.getElementById('chartProveedores'), {
            type: 'doughnut',
                    data: {
                    labels: ['Trabajando (Disponibles)', 'En Espera (Pendientes)', 'No Disponibles'],
                            datasets: [{
                            data: [<%= provTrabajando%>, <%= provEsperando%>, <%= provNoDisponibles%>],
                                    backgroundColor: ['#16a34a', '#f59e0b', '#94a3b8']
                            }]
                    },
                    options: { responsive: true }
            });
            new Chart(document.getElementById('chartSolicitudes'), {
            type: 'pie',
                    data: {
                    labels: [<% for (String k : estadosSolicitudes.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [{
                            data: [<% for (Integer v : estadosSolicitudes.values()) {%><%= v%>,<% } %>],
                                    backgroundColor: ['#f59e0b', '#0284c7', '#8b5cf6', '#16a34a', '#ef4444', '#64748b']
                            }]
                    },
                    options: { responsive: true }
            });
            new Chart(document.getElementById('chartCategorias'), {
            type: 'bar',
                    data: {
                    labels: [<% for (String k : demandaCategorias.keySet()) {%>'<%= k%>',<% } %>],
                            datasets: [{
                            label: 'Solicitudes',
                                    data: [<% for (Integer v : demandaCategorias.values()) {%><%= v%>,<% }%>],
                                    backgroundColor: '#0f766e',
                                    borderRadius: 6
                            }]
                    },
                    options: { indexAxis: 'y', responsive: true, plugins: { legend: { display: false } }, scales: { x: { beginAtZero: true, ticks: { stepSize: 1 } } } }
            });
        </script>
    </body>
</html>
