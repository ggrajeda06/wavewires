<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.Incidencia" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaActivas" type="java.util.ArrayList<com.oceanlink.beans.Incidencia>" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();

  // Contador
  int operativos = 0;
  int degradados = 0;
  int fueraDeServicio = 0;
  int enMantenimiento = 0;
  for (Segmento s : listaSegmentos) {
      if (s.getEstado().equals("Operativo")) {
          operativos++;
      } else if (s.getEstado().equals("Degradado")) {
          degradados++;
      } else if (s.getEstado().equals("Fuera de servicio")) {
          fueraDeServicio++;
      } else {
          enMantenimiento++;
      }
  }
  int total = listaSegmentos.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Estado de la red</title>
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
      <h1 class="h3 fw-bold mb-0">Estado de la red</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Estado de los segmentos</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{operativos, degradados, enMantenimiento, fueraDeServicio}, new String[]{"success", "warning", "info", "danger"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">segmentos</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-success me-1 small"></i>Operativos</div>
              <div class="fs-4 fw-semibold"><%=operativos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-warning me-1 small"></i>Degradados</div>
              <div class="fs-4 fw-semibold"><%=degradados%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-info me-1 small"></i>En mantenimiento</div>
              <div class="fs-4 fw-semibold"><%=enMantenimiento%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-danger me-1 small"></i>Fuera de servicio</div>
              <div class="fs-4 fw-semibold"><%=fueraDeServicio%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Segmentos</div>
        <a href="<%=ctx%>/IncidenciaServlet?action=estadoRed" class="btn btn-light border btn-sm"><i class="bi bi-arrow-clockwise me-1"></i>Actualizar</a>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Segmento</th>
              <th>Ruta</th>
              <th>Estado</th>
              <th>Ocupación</th>
              <th class="text-center">Incidencias</th>
              <th>Servicios</th>
            </tr>
          </thead>
          <tbody>
          <% for (Segmento s : listaSegmentos) {
               double total2 = s.getCapacidadTotal().doubleValue();
               double ocupada = s.getCapacidadUsada().doubleValue() + s.getCapacidadReservada().doubleValue();
               double porcentaje = Grafico.porcentaje(ocupada, total2);

               int vigentes = 0;
               int caidos = 0;
               for (Servicio sv : listaServicios) {
                   if (sv.getIdSegmento() == s.getIdSegmento() && sv.isVigente()) {
                       vigentes++;
                       if (sv.getEstado().equals("Caído")) {
                           caidos++;
                       }
                   }
               }

               int incidenciasSegmento = 0;
               for (Incidencia inc : listaActivas) {
                   if (inc.getIdsSegmentos().contains(s.getIdSegmento())) {
                       incidenciasSegmento++;
                   }
               }
          %>
            <tr>
              <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
              <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
              <td><span class="<%=Grafico.claseEstado(s.getEstado())%>"><%=s.getEstado()%></span></td>
              <td style="width: 18%">
                <div class="d-flex align-items-center gap-2">
                  <div class="progress flex-grow-1" role="progressbar" style="height: 8px">
                    <div class="progress-bar bg-primary" style="width: <%=porcentaje%>%"></div>
                  </div>
                  <small class="text-body-secondary text-end" style="width: 2.5rem"><%=Math.round(porcentaje)%>%</small>
                </div>
              </td>
              <td class="text-center">
                <% if (incidenciasSegmento > 0) { %><%=incidenciasSegmento%><% } else { %><span class="text-body-tertiary">—</span><% } %>
              </td>
              <td class="text-nowrap">
                <% if (vigentes > 0) { %>
                  <a href="<%=ctx%>/IncidenciaServlet?action=serviciosSegmento&id=<%=s.getIdSegmento()%>" class="btn btn-sm btn-light border">
                    <%=vigentes%> servicio<%=vigentes != 1 ? "s" : ""%> <i class="bi bi-chevron-right small"></i>
                  </a>
                  <% if (caidos > 0) { %><span class="badge text-bg-danger ms-1"><%=caidos%> caído<%=caidos != 1 ? "s" : ""%></span><% } %>
                <% } else { %>
                  <a href="<%=ctx%>/IncidenciaServlet?action=serviciosSegmento&id=<%=s.getIdSegmento()%>" class="text-body-tertiary text-decoration-none">—</a>
                <% } %>
              </td>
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