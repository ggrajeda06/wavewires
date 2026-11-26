<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Date" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaServiciosCaducados" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Historial de segmentos</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Historial de segmentos"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Historial de segmentos</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Segmentos</div>
        <form method="get" action="<%=ctx%>/HistorialServlet" class="input-group input-group-sm" style="width: 240px;">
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
              <th>Servicios caducados</th>
              <th>Último vencimiento</th>
            </tr>
          </thead>
          <tbody>
          <% if (listaSegmentos.isEmpty()) { %>
            <tr><td colspan="4" class="text-center text-body-secondary py-4">No se encontraron segmentos.</td></tr>
          <% } %>
          <% for (Segmento s : listaSegmentos) {
               int caducados = 0;
               Date ultimo = null;
               for (Servicio sv : listaServiciosCaducados) {
                   if (sv.getIdSegmento() == s.getIdSegmento()) {
                       caducados++;
                       if (sv.getFechaCaducidad() != null && (ultimo == null || sv.getFechaCaducidad().after(ultimo))) {
                           ultimo = sv.getFechaCaducidad();
                       }
                   }
               }
          %>
            <tr>
              <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
              <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
              <td>
                <% if (caducados > 0) { %>
                  <button type="button" class="btn btn-sm btn-light border" data-bs-toggle="modal" data-bs-target="#modalCaducados<%=s.getIdSegmento()%>">
                    <%=caducados%> servicio<%=caducados != 1 ? "s" : ""%> <i class="bi bi-chevron-right small"></i>
                  </button>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <td class="text-body-secondary"><%=ultimo != null ? sdf.format(ultimo) : "—"%></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>

      <jsp:include page="paginacion.jsp"><jsp:param name="servlet" value="HistorialServlet"/></jsp:include>
    </div></div>
  </main>
</div>

<% for (Segmento s : listaSegmentos) {
     ArrayList<Servicio> caducadosDelSegmento = new ArrayList<>();
     for (Servicio sv : listaServiciosCaducados) {
         if (sv.getIdSegmento() == s.getIdSegmento()) {
             caducadosDelSegmento.add(sv);
         }
     }
     if (!caducadosDelSegmento.isEmpty()) {
%>
<%-- Caducados --%>
<div class="modal fade" id="modalCaducados<%=s.getIdSegmento()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered modal-lg">
    <div class="modal-content">
      <div class="modal-header">
        <div>
          <h5 class="modal-title">Servicios caducados · SEG-<%=String.format("%03d", s.getIdSegmento())%></h5>
          <div class="small text-body-secondary"><%=Html.esc(s.getNombreOrigen())%> ⇄ <%=Html.esc(s.getNombreDestino())%></div>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        <table class="table align-middle mb-0">
          <thead>
            <tr>
              <th>Servicio</th>
              <th>Cliente</th>
              <th class="text-end">Capacidad</th>
              <th class="text-end">Venció</th>
            </tr>
          </thead>
          <tbody>
          <% for (Servicio sv : caducadosDelSegmento) {
               String nombreServicio = (sv.getIdentificador() != null && !sv.getIdentificador().trim().isEmpty())
                                       ? sv.getIdentificador() : "Servicio " + sv.getIdServicio();
          %>
            <tr>
              <td class="font-monospace"><%=Html.esc(nombreServicio)%></td>
              <td><%=sv.getRazonSocial() != null ? Html.esc(sv.getRazonSocial()) : "—"%></td>
              <td class="text-end"><%=sv.getCapacidad() != null ? sv.getCapacidad().stripTrailingZeros().toPlainString() : "0"%> <small class="text-body-secondary">Gbps</small></td>
              <td class="text-end text-body-secondary"><%=sv.getFechaCaducidad() != null ? sdf.format(sv.getFechaCaducidad()) : "—"%></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cerrar</button>
      </div>
    </div>
  </div>
</div>
<%   }
   } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>