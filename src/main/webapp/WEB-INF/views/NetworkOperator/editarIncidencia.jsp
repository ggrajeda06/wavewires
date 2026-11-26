<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="incidencia" type="com.oceanlink.beans.Incidencia" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="estadosPermitidos" type="java.util.ArrayList<java.lang.String>" scope="request" />
<jsp:useBean id="puedeCambiarSegmentos" type="java.lang.Boolean" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");
  String[] severidades = {"Baja", "Media", "Alta", "Crítica"};
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Editar <%=incidencia.getIdentificador()%></title>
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
        <a href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=incidencia.getIdIncidencia()%>" class="btn btn-light border btn-sm" aria-label="Volver"><i class="bi bi-arrow-left"></i></a>
        <h1 class="h3 fw-bold mb-0">Editar <span class="font-monospace"><%=incidencia.getIdentificador()%></span></h1>
        <span class="<%=Grafico.claseEstado(incidencia.getEstado())%>"><%=incidencia.getEstado()%></span>
      </div>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("severidad".equals(error)) { %>Elige la severidad de la incidencia.
        <% } else if ("segmentos".equals(error)) { %>Marca al menos un segmento afectado.
        <% } else if ("estado".equals(error)) { %>Ese cambio de estado no está permitido desde <%=incidencia.getEstado()%>.
        <% } else if ("observacion".equals(error)) { %>La observación puede tener como máximo 1000 caracteres.
        <% } else { %>No se pudo guardar la incidencia.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <form method="POST" action="<%=ctx%>/IncidenciaServlet">
      <input type="hidden" name="action" value="actualizar">
      <input type="hidden" name="id" value="<%=incidencia.getIdIncidencia()%>">
      <div class="row g-3 align-items-start">
        <div class="col-lg-5">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Datos</h2>
            <div class="row g-3">
              <div class="col-6">
                <label class="form-label">Severidad</label>
                <select class="form-select" name="severidad" required>
                  <% for (String sev : severidades) { %>
                    <option value="<%=sev%>" <%=sev.equals(incidencia.getSeveridad()) ? "selected" : ""%>><%=sev%></option>
                  <% } %>
                </select>
              </div>
              <div class="col-6">
                <label class="form-label">Estado</label>
                <% if (estadosPermitidos.isEmpty()) { %>
                  <input type="hidden" name="estado" value="">
                  <input type="text" class="form-control" value="<%=incidencia.getEstado()%>" disabled>
                <% } else { %>
                  <select class="form-select" name="estado">
                    <option value=""><%=incidencia.getEstado()%></option>
                    <% for (String est : estadosPermitidos) { %>
                      <option value="<%=est%>"><%=est%></option>
                    <% } %>
                  </select>
                <% } %>
              </div>
              <div class="col-12">
                <label class="form-label">Nueva observación</label>
                <textarea class="form-control" name="observacion" rows="3" maxlength="1000"></textarea>
              </div>
              <div class="col-12">
                <div class="small text-body-secondary mb-1">Observaciones anteriores</div>
                <div class="border rounded px-3 py-2 bg-body-tertiary small" style="white-space: pre-line; min-height: 70px;"><%=incidencia.getObservaciones() == null ? "—" : Html.esc(incidencia.getObservaciones())%></div>
              </div>
            </div>
            <div class="d-flex justify-content-end gap-2 mt-4">
              <a href="<%=ctx%>/IncidenciaServlet?action=ver&id=<%=incidencia.getIdIncidencia()%>" class="btn btn-light border">Cancelar</a>
              <button type="submit" class="btn btn-primary">Guardar</button>
            </div>
          </div></div>
        </div>

        <div class="col-lg-7">
          <div class="card"><div class="card-body">
            <h2 class="h6 fw-semibold mb-3">Segmentos afectados</h2>
            <ul class="list-group">
              <% for (Segmento s : listaSegmentos) {
                   boolean marcado = incidencia.getIdsSegmentos().contains(s.getIdSegmento());
                   if (!puedeCambiarSegmentos && !marcado) {
                       continue;
                   }
              %>
              <li class="list-group-item d-flex align-items-center gap-3">
                <% if (puedeCambiarSegmentos) { %>
                  <input class="form-check-input m-0" type="checkbox" name="idSegmento" value="<%=s.getIdSegmento()%>" id="seg<%=s.getIdSegmento()%>" <%=marcado ? "checked" : ""%>>
                <% } %>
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
      </div>
    </form>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>