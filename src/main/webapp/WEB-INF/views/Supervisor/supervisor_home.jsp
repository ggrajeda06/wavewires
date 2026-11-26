<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="filasSegmentos" type="java.util.ArrayList<java.util.LinkedHashMap<java.lang.String, java.lang.String>>" scope="request" />
<jsp:useBean id="filasIncidencias" type="java.util.ArrayList<java.util.LinkedHashMap<java.lang.String, java.lang.String>>" scope="request" />
<jsp:useBean id="filasMantenimientos" type="java.util.ArrayList<java.util.LinkedHashMap<java.lang.String, java.lang.String>>" scope="request" />
<jsp:useBean id="filasCapacidadClientes" type="java.util.ArrayList<java.util.LinkedHashMap<java.lang.String, java.lang.String>>" scope="request" />
<%!
    private String esc(String texto) {
        if (texto == null) {
            return "";
        }
        // las listas vienen una por línea (para el PDF); en la tabla se muestran separadas por coma
        return texto.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;").replace("\n", ", ");
    }

    private String colorBarra(String utilizacion) {
        double valor = Double.parseDouble(utilizacion);
        if (valor > 95) {
            return "bg-danger";
        } else if (valor >= 80) {
            return "bg-warning";
        }
        return "bg-primary";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>OceanLink</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
    <jsp:include page="sidebarSupervisor.jsp">
        <jsp:param name="menu" value="Estado general de la red"/>
    </jsp:include>
    <main class="col p-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h1 class="h3 fw-bold mb-0">Estado general de la red</h1>
            <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
        </div>
        <%-- Contador --%>
        <%
            int noOperativos = (Integer) request.getAttribute("segmentosNoOperativos");
            int incActivas = (Integer) request.getAttribute("incidenciasActivas");
            int servAfectados = (Integer) request.getAttribute("serviciosAfectados");
            String[][] kpis = {
                {"bi-speedometer2", "primary", String.valueOf(request.getAttribute("utilizacionRed")), "Utilización de la red"},
                {"bi-check-circle", "success", String.valueOf(request.getAttribute("segmentosOperativos")), "Segmentos operativos"},
                {"bi-exclamation-octagon", noOperativos > 0 ? "warning" : "secondary", String.valueOf(noOperativos), "Segmentos no operativos"},
                {"bi-exclamation-triangle", incActivas > 0 ? "warning" : "secondary", String.valueOf(incActivas), "Incidencias activas"},
                {"bi-hdd-rack", servAfectados > 0 ? "warning" : "secondary", String.valueOf(servAfectados), "Servicios afectados · " + request.getAttribute("clientesAfectados") + " clientes"},
                {"bi-tools", "info", String.valueOf(request.getAttribute("mantenimientosProgramados")), "Mantenimientos programados"}
            };
        %>
        <div class="row g-3 mb-4">
            <% for (String[] k : kpis) { %>
            <div class="col-6 col-lg-4">
                <div class="card h-100"><div class="card-body d-flex align-items-center gap-3">
                    <span class="rounded-circle bg-<%=k[1]%>-subtle text-<%=k[1]%>-emphasis d-inline-flex align-items-center justify-content-center p-3"><i class="bi <%=k[0]%> fs-4 lh-1"></i></span>
                    <div>
                        <div class="fs-2 fw-semibold lh-1"><%=k[2]%></div>
                        <div class="small text-body-secondary mt-1"><%=k[3]%></div>
                    </div>
                </div></div>
            </div>
            <% } %>
        </div>
        <section class="card mb-4" aria-labelledby="tituloCapacidad">
            <div class="card-body p-3 p-lg-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <h2 class="h6 fw-semibold mb-0" id="tituloCapacidad">Capacidad de la red</h2><button type="button" class="btn btn-light border btn-sm" data-bs-toggle="modal" data-bs-target="#modalCapacidad">Más detalles</button>
                </div>
                <div class="row g-3 mb-4">
                    <div class="col-12 col-sm-6 col-xl-3"><div class="border rounded p-3 h-100"><span class="text-body-secondary small">Capacidad total</span><p class="fs-4 fw-semibold mb-0 mt-2"><%=request.getAttribute("capTotal")%></p></div></div>
                    <div class="col-12 col-sm-6 col-xl-3"><div class="border rounded p-3 h-100"><span class="text-body-secondary small"><i class="bi bi-square-fill text-primary me-1"></i>Capacidad en uso</span><p class="fs-4 fw-semibold mb-0 mt-2"><%=request.getAttribute("capUsada")%></p></div></div>
                    <div class="col-12 col-sm-6 col-xl-3"><div class="border rounded p-3 h-100"><span class="text-body-secondary small"><i class="bi bi-square-fill text-info me-1"></i>Capacidad reservada</span><p class="fs-4 fw-semibold mb-0 mt-2"><%=request.getAttribute("capReservada")%></p></div></div>
                    <div class="col-12 col-sm-6 col-xl-3"><div class="border rounded p-3 h-100"><span class="text-body-secondary small"><i class="bi bi-square-fill text-body-tertiary me-1"></i>Capacidad disponible</span><p class="fs-4 fw-semibold mb-0 mt-2"><%=request.getAttribute("capDisponible")%></p></div></div>
                </div>
                <div class="border rounded p-3">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                        <h3 class="h6 mb-0">Más utilizados</h3>
                        <span class="small text-body-secondary"><%=request.getAttribute("segmentosAltaUtilizacion")%> con utilización alta o crítica</span>
                    </div>
                    <div class="row g-3">
                        <% for (int i = 0; i < filasSegmentos.size() && i < 6; i++) {
                               LinkedHashMap<String, String> s = filasSegmentos.get(i); %>
                        <div class="col-12 col-lg-6">
                            <div class="d-flex justify-content-between small mb-1"><span><%=esc(s.get("ID"))%> · <%=esc(s.get("Ruta"))%></span><span><%=esc(s.get("Utilización"))%></span></div>
                            <div class="progress" role="progressbar" aria-label="Utilización de <%=esc(s.get("ID"))%>" aria-valuenow="<%=s.get("UtilizacionValor")%>" aria-valuemin="0" aria-valuemax="100">
                                <div class="progress-bar <%=colorBarra(s.get("UtilizacionValor"))%>" style="width: <%=s.get("UtilizacionValor")%>%"></div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </section>
        <div class="row g-4">
            <div class="col-12 col-xl-6">
                <section class="card h-100" aria-labelledby="tituloIncidencias">
                    <div class="card-body">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3"><h2 class="h6 fw-semibold mb-0" id="tituloIncidencias">Incidencias activas</h2><button type="button" class="btn btn-light border btn-sm" data-bs-toggle="modal" data-bs-target="#modalIncidencias">Más detalles</button></div>
                        <div class="table-responsive" tabindex="0" role="region" aria-label="Listado de incidencias">
                            <table class="table table-hover align-middle mb-0">
                                <thead><tr><th scope="col">ID de incidencia</th><th scope="col">Segmentos</th><th scope="col">Estado</th><th scope="col">Severidad</th></tr></thead>
                                <tbody>
                                <% for (LinkedHashMap<String, String> inc : filasIncidencias) { %>
                                <tr>
                                    <th scope="row" class="fw-normal"><%=esc(inc.get("Incidencia"))%></th>
                                    <td><%=esc(inc.get("Segmentos afectados"))%></td>
                                    <td><span class="<%=Grafico.claseEstado(inc.get("Estado"))%>"><%=esc(inc.get("Estado"))%></span></td>
                                    <td><span class="<%=Grafico.claseSeveridad(inc.get("Severidad"))%>"><%=esc(inc.get("Severidad"))%></span></td>
                                </tr>
                                <% } %>
                                <% if (filasIncidencias.isEmpty()) { %>
                                <tr><td colspan="4" class="text-center text-body-secondary py-4">No hay incidencias activas.</td></tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </section>
            </div>
            <div class="col-12 col-xl-6">
                <section class="card h-100" aria-labelledby="tituloMantenimientos">
                    <div class="card-body">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3"><h2 class="h6 fw-semibold mb-0" id="tituloMantenimientos">Mantenimientos programados</h2><button type="button" class="btn btn-light border btn-sm" data-bs-toggle="modal" data-bs-target="#modalMantenimientos">Más detalles</button></div>
                        <div class="table-responsive" tabindex="0" role="region" aria-label="Listado de mantenimientos">
                            <table class="table table-hover align-middle mb-0">
                                <thead><tr><th scope="col">ID de mantenimiento</th><th scope="col">Infraestructura</th><th scope="col">Tipo</th><th scope="col">Fecha</th></tr></thead>
                                <tbody>
                                <% int pendientes = 0;
                                   for (LinkedHashMap<String, String> m : filasMantenimientos) {
                                       if (!"Pendiente".equals(m.get("Estado"))) {
                                           continue;
                                       }
                                       pendientes++; %>
                                <tr>
                                    <th scope="row" class="fw-normal"><%=esc(m.get("ID"))%></th>
                                    <td><%=esc(m.get("Infraestructura"))%></td>
                                    <td><%=esc(m.get("Tipo"))%></td>
                                    <td><%=esc(m.get("Fecha"))%></td>
                                </tr>
                                <% } %>
                                <% if (pendientes == 0) { %>
                                <tr><td colspan="4" class="text-center text-body-secondary py-4">No hay mantenimientos programados.</td></tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </section>
            </div>
        </div>
        <section class="card mt-4" aria-labelledby="tituloCapacidadClientes">
            <div class="card-body">
                <h2 class="h6 fw-semibold mb-3" id="tituloCapacidadClientes">Capacidad contratada por cliente</h2>
                <div class="table-responsive" tabindex="0" role="region" aria-label="Capacidad contratada por cliente">
                    <table class="table table-hover align-middle mb-0">
                        <thead><tr><th scope="col">Cliente</th><th scope="col">Servicios vigentes</th><th scope="col">Capacidad contratada</th></tr></thead>
                        <tbody>
                        <% for (LinkedHashMap<String, String> c : filasCapacidadClientes) { %>
                        <tr>
                            <th scope="row" class="fw-normal"><%=esc(c.get("Razón Social"))%></th>
                            <td><%=esc(c.get("Servicios vigentes"))%></td>
                            <td><%=esc(c.get("Capacidad contratada"))%></td>
                        </tr>
                        <% } %>
                        <% if (filasCapacidadClientes.isEmpty()) { %>
                        <tr><td colspan="3" class="text-center text-body-secondary py-4">No hay clientes registrados.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
    </main>
</div>

<div class="modal fade" id="modalCapacidad" tabindex="-1" aria-labelledby="modalCapacidadTitulo" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header"><h2 class="modal-title fs-5" id="modalCapacidadTitulo">Capacidad por segmento</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div>
            <div class="modal-body">
                <div class="table-responsive" tabindex="0" role="region" aria-label="Capacidad por segmento">
                    <table class="table table-hover align-middle mb-0">
                        <thead><tr><th scope="col">Segmento</th><th scope="col">Ruta</th><th scope="col">Total</th><th scope="col">En uso</th><th scope="col">Reservada</th><th scope="col">Disponible</th><th scope="col">Estado</th><th scope="col">Utilización</th></tr></thead>
                        <tbody>
                        <% for (LinkedHashMap<String, String> s : filasSegmentos) { %>
                        <tr>
                            <th scope="row" class="fw-normal"><%=esc(s.get("ID"))%></th>
                            <td><%=esc(s.get("Ruta"))%></td>
                            <td><%=esc(s.get("Total"))%></td>
                            <td><%=esc(s.get("En uso"))%></td>
                            <td><%=esc(s.get("Reservada"))%></td>
                            <td><%=esc(s.get("Disponible"))%></td>
                            <td><%=esc(s.get("Estado"))%></td>
                            <td>
                                <span class="small text-nowrap"><%=esc(s.get("Utilización"))%></span>
                                <div class="progress" role="progressbar" aria-label="Utilización de <%=esc(s.get("ID"))%>" aria-valuenow="<%=s.get("UtilizacionValor")%>" aria-valuemin="0" aria-valuemax="100">
                                    <div class="progress-bar <%=colorBarra(s.get("UtilizacionValor"))%>" style="width: <%=s.get("UtilizacionValor")%>%"></div>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer"><a class="btn btn-primary" href="<%=request.getContextPath()%>/SupervisorServlet?action=reportes"><i class="bi bi-file-earmark-text me-1"></i>Reportar</a></div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalIncidencias" tabindex="-1" aria-labelledby="modalIncidenciasTitulo" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header"><h2 class="modal-title fs-5" id="modalIncidenciasTitulo">Incidencias activas</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div>
            <div class="modal-body">
                <div class="table-responsive" tabindex="0" role="region" aria-label="Listado de incidencias">
                    <table class="table table-hover align-middle mb-0">
                        <thead><tr><th scope="col">ID de incidencia</th><th scope="col">Landings afectadas</th><th scope="col">Observaciones</th><th scope="col">Segmentos afectados</th><th scope="col">Estado</th><th scope="col">Severidad</th><th scope="col">Servicios afectados</th><th scope="col">Clientes afectados</th><th scope="col">Detectado</th></tr></thead>
                        <tbody>
                        <% for (LinkedHashMap<String, String> inc : filasIncidencias) { %>
                        <tr>
                            <th scope="row" class="fw-normal"><%=esc(inc.get("Incidencia"))%></th>
                            <td><%=esc(inc.get("Landings afectadas"))%></td>
                            <td><details><summary class="text-decoration-underline">Descripción</summary><div class="bg-light border rounded p-2 mt-2"><%=esc(inc.get("Observaciones"))%></div></details></td>
                            <td><%=esc(inc.get("Segmentos afectados"))%></td>
                            <td><span class="<%=Grafico.claseEstado(inc.get("Estado"))%>"><%=esc(inc.get("Estado"))%></span></td>
                            <td><span class="<%=Grafico.claseSeveridad(inc.get("Severidad"))%>"><%=esc(inc.get("Severidad"))%></span></td>
                            <td><%=esc(inc.get("Servicios afectados"))%></td>
                            <td><details><summary class="text-decoration-underline">Clientes</summary><div class="bg-light border rounded p-2 mt-2"><%=esc(inc.get("Clientes afectados"))%></div></details></td>
                            <td><%=esc(inc.get("Detectado"))%></td>
                        </tr>
                        <% } %>
                        <% if (filasIncidencias.isEmpty()) { %>
                        <tr><td colspan="9" class="text-center text-body-secondary py-4">No hay incidencias activas.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer"><a class="btn btn-primary" href="<%=request.getContextPath()%>/SupervisorServlet?action=reportes"><i class="bi bi-file-earmark-text me-1"></i>Reportar</a></div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalMantenimientos" tabindex="-1" aria-labelledby="modalMantenimientosTitulo" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header"><h2 class="modal-title fs-5" id="modalMantenimientosTitulo">Historial de mantenimiento</h2><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button></div>
            <div class="modal-body">
                <div class="table-responsive" tabindex="0" role="region" aria-label="Listado de mantenimientos">
                    <table class="table table-hover align-middle mb-0">
                        <thead><tr><th scope="col">ID de mantenimiento</th><th scope="col">Infraestructura</th><th scope="col">Servicios afectados</th><th scope="col">Tipo</th><th scope="col">Estado</th><th scope="col">Fecha</th><th scope="col">Ubicación</th><th scope="col">Información</th></tr></thead>
                        <tbody>
                        <% for (LinkedHashMap<String, String> m : filasMantenimientos) { %>
                        <tr>
                            <th scope="row" class="fw-normal"><%=esc(m.get("ID"))%></th>
                            <td><%=esc(m.get("Infraestructura"))%></td>
                            <td><%=esc(m.get("Servicios afectados"))%></td>
                            <td><%=esc(m.get("Tipo"))%></td>
                            <td><span class="<%=Grafico.claseEstado(m.get("Estado"))%>"><%=esc(m.get("Estado"))%></span></td>
                            <td><%=esc(m.get("Fecha"))%></td>
                            <td><%=esc(m.get("Ubicación"))%></td>
                            <td>
                                <button type="button" class="btn btn-link btn-sm text-nowrap"
                                        data-id="<%=esc(m.get("ID"))%>"
                                        data-descripcion="<%=esc(m.get("Descripción"))%>"
                                        data-duracion="<%=esc(m.get("Duración (horas)"))%>"
                                        data-actividades="<%=esc(m.get("Actividades realizadas"))%>"
                                        onclick="verDetalle(this)">Ver detalle</button>
                            </td>
                        </tr>
                        <% } %>
                        <% if (filasMantenimientos.isEmpty()) { %>
                        <tr><td colspan="8" class="text-center text-body-secondary py-4">No hay mantenimientos registrados.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer"><a class="btn btn-primary" href="<%=request.getContextPath()%>/SupervisorServlet?action=reportes"><i class="bi bi-file-earmark-text me-1"></i>Reportar</a></div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalDetalleMantenimiento" tabindex="-1" aria-labelledby="modalDetalleTitulo" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable modal-fullscreen-sm-down">
        <div class="modal-content">
            <div class="modal-header">
                <h2 class="modal-title fs-5" id="modalDetalleTitulo">Detalle de mantenimiento</h2>
                <button type="button" class="btn-close" data-bs-toggle="modal" data-bs-target="#modalMantenimientos" aria-label="Cerrar detalle y volver al listado"></button>
            </div>
            <div class="modal-body">
                <dl class="mb-0">
                    <dt>ID</dt><dd id="detalleId"></dd>
                    <dt>Descripción</dt><dd id="detalleDescripcion"></dd>
                    <dt>Duración estimada</dt><dd id="detalleDuracion"></dd>
                    <dt>Actividades realizadas</dt><dd class="mb-0" id="detalleActividades"></dd>
                </dl>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-light border" data-bs-toggle="modal" data-bs-target="#modalMantenimientos">Cerrar</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
function verDetalle(boton) {
  document.getElementById('modalDetalleTitulo').textContent = 'Detalle de mantenimiento ' + boton.dataset.id;
  document.getElementById('detalleId').textContent = boton.dataset.id;
  document.getElementById('detalleDescripcion').textContent = boton.dataset.descripcion;
  document.getElementById('detalleDuracion').textContent = boton.dataset.duracion + ' horas';
  document.getElementById('detalleActividades').textContent = boton.dataset.actividades;

  bootstrap.Modal.getOrCreateInstance(document.getElementById('modalMantenimientos')).hide();
  bootstrap.Modal.getOrCreateInstance(document.getElementById('modalDetalleMantenimiento')).show();
}
</script>
</body>
</html>
