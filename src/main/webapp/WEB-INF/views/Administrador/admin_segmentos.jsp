<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<jsp:useBean id="listaLandings" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");

  String filtro = request.getParameter("estado");
  if (!"Operativo".equals(filtro) && !"En mantenimiento".equals(filtro)
          && !"Fuera de servicio".equals(filtro) && !"Degradado".equals(filtro)) {
      filtro = null;   // "Todos"
  }
  String buscar = request.getParameter("buscar");
  buscar = buscar == null ? "" : buscar.trim();

  int operativos = 0, mantenimiento = 0, fuera = 0, degradados = 0;
  for (Segmento s : listaSegmentos) {
      if ("Operativo".equals(s.getEstado())) {
          operativos++;
      } else if ("En mantenimiento".equals(s.getEstado())) {
          mantenimiento++;
      } else if ("Fuera de servicio".equals(s.getEstado())) {
          fuera++;
      } else if ("Degradado".equals(s.getEstado())) {
          degradados++;
      }
  }
  int total = listaSegmentos.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Segmentos de fibra</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/Administrador/sidebar.jsp">
    <jsp:param name="menu" value="Segmentos de Fibra"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Segmentos de fibra</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("ruta".equals(error)) { %>El origen y el destino no pueden ser la misma landing station.
        <% } else if ("landing".equals(error)) { %>Elige una landing de origen y una de destino.
        <% } else if ("capacidad".equals(error)) { %>La capacidad total debe ser un número mayor que 0.
        <% } else if ("capacidadMenor".equals(error)) { %>La capacidad total no puede ser menor que la capacidad usada más la reservada.
        <% } else if ("enUso".equals(error)) { %>No se puede eliminar el segmento porque tiene solicitudes, servicios, incidencias o mantenimientos asociados.
        <% } else { %>No se pudo completar la operación.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Segmentos</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{operativos, mantenimiento, fuera, degradados}, new String[]{"success", "info", "danger", "warning"})%>">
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
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-info me-1 small"></i>En mantenimiento</div>
              <div class="fs-4 fw-semibold"><%=mantenimiento%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-danger me-1 small"></i>Fuera de servicio</div>
              <div class="fs-4 fw-semibold"><%=fuera%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-warning me-1 small"></i>Degradados</div>
              <div class="fs-4 fw-semibold"><%=degradados%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Segmentos registrados</div>
        <div class="d-flex flex-wrap align-items-center gap-2">
          <ul class="nav nav-pills small">
            <li class="nav-item"><a class="nav-link py-1 <%=filtro == null ? "active" : ""%>" href="<%=ctx%>/SegmentoServlet">Todos</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Operativo".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/SegmentoServlet?estado=Operativo">Operativos</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="En mantenimiento".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/SegmentoServlet?estado=En%20mantenimiento">En mantenimiento</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Fuera de servicio".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/SegmentoServlet?estado=Fuera%20de%20servicio">Fuera de servicio</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Degradado".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/SegmentoServlet?estado=Degradado">Degradados</a></li>
          </ul>
          <form method="get" action="<%=ctx%>/SegmentoServlet" class="input-group input-group-sm" style="width: 210px;">
            <% if (filtro != null) { %><input type="hidden" name="estado" value="<%=filtro%>"><% } %>
            <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
            <input type="search" name="buscar" class="form-control" placeholder="Buscar por landing" value="<%=Html.esc(buscar)%>">
          </form>
          <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalRegistrarSegmento">
            <i class="bi bi-plus-lg me-1"></i>Nuevo segmento
          </button>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Segmento</th>
              <th>Ruta</th>
              <th>Capacidad
                <span class="small fw-normal text-body-secondary ms-2 text-nowrap">
                  <i class="bi bi-square-fill text-primary small me-1"></i>usada
                  <i class="bi bi-square-fill text-info small ms-2 me-1"></i>reservada
                </span>
              </th>
              <th>Estado</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
          <%
            int mostrados = 0;
            for (Segmento s : listaSegmentos) {
                if (filtro != null && !filtro.equals(s.getEstado())) {
                    continue;
                }
                // buscador: el nombre del origen o del destino debe contener el texto
                String b = buscar.toLowerCase();
                if (!b.isEmpty()
                        && !s.getNombreOrigen().toLowerCase().contains(b)
                        && !s.getNombreDestino().toLowerCase().contains(b)) {
                    continue;
                }
                mostrados++;
                double usada = s.getCapacidadUsada().doubleValue();
                double reservada = s.getCapacidadReservada().doubleValue();
                double totalCap = s.getCapacidadTotal().doubleValue();
          %>
            <tr>
              <td class="font-monospace text-nowrap">SEG-<%=String.format("%03d", s.getIdSegmento())%></td>
              <td><%=Html.esc(s.getNombreOrigen())%> <i class="bi bi-arrow-left-right text-body-tertiary mx-1"></i> <%=Html.esc(s.getNombreDestino())%></td>
              <td style="width: 30%">
                <%-- barra apilada de Bootstrap: usada (primary) + reservada (info), en % de la capacidad total --%>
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
              <td><span class="<%=Grafico.claseEstado(s.getEstado())%>"><%=s.getEstado()%></span></td>
              <td class="text-end text-nowrap">
                <button type="button" class="btn btn-sm btn-light border me-1" title="Editar"
                        data-bs-toggle="modal" data-bs-target="#editar<%=s.getIdSegmento()%>"><i class="bi bi-pencil"></i></button>
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar"
                        data-bs-toggle="modal" data-bs-target="#borrar<%=s.getIdSegmento()%>"><i class="bi bi-trash3"></i></button>
              </td>
            </tr>
          <% } %>
          <% if (mostrados == 0) { %>
            <tr><td colspan="5" class="text-center text-body-secondary py-4">No hay segmentos que coincidan.</td></tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<div class="modal fade" id="modalRegistrarSegmento" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Nuevo segmento</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/SegmentoServlet?action=crear">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-6">
              <label class="form-label">Origen</label>
              <select name="idOrigen" class="form-select" required>
                <option value="" selected disabled>Seleccionar origen</option>
                <% for (LandingStation ls : listaLandings) { %>
                  <option value="<%=ls.getIdLandingStation()%>"><%=Html.esc(ls.getNombre())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Destino</label>
              <select name="idDestino" class="form-select" required>
                <option value="" selected disabled>Seleccionar destino</option>
                <% for (LandingStation ls : listaLandings) { %>
                  <option value="<%=ls.getIdLandingStation()%>"><%=Html.esc(ls.getNombre())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-12">
              <label class="form-label">Capacidad total (Gbps)</label>
              <input type="number" name="capacidadTotal" class="form-control" min="1" step="0.01" placeholder="Ej. 400" required>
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

<% for (Segmento s : listaSegmentos) { %>
<div class="modal fade" id="editar<%=s.getIdSegmento()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar segmento SEG-<%=String.format("%03d", s.getIdSegmento())%></h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/SegmentoServlet?action=actualizar">
        <input type="hidden" name="idSegmento" value="<%=s.getIdSegmento()%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-6">
              <label class="form-label">Origen</label>
              <select name="idOrigen" class="form-select" required>
                <% for (LandingStation ls : listaLandings) { %>
                  <option value="<%=ls.getIdLandingStation()%>" <%=ls.getIdLandingStation() == s.getIdOrigen() ? "selected" : ""%>><%=Html.esc(ls.getNombre())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Destino</label>
              <select name="idDestino" class="form-select" required>
                <% for (LandingStation ls : listaLandings) { %>
                  <option value="<%=ls.getIdLandingStation()%>" <%=ls.getIdLandingStation() == s.getIdDestino() ? "selected" : ""%>><%=Html.esc(ls.getNombre())%></option>
                <% } %>
              </select>
            </div>
            <div class="col-12">
              <label class="form-label">Capacidad total (Gbps)</label>
              <input type="number" name="capacidadTotal" class="form-control" min="1" step="0.01" value="<%=s.getCapacidadTotal().toPlainString()%>" required>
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

<div class="modal fade" id="borrar<%=s.getIdSegmento()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar segmento</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar el segmento <b>SEG-<%=String.format("%03d", s.getIdSegmento())%></b>
        (<%=Html.esc(s.getNombreOrigen())%> - <%=Html.esc(s.getNombreDestino())%>)?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/SegmentoServlet?action=borrar&id=<%=s.getIdSegmento()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<% } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
