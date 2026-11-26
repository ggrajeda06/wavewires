<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%
  String ctx = request.getContextPath();
  int totalRed = (Integer) request.getAttribute("totalRed");
  int usadaRed = (Integer) request.getAttribute("usadaRed");
  int reservadaRed = (Integer) request.getAttribute("reservadaRed");
  int disponibleRed = (Integer) request.getAttribute("disponibleRed");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Capacidad de la red</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Capacidad de red"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Capacidad de la red</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Resumen --%>
    <div class="card mb-3"><div class="card-body p-4">
      <div class="row align-items-center g-4">
        <div class="col-md-3">
          <div class="small text-body-secondary">Capacidad total</div>
          <div class="fs-2 fw-semibold"><%=totalRed%> <span class="fs-6 fw-normal text-body-secondary">Gbps</span></div>
        </div>
        <div class="col-md-9">
          <div class="progress-stacked" style="height: 14px">
            <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(usadaRed, totalRed)%>%; height: 14px"><div class="progress-bar bg-primary"></div></div>
            <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(reservadaRed, totalRed)%>%; height: 14px"><div class="progress-bar bg-info"></div></div>
          </div>
          <div class="row g-4 mt-1 small">
            <div class="col-auto">
              <div class="text-body-secondary"><i class="bi bi-square-fill text-primary me-1"></i>En uso</div>
              <div class="fs-5 fw-semibold"><%=usadaRed%> <span class="small fw-normal text-body-secondary">Gbps · <%=Math.round(Grafico.porcentaje(usadaRed, totalRed))%> %</span></div>
            </div>
            <div class="col-auto">
              <div class="text-body-secondary"><i class="bi bi-square-fill text-info me-1"></i>Reservada</div>
              <div class="fs-5 fw-semibold"><%=reservadaRed%> <span class="small fw-normal text-body-secondary">Gbps · <%=Math.round(Grafico.porcentaje(reservadaRed, totalRed))%> %</span></div>
            </div>
            <div class="col-auto">
              <div class="text-body-secondary"><i class="bi bi-square-fill text-body-tertiary me-1"></i>Disponible</div>
              <div class="fs-5 fw-semibold"><%=disponibleRed%> <span class="small fw-normal text-body-secondary">Gbps · <%=Math.round(Grafico.porcentaje(disponibleRed, totalRed))%> %</span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Ocupación por segmento</div>
        <form method="get" action="<%=ctx%>/CapacidadServlet" class="input-group input-group-sm" style="width: 260px;">
          <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
          <input type="search" name="buscar" class="form-control" placeholder="Buscar segmento o ruta"
                 value="<%=Html.esc(request.getParameter("buscar"))%>">
        </form>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Segmento</th>
              <th>Ruta</th>
              <th>Ocupación
                <span class="small fw-normal text-body-secondary ms-2 text-nowrap">
                  <i class="bi bi-square-fill text-primary small me-1"></i>usada
                  <i class="bi bi-square-fill text-info small ms-2 me-1"></i>reservada
                </span>
              </th>
              <th class="text-end">Disponible</th>
              <th>Nivel de uso</th>
            </tr>
          </thead>
          <tbody>
          <% if (listaSegmentos.isEmpty()) { %>
            <tr><td colspan="5" class="text-center text-body-secondary py-4">No se encontraron segmentos.</td></tr>
          <% } %>
          <% for (Segmento s : listaSegmentos) {
               int total = s.getCapacidadTotal() != null ? s.getCapacidadTotal().intValue() : 0;
               int usada = s.getCapacidadUsada() != null ? s.getCapacidadUsada().intValue() : 0;
               int reservada = s.getCapacidadReservada() != null ? s.getCapacidadReservada().intValue() : 0;
               int disponible = Math.max(0, total - usada - reservada);
               double pct = Grafico.porcentaje(usada + reservada, total);

               String nivel = "Normal";
               String color = "success";
               if (pct > 95.0) {
                   nivel = "Uso crítico";
                   color = "danger";
               } else if (pct >= 80.0) {
                   nivel = "Alto uso";
                   color = "warning";
               }
          %>
            <tr>
              <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
              <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
              <td style="width: 28%">
                <div class="d-flex align-items-center gap-2">
                  <div class="progress-stacked flex-grow-1" style="height: 8px">
                    <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(usada, total)%>%; height: 8px"><div class="progress-bar bg-primary"></div></div>
                    <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(reservada, total)%>%; height: 8px"><div class="progress-bar bg-info"></div></div>
                  </div>
                  <small class="text-body-secondary text-nowrap text-end" style="width: 7.5rem"><%=usada + reservada%> / <%=total%> Gbps</small>
                </div>
              </td>
              <td class="text-end"><%=disponible%> <small class="text-body-secondary">Gbps</small></td>
              <td>
                <span class="badge rounded-pill bg-<%=color%>-subtle text-<%=color%>-emphasis border border-<%=color%>-subtle"><%=nivel%></span>
                <small class="text-body-secondary ms-1"><%=Math.round(pct)%> %</small>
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