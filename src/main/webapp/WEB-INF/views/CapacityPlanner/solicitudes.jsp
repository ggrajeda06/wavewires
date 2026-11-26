<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Solicitudes" %>
<%@ page import="com.oceanlink.beans.Cliente" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="com.oceanlink.servlets.SolicitudesServlet" %>
<%@ page import="java.math.BigDecimal" %>
<jsp:useBean id="todasSolicitudes" type="java.util.ArrayList<com.oceanlink.beans.Solicitudes>" scope="request" />
<jsp:useBean id="listaSolicitudes" type="java.util.ArrayList<com.oceanlink.beans.Solicitudes>" scope="request" />
<jsp:useBean id="listaClientes" type="java.util.ArrayList<com.oceanlink.beans.Cliente>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%!
  String colorSolicitud(String estado) {
      switch (estado) {
          case "En evaluación": return "warning";
          case "Aprobado": return "info";
          case "Provisionado": return "primary";
          case "Pendiente por Capacidad": return "dark";
          case "Rechazado": return "danger";
          default: return "secondary";
      }
  }
%>
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.PLANIFICADOR);

  // Contador
  String[] estados = {"Registrado", "En evaluación", "Aprobado", "Pendiente por Capacidad", "Provisionado", "Rechazado"};
  int[] cantidades = new int[estados.length];
  String[] colores = new String[estados.length];
  for (int i = 0; i < estados.length; i++) {
      colores[i] = colorSolicitud(estados[i]);
      for (Solicitudes s : todasSolicitudes) {
          if (estados[i].equals(s.getEstado())) {
              cantidades[i]++;
          }
      }
  }
  int total = todasSolicitudes.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Solicitudes de capacidad</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Solicitudes"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Solicitudes de capacidad</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("datos".equals(error)) { %>Revisa los datos: cliente, capacidad mayor que 0, origen y destino, duración de 1 a 120 meses.
        <% } else if ("estado".equals(error)) { %>Ese cambio de estado no está permitido desde el estado actual.
        <% } else if ("segmento".equals(error)) { %>Asigna un segmento para aprobar, provisionar o activar la solicitud.
        <% } else if ("sinReserva".equals(error)) { %>No se puede provisionar: la capacidad solicitada supera la reservada del segmento.
        <% } else if ("fueraServicio".equals(error)) { %>No se puede activar: el segmento está Fuera de servicio.
        <% } else if ("capacidad".equals(error)) { %>No se puede activar: la capacidad usada superaría la total del segmento.
        <% } else if ("enUso".equals(error)) { %>No se puede eliminar la solicitud porque ya tiene un servicio asociado.
        <% } else { %>No se pudo guardar la solicitud.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Solicitudes por estado</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(cantidades, colores)%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">solicitudes</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <% for (int i = 0; i < estados.length; i++) { %>
            <div class="col-6 col-md-auto pe-md-4">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-<%=colores[i]%> me-1 small"></i><%=estados[i]%></div>
              <div class="fs-4 fw-semibold"><%=cantidades[i]%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <% } %>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Solicitudes registradas</div>
        <div class="d-flex flex-wrap align-items-center gap-2">
          <form method="get" action="<%=ctx%>/SolicitudesServlet" class="input-group input-group-sm" style="width: 260px;">
            <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
            <input type="search" name="buscar" class="form-control" placeholder="Buscar solicitud o cliente"
                   value="<%=Html.esc(request.getParameter("buscar"))%>">
          </form>
          <% if (gestiona) { %>
          <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalRegistrarSolicitud">
            <i class="bi bi-plus-lg me-1"></i>Nueva solicitud
          </button>
          <% } %>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Solicitud</th>
              <th>Estado</th>
              <th>Segmento</th>
              <th class="text-end">Capacidad</th>
              <th>Ruta</th>
              <th class="text-end">Duración</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (listaSolicitudes.isEmpty()) { %>
            <tr><td colspan="7" class="text-center text-body-secondary py-4">No se encontraron solicitudes.</td></tr>
          <% } %>
          <% for (Solicitudes s : listaSolicitudes) {
               int id = s.getIdSolicitudCapacidad();
               String nombreCliente = "Cliente " + s.getIdCliente();
               for (Cliente c : listaClientes) {
                   if (c.getIdCliente() == s.getIdCliente()) {
                       nombreCliente = c.getRazonSocial();
                   }
               }
               String color = colorSolicitud(s.getEstado());
          %>
            <tr>
              <td>
                <div class="fw-medium">Solicitud <%=id%></div>
                <div class="small text-body-secondary"><%=Html.esc(nombreCliente)%></div>
              </td>
              <td><span class="badge rounded-pill bg-<%=color%>-subtle text-<%=color%>-emphasis border border-<%=color%>-subtle"><%=s.getEstado()%></span></td>
              <td>
                <% if (s.getIdSegmento() == null || s.getIdSegmento() == 0) { %>
                  <span class="text-body-tertiary">—</span>
                <% } else { %>
                  <span class="font-monospace">SEG-<%=String.format("%03d", s.getIdSegmento())%></span>
                <% } %>
              </td>
              <td class="text-end"><%=BigDecimal.valueOf(s.getCapacidad()).stripTrailingZeros().toPlainString()%> <small class="text-body-secondary">Gbps</small></td>
              <td><%=Html.esc(s.getOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getDestino())%></td>
              <td class="text-end"><%=s.getDuracionMeses()%> <small class="text-body-secondary">meses</small></td>
              <% if (gestiona) { %>
              <td class="text-end text-nowrap">
                <button type="button" class="btn btn-sm btn-light border me-1" title="Editar"
                        data-bs-toggle="modal" data-bs-target="#editarSolicitud<%=id%>"><i class="bi bi-pencil"></i></button>
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar"
                        data-bs-toggle="modal" data-bs-target="#borrarSolicitud<%=id%>"><i class="bi bi-trash3"></i></button>
              </td>
              <% } %>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<% if (gestiona) { %>
<%-- Nuevo --%>
<div class="modal fade" id="modalRegistrarSolicitud" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Nueva solicitud</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/SolicitudesServlet?action=crear">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Cliente</label>
              <select name="idCliente" class="form-select" required>
                <option value="" selected disabled>Seleccionar cliente</option>
                <% for (Cliente c : listaClientes) { %>
                  <option value="<%=c.getIdCliente()%>"><%=Html.esc(c.getRazonSocial())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Capacidad (Gbps)</label>
              <input type="number" name="capacidad" class="form-control" min="1" step="0.01" placeholder="Ej. 120" required>
            </div>
            <div class="col-6">
              <label class="form-label">Duración (meses)</label>
              <input type="number" name="duracionMeses" class="form-control" min="1" max="120" placeholder="Ej. 12" required>
            </div>
            <div class="col-6">
              <label class="form-label">Origen</label>
              <input type="text" name="origen" class="form-control" maxlength="100" placeholder="Ej. Lima" required>
            </div>
            <div class="col-6">
              <label class="form-label">Destino</label>
              <input type="text" name="destino" class="form-control" maxlength="100" placeholder="Ej. Santiago" required>
            </div>
            <div class="col-12">
              <label class="form-label">Observaciones</label>
              <textarea name="observaciones" class="form-control" rows="2" maxlength="255" placeholder="Opcional"></textarea>
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
          <button type="submit" class="btn btn-primary">Registrar</button>
        </div>
      </form>
    </div>
  </div>
</div>

<% for (Solicitudes s : listaSolicitudes) {
     int id = s.getIdSolicitudCapacidad();
     int idSegmentoActual = s.getIdSegmento() == null ? 0 : s.getIdSegmento();
     boolean segmentoBloqueado = s.getEstado().equals("Registrado") || s.getEstado().equals("Rechazado");
%>
<%-- Editar --%>
<div class="modal fade" id="editarSolicitud<%=id%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar solicitud <%=id%></h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/SolicitudesServlet?action=actualizar">
        <input type="hidden" name="idSolicitudCapacidad" value="<%=id%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-6">
              <label class="form-label">Estado</label>
              <select name="estado" class="form-select">
                <% for (String estado : SolicitudesServlet.estadosPermitidos(s.getEstado())) { %>
                  <option value="<%=estado%>" <%=estado.equals(s.getEstado()) ? "selected" : ""%>><%=estado%></option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Cliente</label>
              <select name="idCliente" class="form-select" required>
                <% for (Cliente c : listaClientes) { %>
                  <option value="<%=c.getIdCliente()%>" <%=c.getIdCliente() == s.getIdCliente() ? "selected" : ""%>><%=Html.esc(c.getRazonSocial())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-12">
              <label class="form-label">Segmento</label>
              <% if (segmentoBloqueado) { %>
                <input type="hidden" name="idSegmento" value="<%=idSegmentoActual%>">
              <% } %>
              <select <%=segmentoBloqueado ? "disabled" : "name=\"idSegmento\""%> class="form-select">
                <option value="0">Sin asignar</option>
                <% for (Segmento seg : listaSegmentos) { %>
                  <option value="<%=seg.getIdSegmento()%>" <%=seg.getIdSegmento() == idSegmentoActual ? "selected" : ""%>>
                    SEG-<%=String.format("%03d", seg.getIdSegmento())%> · <%=Html.esc(seg.getNombreOrigen())%> ⇄ <%=Html.esc(seg.getNombreDestino())%> · <%=seg.getCapacidadReservada().stripTrailingZeros().toPlainString()%> Gbps reservados
                  </option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Capacidad (Gbps)</label>
              <input type="number" name="capacidad" class="form-control" min="1" step="0.01"
                     value="<%=BigDecimal.valueOf(s.getCapacidad()).stripTrailingZeros().toPlainString()%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Duración (meses)</label>
              <input type="number" name="duracionMeses" class="form-control" min="1" max="120" value="<%=s.getDuracionMeses()%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Origen</label>
              <input type="text" name="origen" class="form-control" maxlength="100" value="<%=Html.esc(s.getOrigen())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Destino</label>
              <input type="text" name="destino" class="form-control" maxlength="100" value="<%=Html.esc(s.getDestino())%>" required>
            </div>
            <div class="col-12">
              <label class="form-label">Observaciones</label>
              <textarea name="observaciones" class="form-control" rows="2" maxlength="255"><%=Html.esc(s.getObservaciones())%></textarea>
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

<%-- Eliminar --%>
<div class="modal fade" id="borrarSolicitud<%=id%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar solicitud</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar la <b>Solicitud <%=id%></b>?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/SolicitudesServlet?action=borrar&id=<%=id%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<% } %>
<% } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>