<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Mantenimiento" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="listaPendientes" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<jsp:useBean id="lista" type="java.util.ArrayList<com.oceanlink.beans.Mantenimiento>" scope="request" />
<jsp:useBean id="listaLandings" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaIncidencias" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.MANTENIMIENTO);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  // Contador
  int pendientes = 0, activos = 0, finalizados = 0;
  for (Mantenimiento m : lista) {
      if (m.getEstado().equals("Pendiente")) {
          pendientes++;
      } else if (m.getEstado().equals("Activo")) {
          activos++;
      } else {
          finalizados++;
      }
  }
  int total = lista.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Mantenimiento</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebarMantenimiento.jsp">
    <jsp:param name="menu" value="Mantenimiento"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Mantenimiento</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if ("noBorrable".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>Solo se puede eliminar un mantenimiento en estado Pendiente.</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Mantenimientos por estado</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{pendientes, activos, finalizados}, new String[]{"warning", "primary", "success"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">mantenimientos</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-warning me-1 small"></i>Pendientes</div>
              <div class="fs-4 fw-semibold"><%=pendientes%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-primary me-1 small"></i>Activos</div>
              <div class="fs-4 fw-semibold"><%=activos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-success me-1 small"></i>Finalizados</div>
              <div class="fs-4 fw-semibold"><%=finalizados%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto border-start ps-md-4">
              <div class="small text-body-secondary"><i class="bi bi-exclamation-triangle text-warning me-1"></i>Incidencias por programar</div>
              <div class="fs-4 fw-semibold"><%=listaPendientes.size()%></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <%-- Incidencias por programar --%>
    <div class="card mb-3"><div class="card-body">
      <div class="fw-semibold mb-3">Incidencias por programar</div>
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Incidencia</th>
              <th>Severidad</th>
              <th>Estado</th>
              <th>Segmentos</th>
              <th>Detectada</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (listaPendientes.isEmpty()) { %>
            <tr><td colspan="6" class="text-center text-body-secondary py-4">No hay incidencias esperando un correctivo.</td></tr>
          <% } %>
          <% for (Incidencia inc : listaPendientes) {
               int primerSegmento = inc.getIdsSegmentos().isEmpty() ? 0 : inc.getIdsSegmentos().get(0);
          %>
            <tr>
              <td>
                <a class="font-monospace fw-semibold text-decoration-none text-nowrap"
                   href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=inc.getIdIncidencia()%>"><%=inc.getIdentificador()%></a>
              </td>
              <td><span class="<%=Grafico.claseSeveridad(inc.getSeveridad())%>"><%=inc.getSeveridad()%></span></td>
              <td><span class="<%=Grafico.claseEstado(inc.getEstado())%>"><%=inc.getEstado()%></span></td>
              <td class="font-monospace">
                <% for (Integer idSeg : inc.getIdsSegmentos()) { %>
                  <span class="text-nowrap me-2">SEG-<%=String.format("%03d", idSeg)%></span>
                <% } %>
              </td>
              <td class="text-body-secondary"><%=inc.getFechaRegistro() != null ? sdf.format(inc.getFechaRegistro()) : "—"%></td>
              <% if (gestiona) { %>
              <td class="text-end">
                <a class="btn btn-sm btn-primary text-nowrap"
                   href="<%=ctx%>/MantenimientoServlet?action=formCrear&tipoMantenimiento=Correctivo&idIncidencia=<%=inc.getIdIncidencia()%>&idSegmento=<%=primerSegmento%>">
                  Programar correctivo
                </a>
              </td>
              <% } %>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>

    <%-- Mantenimientos --%>
    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Mantenimientos</div>
        <% if (gestiona) { %>
        <a class="btn btn-primary btn-sm" href="<%=ctx%>/MantenimientoServlet?action=formCrear">
          <i class="bi bi-plus-lg me-1"></i>Nuevo mantenimiento
        </a>
        <% } %>
      </div>
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Mantenimiento</th>
              <th>Estado</th>
              <th>Fecha</th>
              <th>Infraestructura</th>
              <th>Incidencia</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (lista.isEmpty()) { %>
            <tr><td colspan="6" class="text-center text-body-secondary py-4">No hay mantenimientos registrados.</td></tr>
          <% } %>
          <% for (Mantenimiento m : lista) {
               String codigoInfra = "";
               String detalleInfra = "";
               if (m.getIdSegmento() > 0) {
                   for (Segmento s : listaSegmentos) {
                       if (s.getIdSegmento() == m.getIdSegmento()) {
                           codigoInfra = "SEG-" + String.format("%03d", s.getIdSegmento());
                           detalleInfra = s.getNombreOrigen() + " ⇄ " + s.getNombreDestino();
                       }
                   }
               } else {
                   for (LandingStation ls : listaLandings) {
                       if (ls.getIdLandingStation() == m.getIdLandingStation()) {
                           codigoInfra = ls.getNombre();
                           detalleInfra = ls.getCiudad() + ", " + ls.getPais();
                       }
                   }
               }

               String codigoIncidencia = "";
               for (Incidencia inc : listaIncidencias) {
                   if (inc.getIdIncidencia() == m.getIdIncidencia()) {
                       codigoIncidencia = inc.getIdentificador();
                   }
               }
          %>
            <tr>
              <td>
                <a class="fw-medium text-decoration-none" href="<%=ctx%>/MantenimientoServlet?action=ver&id=<%=m.getIdMantenimiento()%>"><%=Html.esc(m.getNombre())%></a>
                <div class="small text-body-secondary"><%=m.getTipo()%></div>
              </td>
              <td><span class="<%=Grafico.claseEstado(m.getEstado())%>"><%=m.getEstado()%></span></td>
              <td class="text-body-secondary"><%=m.getFechaRegistrada() != null ? sdf.format(m.getFechaRegistrada()) : "—"%></td>
              <td>
                <div class="<%=m.getIdSegmento() > 0 ? "font-monospace" : ""%>"><%=Html.esc(codigoInfra)%></div>
                <div class="small text-body-secondary"><%=Html.esc(detalleInfra)%></div>
              </td>
              <td>
                <% if (m.getIdIncidencia() > 0) { %>
                  <a class="font-monospace text-decoration-none text-nowrap" href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=m.getIdIncidencia()%>"><%=codigoIncidencia%></a>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <% if (gestiona) { %>
              <td class="text-end text-nowrap">
                <% if (m.getEstado().equals("Finalizado")) { %>
                  <button type="button" class="btn btn-sm btn-light border me-1" title="Editar" disabled><i class="bi bi-pencil"></i></button>
                <% } else { %>
                  <a href="<%=ctx%>/MantenimientoServlet?action=editar&id=<%=m.getIdMantenimiento()%>" class="btn btn-sm btn-light border me-1" title="Editar"><i class="bi bi-pencil"></i></a>
                <% } %>
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar" <%=m.getEstado().equals("Pendiente") ? "" : "disabled"%>
                        data-bs-toggle="modal" data-bs-target="#borrar<%=m.getIdMantenimiento()%>"><i class="bi bi-trash3"></i></button>
              </td>
              <% } %>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<% for (Mantenimiento m : lista) {
     if (gestiona && m.getEstado().equals("Pendiente")) {
%>
<%-- Eliminar --%>
<div class="modal fade" id="borrar<%=m.getIdMantenimiento()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar mantenimiento</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar <b><%=Html.esc(m.getNombre())%></b>?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/MantenimientoServlet?action=borrar&id=<%=m.getIdMantenimiento()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<%   }
   } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
