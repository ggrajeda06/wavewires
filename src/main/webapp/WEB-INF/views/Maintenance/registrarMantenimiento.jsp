<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.util.ArrayList" %>
<jsp:useBean id="listaLandings" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaIncidencias" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = (String) request.getAttribute("error");
  String nombreVal = request.getParameter("nombreId") == null ? "" : request.getParameter("nombreId");
  String descripcionVal = request.getParameter("descripcion") == null ? "" : request.getParameter("descripcion");
  String fechaVal = request.getParameter("fecha") == null ? "" : request.getParameter("fecha");
  String duracionVal = request.getParameter("duracion") == null ? "" : request.getParameter("duracion");
  String tipoVal = request.getParameter("tipoMantenimiento") == null ? "" : request.getParameter("tipoMantenimiento");
  String landingVal = request.getParameter("idLandingStation") == null ? "0" : request.getParameter("idLandingStation");
  String segmentoVal = request.getParameter("idSegmento") == null ? "0" : request.getParameter("idSegmento");
  String incidenciaVal = request.getParameter("idIncidencia") == null ? "0" : request.getParameter("idIncidencia");
  boolean infraElegida = !landingVal.equals("0") || !segmentoVal.equals("0");
  boolean consultado = infraElegida && error == null;

  // Contador
  BigDecimal capacidad = BigDecimal.ZERO;
  ArrayList<String> clientes = new ArrayList<>();
  ArrayList<Integer> segmentos = new ArrayList<>();
  if (consultado) {
      for (Servicio sv : listaServicios) {
          capacidad = capacidad.add(sv.getCapacidad());
          if (!clientes.contains(sv.getRazonSocial())) {
              clientes.add(sv.getRazonSocial());
          }
          if (!segmentos.contains(sv.getIdSegmento())) {
              segmentos.add(sv.getIdSegmento());
          }
      }
  }
  int afectados = consultado ? listaServicios.size() : 0;
  String color = afectados == 0 ? "secondary" : "warning";
  String[][] kpis = {
      {"bi-hdd-rack", String.valueOf(afectados), "Servicios afectados"},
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
  <title>OceanLink - Nuevo mantenimiento</title>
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
        <h1 class="h3 fw-bold mb-0">Nuevo mantenimiento</h1>
      </div>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div><%=Html.esc(error)%></div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <form action="<%=ctx%>/MantenimientoServlet?action=crear" method="POST">
      <div class="row g-3 align-items-start">
        <div class="col-lg-6">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Datos</h2>
            <div class="row g-3">
              <div class="col-12">
                <label for="nombreId" class="form-label">Nombre</label>
                <input type="text" class="form-control" id="nombreId" name="nombreId" maxlength="45" placeholder="Ej. Revisión de amplificadores" value="<%=Html.esc(nombreVal)%>" required>
              </div>
              <div class="col-12">
                <label for="descripcion" class="form-label">Descripción</label>
                <textarea class="form-control" id="descripcion" name="descripcion" rows="3" required><%=Html.esc(descripcionVal)%></textarea>
              </div>
              <div class="col-6">
                <label for="fecha" class="form-label">Fecha programada</label>
                <input type="date" class="form-control" id="fecha" name="fecha" value="<%=Html.esc(fechaVal)%>" required>
              </div>
              <div class="col-6">
                <label for="duracion" class="form-label">Duración (horas)</label>
                <input type="number" class="form-control" id="duracion" name="duracion" min="1" placeholder="Ej. 4" value="<%=Html.esc(duracionVal)%>" required>
              </div>
              <div class="col-12">
                <label for="tipoMantenimiento" class="form-label">Tipo</label>
                <select class="form-select" id="tipoMantenimiento" name="tipoMantenimiento" required>
                  <option value="" <%=tipoVal.isEmpty() ? "selected" : ""%> disabled>Seleccionar tipo</option>
                  <option value="Preventivo" <%=tipoVal.equals("Preventivo") ? "selected" : ""%>>Preventivo</option>
                  <option value="Correctivo" <%=tipoVal.equals("Correctivo") ? "selected" : ""%>>Correctivo</option>
                </select>
              </div>
            </div>
          </div></div>
        </div>

        <div class="col-lg-6">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Infraestructura</h2>
            <div class="row g-3">
              <div class="col-12">
                <label for="idLandingStation" class="form-label">Landing</label>
                <select class="form-select" id="idLandingStation" name="idLandingStation">
                  <option value="0">Ninguna</option>
                  <% for (LandingStation ls : listaLandings) { %>
                    <option value="<%=ls.getIdLandingStation()%>" <%=landingVal.equals(String.valueOf(ls.getIdLandingStation())) ? "selected" : ""%>>
                      <%=Html.esc(ls.getNombre())%> (<%=Html.esc(ls.getCiudad())%>, <%=Html.esc(ls.getPais())%>)
                    </option>
                  <% } %>
                </select>
              </div>
              <div class="col-12">
                <label for="idSegmento" class="form-label">o Segmento</label>
                <select class="form-select" id="idSegmento" name="idSegmento">
                  <option value="0">Ninguno</option>
                  <% for (Segmento s : listaSegmentos) { %>
                    <option value="<%=s.getIdSegmento()%>" <%=segmentoVal.equals(String.valueOf(s.getIdSegmento())) ? "selected" : ""%>>
                      SEG-<%=String.format("%03d", s.getIdSegmento())%> · <%=Html.esc(s.getNombreOrigen())%> ⇄ <%=Html.esc(s.getNombreDestino())%>
                    </option>
                  <% } %>
                </select>
              </div>
              <div class="col-12">
                <button type="submit" class="btn btn-light border btn-sm"
                        formaction="<%=ctx%>/MantenimientoServlet" formmethod="get" formnovalidate
                        name="action" value="formCrear">
                  <i class="bi bi-search me-1"></i>Consultar servicios afectados
                </button>
              </div>
              <div class="col-12">
                <label for="idIncidencia" class="form-label">Incidencia (solo correctivo)</label>
                <select class="form-select" id="idIncidencia" name="idIncidencia">
                  <option value="0">Ninguna</option>
                  <% for (Incidencia inc : listaIncidencias) {
                       String segmentosTexto = "";
                       for (Integer idSeg : inc.getIdsSegmentos()) {
                           segmentosTexto = segmentosTexto + " SEG-" + String.format("%03d", idSeg);
                       }
                  %>
                    <option value="<%=inc.getIdIncidencia()%>" <%=incidenciaVal.equals(String.valueOf(inc.getIdIncidencia())) ? "selected" : ""%>>
                      <%=inc.getIdentificador()%> · <%=inc.getSeveridad()%> ·<%=segmentosTexto%>
                    </option>
                  <% } %>
                </select>
              </div>
            </div>
          </div></div>
        </div>
      </div>

      <%-- Servicios --%>
      <div class="card my-3"><div class="card-body">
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

        <% if (consultado) { %>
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
        <% } %>
      </div></div>

      <div class="d-flex justify-content-end gap-2">
        <a href="<%=ctx%>/MantenimientoServlet" class="btn btn-light border">Cancelar</a>
        <button type="submit" class="btn btn-primary">Registrar</button>
      </div>
    </form>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>