<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");
  String segmentoMarcado = request.getParameter("idSegmento") == null ? "" : request.getParameter("idSegmento");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Registrar incidencia</title>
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
        <h1 class="h3 fw-bold mb-0">Registrar incidencia</h1>
      </div>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("severidad".equals(error)) { %>Elige la severidad de la incidencia.
        <% } else if ("observacion".equals(error)) { %>La observación puede tener como máximo 1000 caracteres.
        <% } else if ("segmentos".equals(error)) { %>Marca al menos un segmento afectado.
        <% } else { %>No se pudo registrar la incidencia. Revisa los segmentos marcados.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <form method="POST" action="<%=ctx%>/IncidenciaServlet">
      <input type="hidden" name="action" value="crear">
      <div class="row g-3 align-items-start">
        <div class="col-lg-7">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Segmentos afectados</h2>
            <ul class="list-group">
              <% for (Segmento s : listaSegmentos) { %>
              <li class="list-group-item d-flex align-items-center gap-3">
                <input class="form-check-input m-0" type="checkbox" name="idSegmento" value="<%=s.getIdSegmento()%>" id="seg<%=s.getIdSegmento()%>"
                       <%=segmentoMarcado.equals(String.valueOf(s.getIdSegmento())) ? "checked" : ""%>>
                <label class="form-check-label flex-grow-1" for="seg<%=s.getIdSegmento()%>">
                  <span class="font-monospace me-2">SEG-<%=String.format("%03d", s.getIdSegmento())%></span>
                  <%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%>
                </label>
                <span class="<%=Grafico.claseEstado(s.getEstado())%>"><%=s.getEstado()%></span>
              </li>
              <% } %>
            </ul>
          </div></div>
        </div>

        <div class="col-lg-5">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Datos</h2>
            <div class="mb-3">
              <label class="form-label">Severidad</label>
              <select class="form-select" name="severidad" required>
                <option value="" selected disabled>Seleccionar severidad</option>
                <option value="Baja">Baja</option>
                <option value="Media">Media</option>
                <option value="Alta">Alta</option>
                <option value="Crítica">Crítica</option>
              </select>
            </div>
            <div class="mb-4">
              <label class="form-label">Observación inicial</label>
              <textarea class="form-control" name="observaciones" rows="4" maxlength="1000" placeholder="Opcional"></textarea>
            </div>
            <div class="d-flex justify-content-end gap-2">
              <a href="<%=ctx%>/IncidenciaServlet" class="btn btn-light border">Cancelar</a>
              <button type="submit" class="btn btn-primary">Registrar</button>
            </div>
          </div></div>
        </div>
      </div>
    </form>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>