<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.oceanlink.beans.Cliente, com.oceanlink.beans.Segmento, com.oceanlink.util.Html, java.util.ArrayList, java.util.Collection" %>
<%
    // Se llenan en SupervisorServlet?action=reportes
    ArrayList<Segmento> segmentos = (ArrayList<Segmento>) request.getAttribute("segmentos");
    ArrayList<Cliente> clientes = (ArrayList<Cliente>) request.getAttribute("clientes");
    Collection<String> paises = (Collection<String>) request.getAttribute("paises");
    if (segmentos == null) {
        segmentos = new ArrayList<>();
        clientes = new ArrayList<>();
        paises = new ArrayList<>();
    }
    // Filtros de fecha: ambas empiezan en hoy y no se puede retroceder más de un semestre
    java.time.LocalDate hoy = java.time.LocalDate.now();
    java.time.LocalDate minimoFechas = hoy.minusMonths(6);

    String ctx = request.getContextPath();
    String error = request.getParameter("error");

    // Tipo de reporte elegido en la lista de la izquierda (?tipo=...)
    String[] tipos = {"mantenimientos", "incidencias", "segmentos", "landings", "servicios", "clientes"};
    String[] nombres = {"Mantenimientos", "Incidencias", "Segmentos", "Landing stations", "Servicios", "Clientes"};
    String[] iconos = {"bi-tools", "bi-exclamation-triangle", "bi-bezier2", "bi-geo-alt", "bi-hdd-rack", "bi-briefcase"};
    int elegido = 0;
    for (int i = 0; i < tipos.length; i++) {
        if (tipos[i].equals(request.getParameter("tipo"))) {
            elegido = i;
        }
    }
    String tipo = tipos[elegido];

    // Columnas del reporte elegido: {valor que llega al servlet, texto del boton}
    String[][] columnas;
    switch (tipo) {
        case "incidencias":
            columnas = new String[][]{{"Incidencia", "Incidencia"}, {"Landings afectadas", "Landings afectadas"}, {"Observaciones", "Observaciones"},
                    {"Segmentos afectados", "Segmentos afectados"}, {"Estado", "Estado"}, {"Severidad", "Severidad"},
                    {"Servicios afectados", "Servicios afectados"}, {"Clientes afectados", "Clientes afectados"}, {"Detectado", "Detectado"}};
            break;
        case "segmentos":
            columnas = new String[][]{{"ID", "ID"}, {"Origen", "Origen"}, {"Destino", "Destino"}, {"Ruta", "Ruta"}, {"Total", "Total"},
                    {"En uso", "En uso"}, {"Reservada", "Reservada"}, {"Disponible", "Disponible"}, {"Utilización", "Utilización (%)"},
                    {"Nivel", "Nivel de utilización"}, {"Estado", "Estado"}};
            break;
        case "landings":
            columnas = new String[][]{{"ID", "ID"}, {"Nombre", "Nombre"}, {"Ubicación", "Ubicación"}, {"Segmentos", "Segmentos"},
                    {"Segmentos no operativos", "Segmentos no operativos"}, {"Servicios", "Servicios"}, {"Clientes", "Clientes"},
                    {"Incidencias activas", "Incidencias activas"}, {"Mantenimientos programados", "Mantenimientos programados"}};
            break;
        case "servicios":
            columnas = new String[][]{{"Servicio", "Servicio"}, {"Cliente", "Cliente"}, {"Segmento", "Segmento"}, {"Capacidad", "Capacidad"},
                    {"Activación", "Activación"}, {"Caducidad del Servicio", "Caducidad del Servicio"}, {"Estado", "Estado"}};
            break;
        case "clientes":
            columnas = new String[][]{{"Identificador", "Identificador"}, {"Razón Social", "Razón Social"}, {"Servicios Contratados", "Servicios Contratados"},
                    {"Capacidad contratada", "Capacidad contratada"}, {"Fecha de cliente registrado", "Fecha de registro"}, {"Estado", "Estado"}};
            break;
        default:
            columnas = new String[][]{{"ID", "ID"}, {"Nombre", "Nombre"}, {"Estado", "Estado"}, {"Fecha", "Fecha"}, {"Infraestructura", "Infraestructura"},
                    {"Ubicación", "Ubicación"}, {"Tipo", "Tipo"}, {"Descripción", "Descripción"}, {"Duración (horas)", "Duración (horas)"},
                    {"Actividades realizadas", "Actividades realizadas"}, {"Servicios afectados", "Servicios afectados"}};
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>OceanLink - Reportes</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
    <jsp:include page="sidebarSupervisor.jsp">
        <jsp:param name="menu" value="Reportes"/>
    </jsp:include>
    <main class="col p-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h1 class="h3 fw-bold mb-0">Reportes</h1>
            <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
        </div>

        <%-- Errores --%>
        <% if (error != null) { %>
        <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
            <i class="bi bi-exclamation-circle"></i>
            <div>
                <% if ("columnas".equals(error)) { %>Marca al menos una columna para generar el reporte.
                <% } else if ("fechas".equals(error)) { %>Revisa las fechas: la fecha inicial no puede ser posterior a la final.
                <% } else if ("semestre".equals(error)) { %>Solo puedes retroceder hasta un semestre (desde el <%=minimoFechas.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy"))%>).
                <% } else { %>No se pudo generar el reporte.
                <% } %>
            </div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
        </div>
        <% } %>

        <div class="row g-3 align-items-start">
            <%-- Tipos de reporte --%>
            <div class="col-xl-3">
                <div class="list-group">
                    <% for (int i = 0; i < tipos.length; i++) { %>
                    <a href="<%=ctx%>/SupervisorServlet?action=reportes&tipo=<%=tipos[i]%>"
                       class="list-group-item list-group-item-action d-flex align-items-center gap-3 py-3 <%=i == elegido ? "active" : ""%>">
                        <i class="bi <%=iconos[i]%> fs-5"></i><span class="fw-medium"><%=nombres[i]%></span>
                    </a>
                    <% } %>
                </div>
            </div>

            <%-- Reporte elegido --%>
            <div class="col-xl-9">
                <div class="card"><div class="card-body p-4">
                    <form method="post" action="<%=ctx%>/SupervisorServlet?action=pdf">
                        <input type="hidden" name="tipo" value="<%=tipo%>">
                        <h2 class="h5 fw-semibold mb-4"><i class="bi <%=iconos[elegido]%> text-primary me-2"></i>Reporte de <%=nombres[elegido].toLowerCase()%></h2>

                        <div class="small text-body-secondary mb-2">Columnas</div>
                        <div class="d-flex flex-wrap gap-2 mb-4">
                            <% for (int i = 0; i < columnas.length; i++) { %>
                            <input type="checkbox" class="btn-check" name="columnas" value="<%=columnas[i][0]%>" id="col<%=i%>" checked>
                            <label class="btn btn-outline-primary btn-sm" for="col<%=i%>"><%=columnas[i][1]%></label>
                            <% } %>
                        </div>

                        <div class="small text-body-secondary mb-2">Filtros</div>
                        <div class="row g-3 mb-4">
                            <% if (tipo.equals("mantenimientos")) { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="estado">Estado</label>
                                <select class="form-select" id="estado" name="estado">
                                    <option value="" selected>Todos</option>
                                    <option>Pendiente</option>
                                    <option>Activo</option>
                                    <option>Finalizado</option>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="tipoMant">Tipo</label>
                                <select class="form-select" id="tipoMant" name="tipoMantenimiento">
                                    <option value="" selected>Todos</option>
                                    <option>Preventivo</option>
                                    <option>Correctivo</option>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="desde">Programado desde</label>
                                <input class="form-control" type="date" id="desde" name="desde" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="hasta">Programado hasta</label>
                                <input class="form-control" type="date" id="hasta" name="hasta" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>

                            <% } else if (tipo.equals("incidencias")) { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="estado">Estado</label>
                                <select class="form-select" id="estado" name="estado">
                                    <option value="" selected>Todos</option>
                                    <option>Detectada</option>
                                    <option>En análisis</option>
                                    <option>Reparación programada</option>
                                    <option>En reparación</option>
                                    <option>Servicio restaurado</option>
                                    <option>Cerrada</option>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="severidad">Severidad</label>
                                <select class="form-select" id="severidad" name="severidad">
                                    <option value="" selected>Todas</option>
                                    <option>Crítica</option>
                                    <option>Alta</option>
                                    <option>Media</option>
                                    <option>Baja</option>
                                </select>
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label" for="idSegmento">Segmento afectado</label>
                                <select class="form-select" id="idSegmento" name="idSegmento">
                                    <option value="" selected>Todos</option>
                                    <% for (Segmento s : segmentos) { %>
                                    <option value="<%=s.getIdSegmento()%>"><%=String.format("SEG-%03d", s.getIdSegmento())%> · <%=Html.esc(s.getNombreOrigen())%> ⇄ <%=Html.esc(s.getNombreDestino())%></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="desde">Detectada desde</label>
                                <input class="form-control" type="date" id="desde" name="desde" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="hasta">Detectada hasta</label>
                                <input class="form-control" type="date" id="hasta" name="hasta" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>

                            <% } else if (tipo.equals("segmentos")) { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="estado">Estado</label>
                                <select class="form-select" id="estado" name="estado">
                                    <option value="" selected>Todos</option>
                                    <option>Operativo</option>
                                    <option>Degradado</option>
                                    <option>En mantenimiento</option>
                                    <option>Fuera de servicio</option>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="nivel">Nivel de utilización</label>
                                <select class="form-select" id="nivel" name="nivel">
                                    <option value="" selected>Todos</option>
                                    <option>Normal</option>
                                    <option>Alta utilización</option>
                                    <option>Utilización crítica</option>
                                </select>
                            </div>

                            <% } else if (tipo.equals("landings")) { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="pais">País</label>
                                <select class="form-select" id="pais" name="pais">
                                    <option value="" selected>Todos</option>
                                    <% for (String p : paises) { %>
                                    <option value="<%=Html.esc(p)%>"><%=Html.esc(p)%></option>
                                    <% } %>
                                </select>
                            </div>

                            <% } else if (tipo.equals("servicios")) { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="estado">Estado</label>
                                <select class="form-select" id="estado" name="estado">
                                    <option value="" selected>Todos</option>
                                    <option>Funcionando</option>
                                    <option>Caído</option>
                                    <option>En mantenimiento</option>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="idCliente">Cliente</label>
                                <select class="form-select" id="idCliente" name="idCliente">
                                    <option value="" selected>Todos</option>
                                    <% for (Cliente c : clientes) { %>
                                    <option value="<%=c.getIdCliente()%>"><%=Html.esc(c.getRazonSocial())%></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-12 col-md-6">
                                <label class="form-label" for="idSegmento">Segmento</label>
                                <select class="form-select" id="idSegmento" name="idSegmento">
                                    <option value="" selected>Todos</option>
                                    <% for (Segmento s : segmentos) { %>
                                    <option value="<%=s.getIdSegmento()%>"><%=String.format("SEG-%03d", s.getIdSegmento())%> · <%=Html.esc(s.getNombreOrigen())%> ⇄ <%=Html.esc(s.getNombreDestino())%></option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="desde">Activado desde</label>
                                <input class="form-control" type="date" id="desde" name="desde" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="hasta">Activado hasta</label>
                                <input class="form-control" type="date" id="hasta" name="hasta" value="<%=hoy%>" min="<%=minimoFechas%>">
                            </div>

                            <% } else { %>
                            <div class="col-6 col-md-3">
                                <label class="form-label" for="estado">Estado</label>
                                <select class="form-select" id="estado" name="estado">
                                    <option value="" selected>Todos</option>
                                    <option>Activo</option>
                                    <option>Inactivo</option>
                                </select>
                            </div>
                            <% } %>
                        </div>

                        <div class="d-flex justify-content-end border-top pt-3">
                            <button type="submit" class="btn btn-primary"><i class="bi bi-file-earmark-arrow-down me-1"></i>Generar PDF</button>
                        </div>
                    </form>
                </div></div>
            </div>
        </div>
    </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
