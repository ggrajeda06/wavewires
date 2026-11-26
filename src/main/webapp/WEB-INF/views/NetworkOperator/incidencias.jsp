<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="lista" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean esHistorial = "historial".equals(request.getAttribute("modo"));
  String titulo = esHistorial ? "Historial de incidencias" : "Incidencias activas";
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.OPERADOR);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  // Contador
  int critica = 0, alta = 0, media = 0, baja = 0;
  for (Incidencia inc : lista) {
      if (inc.getSeveridad().equals("Crítica")) {
          critica++;
      } else if (inc.getSeveridad().equals("Alta")) {
          alta++;
      } else if (inc.getSeveridad().equals("Media")) {
          media++;
      } else {
          baja++;
      }
  }
  int total = lista.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Incidencias</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/NetworkOperator/sidebar.jsp">
    <jsp:param name="menu" value="<%=titulo%>"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0"><%=titulo%></h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if ("noBorrable".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>Solo se puede borrar una incidencia Detectada y sin mantenimientos.</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <% if (!esHistorial) { %>
    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Incidencias activas por severidad</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{critica, alta, media, baja}, new String[]{"danger", "danger-border-subtle", "warning", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">activas</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-danger me-1 small"></i>Crítica</div>
              <div class="fs-4 fw-semibold"><%=critica%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-danger opacity-50 me-1 small"></i>Alta</div>
              <div class="fs-4 fw-semibold"><%=alta%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-warning me-1 small"></i>Media</div>
              <div class="fs-4 fw-semibold"><%=media%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-secondary me-1 small"></i>Baja</div>
              <div class="fs-4 fw-semibold"><%=baja%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>
    <% } %>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold"><%=esHistorial ? "Incidencias cerradas" : "Lista de incidencias activas"%></div>
        <% if (gestiona && !esHistorial) { %>
        <a class="btn btn-primary btn-sm" href="<%=ctx%>/IncidenciaServlet?action=formCrear">
          <i class="bi bi-plus-lg me-1"></i>Registrar incidencia
        </a>
        <% } %>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Incidencia</th>
              <th>Severidad</th>
              <% if (!esHistorial) { %><th>Estado</th><% } %>
              <th>Segmentos</th>
              <th class="text-end"><%=esHistorial ? "Afectó" : "Afecta"%></th>
              <th>Detectada</th>
              <% if (esHistorial) { %><th>Cerrada</th><% } %>
              <% if (gestiona && !esHistorial) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <%
            int mostradas = 0;
            for (Incidencia inc : lista) {
                if (esHistorial && !inc.getEstado().equals("Cerrada")) {
                    continue;
                }
                mostradas++;
                int servicios = inc.getIdsServicios().size();
          %>
            <tr>
              <td>
                <a class="font-monospace fw-semibold text-decoration-none text-nowrap"
                   href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=inc.getIdIncidencia()%>"><%=inc.getIdentificador()%></a>
              </td>
              <td><span class="<%=Grafico.claseSeveridad(inc.getSeveridad())%>"><%=inc.getSeveridad()%></span></td>
              <% if (!esHistorial) { %>
              <td><span class="<%=Grafico.claseEstado(inc.getEstado())%>"><%=inc.getEstado()%></span></td>
              <% } %>
              <td class="font-monospace">
                <% for (Integer idSeg : inc.getIdsSegmentos()) { %>
                  <span class="text-nowrap me-2">SEG-<%=String.format("%03d", idSeg)%></span>
                <% } %>
              </td>
              <td class="text-end">
                <% if (servicios > 0) { %>
                  <%=servicios%> <small class="text-body-secondary">servicio<%=servicios != 1 ? "s" : ""%></small>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <td class="text-body-secondary"><%=inc.getFechaRegistro() != null ? sdf.format(inc.getFechaRegistro()) : "—"%></td>
              <% if (esHistorial) { %>
              <td class="text-body-secondary"><%=inc.getFechaCierre() != null ? sdf.format(inc.getFechaCierre()) : "—"%></td>
              <% } %>
              <% if (gestiona && !esHistorial) { %>
              <td class="text-end text-nowrap">
                <a href="<%=ctx%>/IncidenciaServlet?action=editar&id=<%=inc.getIdIncidencia()%>" class="btn btn-sm btn-light border me-1" title="Editar"><i class="bi bi-pencil"></i></a>
                <button type="button" class="btn btn-sm btn-light border" title="Borrar" <%=inc.getEstado().equals("Detectada") ? "" : "disabled"%>
                        data-bs-toggle="modal" data-bs-target="#borrar<%=inc.getIdIncidencia()%>"><i class="bi bi-trash3"></i></button>
              </td>
              <% } %>
            </tr>
          <% } %>
          <% if (mostradas == 0) { %>
            <tr><td colspan="7" class="text-center text-body-secondary py-4">No hay incidencias.</td></tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<% for (Incidencia inc : lista) {
     if (gestiona && inc.getEstado().equals("Detectada")) {
%>
<%-- Eliminar --%>
<div class="modal fade" id="borrar<%=inc.getIdIncidencia()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Borrar incidencia</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas borrar la incidencia <b><%=inc.getIdentificador()%></b>? También se borran sus segmentos y servicios afectados.
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/IncidenciaServlet?action=borrar&id=<%=inc.getIdIncidencia()%>" class="btn btn-danger">Sí, borrar</a>
      </div>
    </div>
  </div>
</div>
<%   }
   } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>