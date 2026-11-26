<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.ServicioAfectado" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="java.text.SimpleDateFormat" %>
<jsp:useBean id="listaRestauraciones" type="java.util.ArrayList<com.oceanlink.beans.ServicioAfectado>" scope="request" />
<%
  String ctx = request.getContextPath();
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Restauraciones</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/NetworkOperator/sidebar.jsp">
    <jsp:param name="menu" value="Restauraciones"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Restauraciones</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <div class="card"><div class="card-body">
      <div class="fw-semibold mb-3">Servicios restaurados</div>
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Incidencia</th>
              <th>Servicio</th>
              <th>Segmento</th>
              <th>Cliente</th>
              <th class="text-end">Capacidad</th>
              <th>Restaurado</th>
            </tr>
          </thead>
          <tbody>
          <% if (listaRestauraciones.isEmpty()) { %>
            <tr><td colspan="6" class="text-center text-body-secondary py-4">Todavía no hay servicios restaurados.</td></tr>
          <% } %>
          <% for (ServicioAfectado sa : listaRestauraciones) { %>
            <tr>
              <td>
                <a class="font-monospace fw-semibold text-decoration-none text-nowrap"
                   href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=sa.getIdIncidencia()%>"><%=sa.getIdentificadorIncidencia()%></a>
              </td>
              <td class="font-monospace"><%=Html.esc(sa.getIdentificadorServicio())%></td>
              <td class="font-monospace">SEG-<%=String.format("%03d", sa.getIdSegmento())%></td>
              <td><%=Html.esc(sa.getRazonSocial())%></td>
              <td class="text-end"><%=sa.getCapacidad().stripTrailingZeros().toPlainString()%> <small class="text-body-secondary">Gbps</small></td>
              <td class="text-body-secondary"><%=sa.getFechaRestauracion() != null ? sdf.format(sa.getFechaRestauracion()) : "—"%></td>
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