<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%
  String ctx = request.getContextPath();
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.PLANIFICADOR);
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Registro de reservas</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Registro de reservas"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Registro de reservas</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if ("excede".equals(request.getParameter("error"))) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>La reserva no puede ser negativa ni superar la capacidad libre del segmento.</div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Segmentos</div>
        <form method="get" action="<%=ctx%>/ReservaServlet" class="input-group input-group-sm" style="width: 240px;">
          <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
          <input type="search" name="buscar" class="form-control" placeholder="Buscar segmento o ruta"
                 value="<%=Html.esc(request.getParameter("buscar"))%>">
        </form>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-3">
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
              <th class="text-end">Reservada</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (listaSegmentos.isEmpty()) { %>
            <tr><td colspan="5" class="text-center text-body-secondary py-4">No se encontraron segmentos.</td></tr>
          <% } %>
          <% for (Segmento s : listaSegmentos) {
               double total = s.getCapacidadTotal().doubleValue();
               double usada = s.getCapacidadUsada().doubleValue();
               double reservada = s.getCapacidadReservada().doubleValue();
          %>
            <tr>
              <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
              <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
              <td style="width: 30%">
                <div class="d-flex align-items-center gap-2">
                  <div class="progress-stacked flex-grow-1" style="height: 8px">
                    <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(usada, total)%>%; height: 8px"><div class="progress-bar bg-primary"></div></div>
                    <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(reservada, total)%>%; height: 8px"><div class="progress-bar bg-info"></div></div>
                  </div>
                  <small class="text-body-secondary text-nowrap text-end" style="width: 7.5rem">
                    <%=s.getCapacidadUsada().add(s.getCapacidadReservada()).stripTrailingZeros().toPlainString()%> / <%=s.getCapacidadTotal().stripTrailingZeros().toPlainString()%> Gbps
                  </small>
                </div>
              </td>
              <td class="text-end">
                <% if (reservada > 0) { %>
                  <b><%=s.getCapacidadReservada().stripTrailingZeros().toPlainString()%></b> <small class="text-body-secondary">Gbps</small>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <% if (gestiona) { %>
              <td class="text-end">
                <button type="button" class="btn btn-sm btn-light border" title="Modificar reserva"
                        data-bs-toggle="modal" data-bs-target="#modificarReserva<%=s.getIdSegmento()%>"><i class="bi bi-pencil"></i></button>
              </td>
              <% } %>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <jsp:include page="paginacion.jsp"><jsp:param name="servlet" value="ReservaServlet"/></jsp:include>
    </div></div>
  </main>
</div>

<% if (gestiona) {
     for (Segmento s : listaSegmentos) {
       double total = s.getCapacidadTotal().doubleValue();
       double usada = s.getCapacidadUsada().doubleValue();
       double reservada = s.getCapacidadReservada().doubleValue();
%>
<%-- Editar --%>
<div class="modal fade" id="modificarReserva<%=s.getIdSegmento()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <div>
          <h5 class="modal-title">Reserva de SEG-<%=String.format("%03d", s.getIdSegmento())%></h5>
          <div class="small text-body-secondary"><%=Html.esc(s.getNombreOrigen())%> ⇄ <%=Html.esc(s.getNombreDestino())%></div>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/ReservaServlet?action=actualizar">
        <input type="hidden" name="idSegmento" value="<%=s.getIdSegmento()%>">
        <div class="modal-body">
          <div class="progress-stacked" style="height: 10px">
            <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(usada, total)%>%; height: 10px"><div class="progress-bar bg-primary"></div></div>
            <div class="progress" role="progressbar" style="width: <%=Grafico.porcentaje(reservada, total)%>%; height: 10px"><div class="progress-bar bg-info"></div></div>
          </div>
          <div class="row text-center small mt-3 mb-4">
            <div class="col"><div class="text-body-secondary">Total</div><b><%=s.getCapacidadTotal().stripTrailingZeros().toPlainString()%> Gbps</b></div>
            <div class="col"><div class="text-body-secondary">Usada</div><b><%=s.getCapacidadUsada().stripTrailingZeros().toPlainString()%> Gbps</b></div>
            <div class="col"><div class="text-body-secondary">Máximo a reservar</div><b><%=s.getCapacidadTotal().subtract(s.getCapacidadUsada()).stripTrailingZeros().toPlainString()%> Gbps</b></div>
          </div>
          <label class="form-label">Capacidad reservada (Gbps)</label>
          <input type="number" name="capacidadReservada" class="form-control" min="0" step="0.01"
                 max="<%=s.getCapacidadTotal().subtract(s.getCapacidadUsada()).toPlainString()%>"
                 value="<%=s.getCapacidadReservada().stripTrailingZeros().toPlainString()%>" required>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
          <button type="submit" class="btn btn-primary">Guardar</button>
        </div>
      </form>
    </div>
  </div>
</div>
<%   }
   } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
