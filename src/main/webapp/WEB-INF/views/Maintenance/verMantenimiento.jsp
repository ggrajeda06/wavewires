<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.util.ArrayList" %>
<jsp:useBean id="mantenimiento" type="com.oceanlink.beans.Mantenimiento" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.MANTENIMIENTO);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
  String infraestructura = (String) request.getAttribute("infraestructura");
  Incidencia incidencia = (Incidencia) request.getAttribute("incidencia");

  String[] actividades = new String[0];
  if (mantenimiento.getActividadesRealizadas() != null && !mantenimiento.getActividadesRealizadas().isBlank()) {
      actividades = mantenimiento.getActividadesRealizadas().split("\n");
  }

  String avisoNoc = (String) session.getAttribute("avisoNoc");
  if (avisoNoc != null) {
      session.removeAttribute("avisoNoc");
  }

  // Contador
  BigDecimal capacidad = BigDecimal.ZERO;
  ArrayList<String> clientes = new ArrayList<>();
  ArrayList<Integer> segmentos = new ArrayList<>();
  for (Servicio sv : listaServicios) {
      capacidad = capacidad.add(sv.getCapacidad());
      if (!clientes.contains(sv.getRazonSocial())) {
          clientes.add(sv.getRazonSocial());
      }
      if (!segmentos.contains(sv.getIdSegmento())) {
          segmentos.add(sv.getIdSegmento());
      }
  }
  String color = listaServicios.isEmpty() ? "secondary" : "warning";
  String[][] kpis = {
      {"bi-hdd-rack", String.valueOf(listaServicios.size()), "Servicios afectados"},
      {"bi-speedometer2", capacidad.stripTrailingZeros().toPlainString() + " Gbps", "Capacidad afectada"},
      {"bi-briefcase", String.valueOf(clientes.size()), "Clientes afectados"},
      {"bi-bezier2", String.valueOf(segmentos.size()), "Segmentos"}
  };
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - <%=Html.esc(mantenimiento.getNombre())%></title>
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
      <div class="d-flex align-items-center gap-3">
        <a href="<%=ctx%>/MantenimientoServlet" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0"><%=Html.esc(mantenimiento.getNombre())%></h1>
        <span class="<%=Grafico.claseEstado(mantenimiento.getEstado())%>"><%=mantenimiento.getEstado()%></span>
      </div>
      <div class="d-flex align-items-center gap-2">
        <% if (gestiona && !mantenimiento.getEstado().equals("Finalizado")) { %>
        <a href="<%=ctx%>/MantenimientoServlet?action=editar&id=<%=mantenimiento.getIdMantenimiento()%>" class="btn btn-primary btn-sm">
          <i class="bi bi-pencil me-1"></i>Editar
        </a>
        <% } %>
        <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
      </div>
    </div>

    <%-- Aviso al NOC --%>
    <% if (avisoNoc != null) { %>
    <div class="alert alert-info alert-dismissible d-flex align-items-center gap-2" role="status">
      <i class="bi bi-envelope"></i>
      <div><%=Html.esc(avisoNoc)%></div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <div class="row g-3">
      <div class="col-lg-5">
        <%-- Datos --%>
        <div class="card h-100"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Datos</h2>
          <div class="row">
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Tipo</div>
              <div><%=mantenimiento.getTipo()%></div>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Incidencia</div>
              <% if (incidencia == null) { %>
                <span class="text-body-tertiary">—</span>
              <% } else { %>
                <a class="font-monospace text-decoration-none" href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=incidencia.getIdIncidencia()%>"><%=incidencia.getIdentificador()%></a>
              <% } %>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Fecha programada</div>
              <div><%=mantenimiento.getFechaRegistrada() != null ? sdf.format(mantenimiento.getFechaRegistrada()) : "—"%></div>
            </div>
            <div class="col-6 mb-3">
              <div class="small text-body-secondary">Duración estimada</div>
              <div><%=mantenimiento.getDuracionHoras()%> horas</div>
            </div>
            <div class="col-12 mb-3">
              <div class="small text-body-secondary">Infraestructura</div>
              <div><%=Html.esc(infraestructura)%></div>
            </div>
          </div>
          <div class="small text-body-secondary">Descripción</div>
          <div style="white-space: pre-line;"><%=Html.esc(mantenimiento.getDescripcion())%></div>
        </div></div>
      </div>

      <div class="col-lg-7">
        <%-- Actividades --%>
        <div class="card h-100"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Actividades realizadas</h2>
          <% if (actividades.length == 0) { %>
            <span class="text-body-tertiary">—</span>
          <% } else { %>
            <ol class="list-group list-group-numbered">
              <% for (String actividad : actividades) {
                   if (actividad.isBlank()) {
                       continue;
                   }
              %>
                <li class="list-group-item"><%=Html.esc(actividad.trim())%></li>
              <% } %>
            </ol>
          <% } %>
        </div></div>
      </div>
    </div>

    <%-- Servicios --%>
    <div class="card mt-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Servicios que podrían resultar afectados</h2>
      <div class="row g-3">
        <% for (String[] k : kpis) { %>
        <div class="col-6 col-xl-3">
          <div class="border rounded-3 p-3 h-100 d-flex align-items-center gap-3">
            <span class="rounded-circle bg-<%=color%>-subtle text-<%=color%>-emphasis d-inline-flex align-items-center justify-content-center p-3"><i class="bi <%=k[0]%> fs-4 lh-1"></i></span>
            <div>
              <div class="fs-3 fw-semibold lh-1"><%=k[1]%></div>
              <div class="small text-body-secondary mt-1"><%=k[2]%></div>
            </div>
          </div>
        </div>
        <% } %>
      </div>

      <div class="table-responsive mt-3">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Servicio</th>
              <th>Segmento</th>
              <th>Cliente</th>
              <th class="text-end">Capacidad</th>
            </tr>
          </thead>
          <tbody>
          <% if (listaServicios.isEmpty()) { %>
            <tr><td colspan="4" class="text-center text-body-secondary py-4">Ningún servicio vigente usa esta infraestructura.</td></tr>
          <% } %>
          <% for (Servicio sv : listaServicios) { %>
            <tr>
              <td class="font-monospace"><%=Html.esc(sv.getIdentificador())%></td>
              <td class="font-monospace">SEG-<%=String.format("%03d", sv.getIdSegmento())%></td>
              <td><%=Html.esc(sv.getRazonSocial())%></td>
              <td class="text-end"><%=sv.getCapacidad().stripTrailingZeros().toPlainString()%> <small class="text-body-secondary">Gbps</small></td>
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