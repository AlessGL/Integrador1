<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, java.text.SimpleDateFormat" %>
<%!
    private String esc(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    BigDecimal totalCobrado = (BigDecimal) request.getAttribute("totalCobrado");
    BigDecimal porCobrar = (BigDecimal) request.getAttribute("porCobrar");
    List<Map<String, Object>> movimientos = (List<Map<String, Object>>) request.getAttribute("movimientos");
    if (movimientos == null) {
        movimientos = Collections.emptyList();
    }
    SimpleDateFormat fmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Mis Ingresos | ServiciosHogar</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
        <style>
            .kpi-row {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
                gap: 1rem;
                margin: 1.5rem 0;
            }
            .kpi-box {
                background: #fff;
                padding: 1.4rem;
                border-radius: 14px;
                border-left: 5px solid #18794e;
                box-shadow: 0 4px 14px rgba(0,0,0,0.05);
            }
            .kpi-num {
                font-size: 2rem;
                font-weight: 800;
                color: #18794e;
                margin-top: 4px;
            }
            .tabla-ingresos {
                width: 100%;
                border-collapse: collapse;
                background: #fff;
                border-radius: 12px;
                overflow: hidden;
                box-shadow: 0 4px 14px rgba(0,0,0,0.05);
            }
            .tabla-ingresos th, .tabla-ingresos td {
                padding: 14px;
                text-align: left;
                border-bottom: 1px solid #e6eee8;
                font-size: 14px;
            }
            .tabla-ingresos th {
                background: #f1f7f3;
                color: #20352a;
                font-weight: 700;
            }
        </style>
    </head>
    <body>
        <header class="navbar">
            <a class="logo" href="${pageContext.request.contextPath}/panel"><span class="logo-icon">S</span>ServiciosHogar</a>
            <nav>
                <a href="${pageContext.request.contextPath}/perfiles">Proveedores</a>
                <a href="${pageContext.request.contextPath}/servicios">Servicios</a>
                <a href="${pageContext.request.contextPath}/solicitudes">Solicitudes</a>
                <a href="${pageContext.request.contextPath}/ingresos">Mis Ingresos</a>
                <a href="${pageContext.request.contextPath}/mi-perfil">Mi Perfil</a>
                <a class="green" href="${pageContext.request.contextPath}/logout">Cerrar sesión</a>
            </nav>
        </header>

        <main class="section">
            <span class="eyebrow">FINANZAS DEL PROVEEDOR</span>
            <h1>Mis Pagos e Ingresos</h1>
            <p class="muted">Detalle de adelantos del 50% recibidos y saldos finales acreditados por tus servicios.</p>

            <div class="kpi-row">
                <div class="kpi-box">
                    <div class="muted">TOTAL COBRADO (VERIFICADO)</div>
                    <div class="kpi-num">S/ <%= totalCobrado%></div>
                </div>
                <div class="kpi-box" style="border-left-color: #d97706;">
                    <div class="muted">SALDO 50% PENDIENTE EN TRABAJOS ACTIVOS</div>
                    <div class="kpi-num" style="color: #b45309;">S/ <%= porCobrar%></div>
                </div>
            </div>

            <% if (movimientos.isEmpty()) { %>
            <div class="card">
                <h3>Aún no registras pagos recibidos</h3>
                <p class="muted">Cuando un cliente pague el adelanto del 50% de un servicio aceptado, el ingreso aparecerá aquí.</p>
            </div>
            <% } else { %>
            <div style="overflow-x:auto;">
                <table class="tabla-ingresos">
                    <thead>
                        <tr>
                            <th>Referencia</th>
                            <th>Fecha</th>
                            <th>Servicio</th>
                            <th>Cliente</th>
                            <th>Método</th>
                            <th>Monto Cobrado</th>
                            <th>Estado del Servicio</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, Object> m : movimientos) {
                                boolean completo = Boolean.TRUE.equals(m.get("completo"));
                        %>
                        <tr>
                            <td><strong><%= esc((String) m.get("referencia"))%></strong></td>
                            <td><%= m.get("fecha") == null ? "-" : fmt.format(m.get("fecha"))%></td>
                            <td><%= esc((String) m.get("servicio"))%> (#<%= m.get("solicitudId")%>)</td>
                            <td><%= esc((String) m.get("cliente"))%></td>
                            <td><%= esc((String) m.get("metodo"))%></td>
                            <td class="green">S/ <%= m.get("importe")%></td>
                            <td><span class="tag"><%= completo ? "100% PAGADO" : "50% ADELANTO COBRADO"%></span></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
            <% }%>
        </main>
    </body>
</html>
