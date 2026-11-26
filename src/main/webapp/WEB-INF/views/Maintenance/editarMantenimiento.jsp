<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="mantenimiento" type="com.oceanlink.beans.Mantenimiento" scope="request" />
<jsp:useBean id="estadosPermitidos" type="java.util.ArrayList<java.lang.String>" scope="request" />
<jsp:useBean id="listaLandings" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaIncidencias" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = (String) request.getAttribute("error");
  String infraestructura = (String) request.getAttribute("infraestructura");
  boolean pendiente = mantenimiento.getEstado().equals("Pendiente");
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  String nombreVal = request.getParameter("nombreId") != null ? request.getParameter("nombreId") : mantenimiento.getNombre();
  String descripcionVal = request.getParameter("descripcion") != null ? request.getParameter("descripcion") : mantenimiento.getDescripcion();
  String fechaVal = request.getParameter("fecha") != null ? request.getParameter("fecha") : mantenimiento.getFechaRegistrada().toString();
  String duracionVal = request.getParameter("duracion") != null ? request.getParameter("duracion") : String.valueOf(mantenimiento.getDuracionHoras());
  String estadoVal = request.getParameter("estado") != null ? request.getParameter("estado") : mantenimiento.getEstado();
  String tipoVal = request.getParameter("tipoMantenimiento") != null ? request.getParameter("tipoMantenimiento") : mantenimiento.getTipo();
  String landingVal = request.getParameter("idLandingStation") != null ? request.getParameter("idLandingStation") : String.valueOf(mantenimiento.getIdLandingStation());
  String segmentoVal = request.getParameter("idSegmento") != null ? request.getParameter("idSegmento") : String.valueOf(mantenimiento.getIdSegmento());
  String incidenciaVal = request.getParameter("idIncidencia") != null ? request.getParameter("idIncidencia") : String.valueOf(mantenimiento.getIdIncidencia());

  String actividadesVal = (String) request.getAttribute("actividadesEditadas");
  if (actividadesVal == null) {
      actividadesVal = mantenimiento.getActividadesRealizadas();
  }
  String[] filasActividades = actividadesVal == null || actividadesVal.isBlank()
          ? new String[]{""}
          : actividadesVal.lines()
                  .filter(linea -> !linea.isBlank())
                  .toArray(String[]::new);
  String[] filasTemporales = (String[]) request.getAttribute("filasTemporales");
  if (filasTemporales != null) {
      filasActividades = filasTemporales;
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Editar mantenimiento</title>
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
        <a href="<%=ctx%>/MantenimientoServlet?action=ver&id=<%=mantenimiento.getIdMantenimiento()%>" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0">Editar mantenimiento</h1>
        <span class="<%=Grafico.claseEstado(mantenimiento.getEstado())%>"><%=mantenimiento.getEstado()%></span>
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

    <form action="<%=ctx%>/MantenimientoServlet?action=actualizar" method="POST">
      <input type="hidden" name="id" value="<%=mantenimiento.getIdMantenimiento()%>">
      <div class="row g-3 align-items-start">
        <div class="col-lg-6">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Datos</h2>
            <div class="row g-3">
              <div class="col-12">
                <label for="nombreId" class="form-label">Nombre</label>
                <input type="text" class="form-control" id="nombreId" name="nombreId" maxlength="45" value="<%=Html.esc(nombreVal)%>" required>
              </div>
              <div class="col-12">
                <label for="descripcion" class="form-label">Descripción</label>
                <textarea class="form-control" id="descripcion" name="descripcion" rows="3" required><%=Html.esc(descripcionVal)%></textarea>
              </div>
              <div class="col-6">
                <label for="fecha" class="form-label">Fecha programada</label>
                <% if (pendiente) { %>
                  <input type="date" class="form-control" id="fecha" name="fecha" value="<%=Html.esc(fechaVal)%>" required>
                <% } else { %>
                  <input type="text" class="form-control" value="<%=sdf.format(mantenimiento.getFechaRegistrada())%>" disabled>
                <% } %>
              </div>
              <div class="col-6">
                <label for="duracion" class="form-label">Duración (horas)</label>
                <% if (pendiente) { %>
                  <input type="number" class="form-control" id="duracion" name="duracion" min="1" value="<%=Html.esc(duracionVal)%>" required>
                <% } else { %>
                  <input type="text" class="form-control" value="<%=mantenimiento.getDuracionHoras()%>" disabled>
                <% } %>
              </div>
              <div class="col-12">
                <label for="estado" class="form-label">Estado</label>
                <select class="form-select" id="estado" name="estado" required>
                  <% for (String est : estadosPermitidos) { %>
                    <option value="<%=est%>" <%=est.equals(estadoVal) ? "selected" : ""%>><%=est%></option>
                  <% } %>
                </select>
              </div>
            </div>
          </div></div>
        </div>

        <div class="col-lg-6">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Infraestructura</h2>
            <% if (pendiente) { %>
            <div class="row g-3">
              <div class="col-12">
                <label for="tipoMantenimiento" class="form-label">Tipo</label>
                <select class="form-select" id="tipoMantenimiento" name="tipoMantenimiento" required>
                  <option value="Preventivo" <%=tipoVal.equals("Preventivo") ? "selected" : ""%>>Preventivo</option>
                  <option value="Correctivo" <%=tipoVal.equals("Correctivo") ? "selected" : ""%>>Correctivo</option>
                </select>
              </div>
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
            <% } else { %>
            <div class="row">
              <div class="col-6 mb-3">
                <div class="small text-body-secondary">Tipo</div>
                <div><%=mantenimiento.getTipo()%></div>
              </div>
              <div class="col-6 mb-3">
                <div class="small text-body-secondary">Incidencia</div>
                <% if (mantenimiento.getIdIncidencia() > 0) { %>
                  <a class="text-decoration-none" href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=mantenimiento.getIdIncidencia()%>">Ver incidencia</a>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </div>
              <div class="col-12">
                <div class="small text-body-secondary">Infraestructura</div>
                <div><%=Html.esc(infraestructura)%></div>
              </div>
            </div>
            <% } %>
          </div></div>
        </div>

        <div class="col-12">
          <%-- Actividades --%>
          <div class="card"><div class="card-body">
            <div class="d-flex justify-content-between align-items-center mb-3">
              <h2 class="h6 fw-semibold mb-0">Actividades realizadas</h2>
              <button type="submit" name="agregarActividad" value="1" class="btn btn-light border btn-sm" formnovalidate>
                <i class="bi bi-plus-lg me-1"></i>Agregar actividad
              </button>
            </div>
            <ol class="ps-4 mb-0">
              <% for (int i = 0; i < filasActividades.length; i++) { %>
                <li class="mb-2">
                  <div class="d-flex align-items-center gap-2">
                    <input type="text" class="form-control" name="actividades" aria-label="Actividad <%=i + 1%>"
                           value="<%=Html.esc(filasActividades[i])%>">
                    <button type="submit" name="quitarActividad" value="<%=i + 1%>" class="btn btn-light border btn-sm" title="Quitar" formnovalidate>
                      <i class="bi bi-x-lg"></i>
                    </button>
                  </div>
                </li>
              <% } %>
            </ol>
          </div></div>
        </div>
      </div>

      <div class="d-flex justify-content-end gap-2 mt-3">
        <a href="<%=ctx%>/MantenimientoServlet?action=ver&id=<%=mantenimiento.getIdMantenimiento()%>" class="btn btn-light border">Cancelar</a>
        <button type="submit" class="btn btn-primary">Guardar</button>
      </div>
    </form>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>