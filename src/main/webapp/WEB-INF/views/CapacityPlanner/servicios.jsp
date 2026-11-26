<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="todosServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.PLANIFICADOR);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  // Contador
  int funcionando = 0;
  int mantenimiento = 0;
  int caidos = 0;
  for (Servicio sv : todosServicios) {
      String estadoSv = sv.getEstado();
      for (Segmento s : listaSegmentos) {
          if (s.getIdSegmento() == sv.getIdSegmento() && "En mantenimiento".equals(s.getEstado())) {
              estadoSv = "En mantenimiento";
          }
      }
      if ("En mantenimiento".equals(estadoSv)) {
          mantenimiento++;
      } else if ("Caído".equals(estadoSv)) {
          caidos++;
      } else {
          funcionando++;
      }
  }
  int total = todosServicios.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Servicios</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Servicios"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Servicios activos</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if ("enUso".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>No se puede eliminar el servicio porque está registrado en una incidencia.</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Estado de los servicios</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{funcionando, mantenimiento, caidos}, new String[]{"success", "info", "danger"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">servicios</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-success me-1 small"></i>Funcionando</div>
              <div class="fs-4 fw-semibold"><%=funcionando%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-info me-1 small"></i>En mantenimiento</div>
              <div class="fs-4 fw-semibold"><%=mantenimiento%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-danger me-1 small"></i>Caídos</div>
              <div class="fs-4 fw-semibold"><%=caidos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Servicios</div>
        <form method="get" action="<%=ctx%>/ServicioServlet" class="input-group input-group-sm" style="width: 280px;">
          <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
          <input type="search" name="buscar" class="form-control" placeholder="Buscar servicio o cliente"
                 value="<%=Html.esc(request.getParameter("buscar"))%>">
        </form>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-3">
          <thead>
            <tr>
              <th>Servicio</th>
              <th>Cliente</th>
              <th>Segmento</th>
              <th class="text-end">Capacidad</th>
              <th>Caduca</th>
              <th>Estado</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (listaServicios.isEmpty()) { %>
            <tr><td colspan="7" class="text-center text-body-secondary py-4">No se encontraron servicios activos.</td></tr>
          <% } %>
          <% for (Servicio sv : listaServicios) {
               String nombreServicio = (sv.getIdentificador() != null && !sv.getIdentificador().trim().isEmpty())
                                       ? sv.getIdentificador() : "Servicio " + sv.getIdServicio();

               Segmento segmento = null;
               for (Segmento s : listaSegmentos) {
                   if (s.getIdSegmento() == sv.getIdSegmento()) {
                       segmento = s;
                   }
               }
               String estado = sv.getEstado();
               if (segmento != null && segmento.getEstado().equals("En mantenimiento")) {
                   estado = "En mantenimiento";
               }
          %>
            <tr>
              <td class="font-monospace text-nowrap"><%=Html.esc(nombreServicio)%></td>
              <td><%=sv.getRazonSocial() != null ? Html.esc(sv.getRazonSocial()) : "—"%></td>
              <td>
                <% if (segmento == null) { %>
                  <span class="text-body-tertiary">—</span>
                <% } else { %>
                  <span class="font-monospace">SEG-<%=String.format("%03d", segmento.getIdSegmento())%></span>
                  <div class="small text-body-secondary"><%=Html.esc(segmento.getNombreOrigen())%> ⇄ <%=Html.esc(segmento.getNombreDestino())%></div>
                <% } %>
              </td>
              <td class="text-end"><%=sv.getCapacidad() != null ? sv.getCapacidad().stripTrailingZeros().toPlainString() : "0"%> <small class="text-body-secondary">Gbps</small></td>
              <td class="text-body-secondary"><%=sv.getFechaCaducidad() != null ? sdf.format(sv.getFechaCaducidad()) : "—"%></td>
              <td><span class="<%=Grafico.claseEstado(estado)%>"><%=estado%></span></td>
              <% if (gestiona) { %>
              <td class="text-end">
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar"
                        data-bs-toggle="modal" data-bs-target="#borrarServicio<%=sv.getIdServicio()%>"><i class="bi bi-trash3"></i></button>
              </td>
              <% } %>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <jsp:include page="paginacion.jsp"><jsp:param name="servlet" value="ServicioServlet"/></jsp:include>
    </div></div>
  </main>
</div>

<% if (gestiona) {
     for (Servicio sv : listaServicios) {
       String nombreServicio = (sv.getIdentificador() != null && !sv.getIdentificador().trim().isEmpty())
                               ? sv.getIdentificador() : "Servicio " + sv.getIdServicio();
%>
<%-- Eliminar --%>
<div class="modal fade" id="borrarServicio<%=sv.getIdServicio()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar servicio</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar <b><%=Html.esc(nombreServicio)%></b>? Su capacidad se libera del segmento.
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/ServicioServlet?action=borrar&id=<%=sv.getIdServicio()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<%   }
   } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>