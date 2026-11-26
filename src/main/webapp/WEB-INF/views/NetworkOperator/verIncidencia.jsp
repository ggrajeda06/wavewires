<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.ServicioAfectado" %>
<%@ page import="com.oceanlink.beans.Mantenimiento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<jsp:useBean id="incidencia" type="com.oceanlink.beans.Incidencia" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaAfectados" type="java.util.ArrayList<com.oceanlink.beans.ServicioAfectado>" scope="request" />
<jsp:useBean id="listaCorrectivos" type="java.util.ArrayList<com.oceanlink.beans.Mantenimiento>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.OPERADOR);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  ArrayList<String> clientesAfectados = new ArrayList<>();
  for (ServicioAfectado sa : listaAfectados) {
      if (!clientesAfectados.contains(sa.getRazonSocial())) {
          clientesAfectados.add(sa.getRazonSocial());
      }
  }

  ArrayList<Integer> segmentosEnMantenimiento = new ArrayList<>();
  for (Segmento s : listaSegmentos) {
      if (s.getEstado().equals("En mantenimiento")) {
          segmentosEnMantenimiento.add(s.getIdSegmento());
      }
  }

  String avisoOperacion = (String) session.getAttribute("avisoOperacion");
  if (avisoOperacion != null) {
      session.removeAttribute("avisoOperacion");
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - <%=incidencia.getIdentificador()%></title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/NetworkOperator/sidebar.jsp">
    <jsp:param name="menu" value="Incidencias activas"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <div class="d-flex align-items-center gap-3">
        <a href="<%=ctx%>/IncidenciaServlet" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0 font-monospace"><%=incidencia.getIdentificador()%></h1>
      </div>
      <div class="d-flex align-items-center gap-2">
        <% if (gestiona && !incidencia.getEstado().equals("Cerrada")) { %>
        <a href="<%=ctx%>/IncidenciaServlet?action=editar&id=<%=incidencia.getIdIncidencia()%>" class="btn btn-primary btn-sm">
          <i class="bi bi-pencil me-1"></i>Editar
        </a>
        <% } %>
        <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
      </div>
    </div>

    <%-- Aviso del correo --%>
    <% if (avisoOperacion != null) { %>
    <div class="alert alert-info alert-dismissible d-flex align-items-center gap-2" role="status">
      <i class="bi bi-envelope"></i>
      <div><%=Html.esc(avisoOperacion)%></div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <div class="row g-3 align-items-start">
      <div class="col-lg-4">
        <%-- Datos --%>
        <div class="card mb-3"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Datos</h2>
          <div class="row">
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Estado</div>
              <span class="<%=Grafico.claseEstado(incidencia.getEstado())%>"><%=incidencia.getEstado()%></span>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Severidad</div>
              <span class="<%=Grafico.claseSeveridad(incidencia.getSeveridad())%>"><%=incidencia.getSeveridad()%></span>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Detectada</div>
              <div><%=incidencia.getFechaRegistro() != null ? sdf.format(incidencia.getFechaRegistro()) : "—"%></div>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Cerrada</div>
              <div><%=incidencia.getFechaCierre() != null ? sdf.format(incidencia.getFechaCierre()) : "—"%></div>
            </div>
          </div>
          <div class="small text-body-secondary">Observaciones</div>
          <div style="white-space: pre-line;"><%=incidencia.getObservaciones() == null ? "—" : Html.esc(incidencia.getObservaciones())%></div>
        </div></div>

        <%-- Clientes --%>
        <div class="card"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Clientes afectados</h2>
          <% if (clientesAfectados.isEmpty()) { %>
            <span class="text-body-tertiary">—</span>
          <% } else { %>
            <ul class="list-unstyled mb-0">
              <% for (String cliente : clientesAfectados) { %>
                <li class="py-1"><i class="bi bi-building text-body-secondary me-2"></i><%=Html.esc(cliente)%></li>
              <% } %>
            </ul>
          <% } %>
        </div></div>
      </div>

      <div class="col-lg-8">
        <%-- Segmentos --%>
        <div class="card mb-3"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Segmentos afectados</h2>
          <table class="table align-middle mb-0">
            <thead>
              <tr>
                <th>Segmento</th>
                <th>Ruta</th>
                <th>Estado actual</th>
              </tr>
            </thead>
            <tbody>
            <% for (Segmento s : listaSegmentos) { %>
              <tr>
                <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
                <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
                <td><span class="<%=Grafico.claseEstado(s.getEstado())%>"><%=s.getEstado()%></span></td>
              </tr>
            <% } %>
            </tbody>
          </table>
        </div></div>

        <%-- Servicios --%>
        <div class="card mb-3"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Servicios afectados</h2>
          <% if (listaAfectados.isEmpty()) { %>
            <span class="text-body-tertiary">—</span>
          <% } else { %>
          <div class="table-responsive">
            <table class="table align-middle mb-0">
              <thead>
                <tr>
                  <th>Servicio</th>
                  <th>Segmento</th>
                  <th>Cliente</th>
                  <th class="text-end">Capacidad</th>
                  <th>Estado</th>
                  <th>Restaurado</th>
                </tr>
              </thead>
              <tbody>
              <% for (ServicioAfectado sa : listaAfectados) {
                   String estado = sa.getEstadoServicio();
                   if (segmentosEnMantenimiento.contains(sa.getIdSegmento())) {
                       estado = "En mantenimiento";
                   }
              %>
                <tr>
                  <td class="font-monospace"><%=Html.esc(sa.getIdentificadorServicio())%></td>
                  <td class="font-monospace">SEG-<%=String.format("%03d", sa.getIdSegmento())%></td>
                  <td><%=Html.esc(sa.getRazonSocial())%></td>
                  <td class="text-end"><%=sa.getCapacidad().stripTrailingZeros().toPlainString()%> <small class="text-body-secondary">Gbps</small></td>
                  <td><span class="<%=Grafico.claseEstado(estado)%>"><%=estado%></span></td>
                  <td class="text-body-secondary"><%=sa.getFechaRestauracion() != null ? sdf.format(sa.getFechaRestauracion()) : "—"%></td>
                </tr>
              <% } %>
              </tbody>
            </table>
          </div>
          <% } %>
        </div></div>

        <%-- Correctivos --%>
        <div class="card"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Mantenimientos correctivos</h2>
          <% if (listaCorrectivos.isEmpty()) { %>
            <span class="text-body-tertiary">—</span>
          <% } else { %>
          <table class="table align-middle mb-0">
            <thead>
              <tr>
                <th>Mantenimiento</th>
                <th>Estado</th>
                <th>Fecha</th>
              </tr>
            </thead>
            <tbody>
            <% for (Mantenimiento m : listaCorrectivos) { %>
              <tr>
                <td>
                  <a class="fw-medium text-decoration-none" href="<%=ctx%>/MantenimientoServlet?action=ver&id=<%=m.getIdMantenimiento()%>"><%=Html.esc(m.getNombre())%></a>
                </td>
                <td><span class="<%=Grafico.claseEstado(m.getEstado())%>"><%=m.getEstado()%></span></td>
                <td class="text-body-secondary"><%=m.getFechaRegistrada() != null ? sdf.format(m.getFechaRegistrada()) : "—"%></td>
              </tr>
            <% } %>
            </tbody>
          </table>
          <% } %>
        </div></div>
      </div>
    </div>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>