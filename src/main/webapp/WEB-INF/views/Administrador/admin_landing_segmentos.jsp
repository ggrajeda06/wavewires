<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="landing" type="com.oceanlink.beans.LandingStation" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaLandings" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<%
  String ctx = request.getContextPath();

  String estadoLanding = "Operativa";
  if (listaSegmentos.isEmpty()) {
      estadoLanding = "Sin segmentos";
  } else {
      for (Segmento s : listaSegmentos) {
          if (!"Operativo".equals(s.getEstado())) {
              estadoLanding = "Afectada";
          }
      }
  }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - <%=Html.esc(landing.getNombre())%></title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/Administrador/sidebar.jsp">
    <jsp:param name="menu" value="Landing Stations"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <div class="d-flex align-items-center gap-3">
        <a href="<%=ctx%>/LandingStationServlet" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0"><%=Html.esc(landing.getNombre())%></h1>
      </div>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <div class="row g-3 align-items-start">
      <%-- Datos de la landing --%>
      <div class="col-lg-4">
        <div class="card"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Datos</h2>
          <div class="mb-3">
            <div class="small text-body-secondary">Ubicación</div>
            <div><%=Html.esc(landing.getCiudad())%>, <%=Html.esc(landing.getPais())%></div>
          </div>
          <div class="mb-3">
            <div class="small text-body-secondary">Estado</div>
            <div><span class="<%=Grafico.claseEstado(estadoLanding)%>"><%=estadoLanding%></span></div>
          </div>
          <div class="mb-3">
            <div class="small text-body-secondary">Segmentos</div>
            <div><%=listaSegmentos.size()%></div>
          </div>
          <button type="button" class="btn btn-light border w-100" data-bs-toggle="modal" data-bs-target="#editarLanding">
            <i class="bi bi-pencil me-1"></i>Editar landing
          </button>
        </div></div>
      </div>

      <div class="col-lg-8">
        <div class="card"><div class="card-body">
          <h2 class="h6 fw-semibold mb-3">Segmentos de <%=Html.esc(landing.getNombre())%></h2>
          <% if (listaSegmentos.isEmpty()) { %>
            <p class="text-body-secondary mb-0">Esta landing station no tiene segmentos.</p>
          <% } else { %>
          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
              <thead>
                <tr>
                  <th>Segmento</th>
                  <th>Ruta</th>
                  <th>Estado</th>
                  <th>Capacidad
                    <span class="small fw-normal text-body-secondary ms-2 text-nowrap">
                      <i class="bi bi-square-fill text-primary small me-1"></i>usada
                      <i class="bi bi-square-fill text-info small ms-2 me-1"></i>reservada
                    </span>
                  </th>
                </tr>
              </thead>
              <tbody>
              <% for (Segmento s : listaSegmentos) {

                   int idOtro = s.getIdDestino();
                   if (s.getIdDestino() == landing.getIdLandingStation()) {
                       idOtro = s.getIdOrigen();
                   }
                   String nombreOtro = "";
                   for (LandingStation ls : listaLandings) {
                       if (ls.getIdLandingStation() == idOtro) {
                           nombreOtro = ls.getNombre();
                       }
                   }
                   double usada = s.getCapacidadUsada().doubleValue();
                   double reservada = s.getCapacidadReservada().doubleValue();
                   double totalCap = s.getCapacidadTotal().doubleValue();
              %>
                <tr>
                  <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
                  <td><%=Html.esc(landing.getNombre())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(nombreOtro)%></td>
                  <td><span class="<%=Grafico.claseEstado(s.getEstado())%>"><%=s.getEstado()%></span></td>
                  <td style="width: 32%">
                    <div class="d-flex align-items-center gap-2">
                      <div class="progress-stacked flex-grow-1" style="height: 8px">
                        <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(usada, totalCap)%>%; height: 8px"><div class="progress-bar bg-primary"></div></div>
                        <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(reservada, totalCap)%>%; height: 8px"><div class="progress-bar bg-info"></div></div>
                      </div>
                      <small class="text-body-secondary text-nowrap text-end" style="width: 7.5rem">
                        <%=s.getCapacidadUsada().add(s.getCapacidadReservada()).stripTrailingZeros().toPlainString()%> / <%=s.getCapacidadTotal().stripTrailingZeros().toPlainString()%> Gbps
                      </small>
                    </div>
                  </td>
                </tr>
              <% } %>
              </tbody>
            </table>
          </div>
          <% } %>
        </div></div>
      </div>
    </div>
  </main>
</div>

<%--  editar  --%>
<div class="modal fade" id="editarLanding" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar landing station</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/LandingStationServlet?action=actualizar">
        <input type="hidden" name="id" value="<%=landing.getIdLandingStation()%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Nombre</label>
              <input type="text" name="nombre" class="form-control" maxlength="100" value="<%=Html.esc(landing.getNombre())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">País</label>
              <input type="text" name="pais" class="form-control" maxlength="100" value="<%=Html.esc(landing.getPais())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Ciudad</label>
              <input type="text" name="ciudad" class="form-control" maxlength="100" value="<%=Html.esc(landing.getCiudad())%>" required>
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
          <button type="submit" class="btn btn-primary">Guardar</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
