<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="segmento" type="com.oceanlink.beans.Segmento" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.OPERADOR);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
  boolean segmentoEnMantenimiento = segmento.getEstado().equals("En mantenimiento");

  // Contador
  int caidos = 0;
  for (Servicio sv : listaServicios) {
      if (sv.getEstado().equals("Caído")) {
          caidos++;
      }
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Servicios del segmento</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/NetworkOperator/sidebar.jsp">
    <jsp:param name="menu" value="Estado de la red"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <div class="d-flex align-items-center gap-3">
        <a href="<%=ctx%>/IncidenciaServlet?action=estadoRed" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0">Servicios de <span class="font-monospace">SEG-<%=String.format("%03d", segmento.getIdSegmento())%></span></h1>
        <span class="<%=Grafico.claseEstado(segmento.getEstado())%>"><%=segmento.getEstado()%></span>
      </div>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <div class="row g-4">
        <div class="col-md-6">
          <div class="small text-body-secondary">Ruta</div>
          <div class="fs-5 fw-semibold"><%=Html.esc(segmento.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(segmento.getNombreDestino())%></div>
        </div>
        <div class="col-6 col-md-3">
          <div class="small text-body-secondary">Servicios vigentes</div>
          <div class="fs-4 fw-semibold"><%=listaServicios.size()%></div>
        </div>
        <div class="col-6 col-md-3">
          <div class="small text-body-secondary">Servicios caídos</div>
          <div class="fs-4 fw-semibold <%=caidos > 0 ? "text-danger" : ""%>"><%=caidos%><span class="fs-6 fw-normal text-body-secondary">/<%=listaServicios.size()%></span></div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Servicios</div>
        <div class="d-flex gap-2">
          <a href="<%=ctx%>/IncidenciaServlet?action=serviciosSegmento&id=<%=segmento.getIdSegmento()%>" class="btn btn-light border btn-sm"><i class="bi bi-arrow-clockwise me-1"></i>Actualizar</a>
          <% if (gestiona) { %>
          <a href="<%=ctx%>/IncidenciaServlet?action=formCrear&idSegmento=<%=segmento.getIdSegmento()%>" class="btn btn-primary btn-sm">
            <i class="bi bi-plus-lg me-1"></i>Registrar incidencia
          </a>
          <% } %>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Servicio</th>
              <th>Cliente</th>
              <th class="text-end">Capacidad</th>
              <th>Caduca</th>
              <th>Estado</th>
            </tr>
          </thead>
          <tbody>
          <% if (listaServicios.isEmpty()) { %>
            <tr><td colspan="5" class="text-center text-body-secondary py-4">Ningún servicio vigente usa este segmento.</td></tr>
          <% } %>
          <% for (Servicio sv : listaServicios) {
               String estado = segmentoEnMantenimiento ? "En mantenimiento" : sv.getEstado();
          %>
            <tr>
              <td class="font-monospace"><%=Html.esc(sv.getIdentificador())%></td>
              <td><%=Html.esc(sv.getRazonSocial())%></td>
              <td class="text-end"><%=sv.getCapacidad().stripTrailingZeros().toPlainString()%> <small class="text-body-secondary">Gbps</small></td>
              <td class="text-body-secondary"><%=sv.getFechaCaducidad() != null ? sdf.format(sv.getFechaCaducidad()) : "—"%></td>
              <td><span class="<%=Grafico.claseEstado(estado)%>"><%=estado%></span></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>