<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.LandingStation" %>
<%@ page import="com.oceanlink.beans.Segmento" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="java.util.ArrayList" %>
<jsp:useBean id="lista" type="java.util.ArrayList<com.oceanlink.beans.LandingStation>" scope="request" />
<jsp:useBean id="listaSegmentos" type="java.util.ArrayList<com.oceanlink.beans.Segmento>" scope="request" />
<%!

  String estadoLanding(int idLanding, ArrayList<Segmento> segmentos) {
      int cantidad = 0;
      boolean afectada = false;
      for (Segmento s : segmentos) {
          if (s.getIdOrigen() == idLanding || s.getIdDestino() == idLanding) {
              cantidad++;
              if (!"Operativo".equals(s.getEstado())) {
                  afectada = true;
              }
          }
      }
      if (cantidad == 0) {
          return "Sin segmentos";
      }
      return afectada ? "Afectada" : "Operativa";
  }

  int contarSegmentos(int idLanding, ArrayList<Segmento> segmentos) {
      int cantidad = 0;
      for (Segmento s : segmentos) {
          if (s.getIdOrigen() == idLanding || s.getIdDestino() == idLanding) {
              cantidad++;
          }
      }
      return cantidad;
  }
%>
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");

  String filtro = request.getParameter("estado");
  if (!"Operativa".equals(filtro) && !"Afectada".equals(filtro) && !"Sin segmentos".equals(filtro)) {
      filtro = null;   // "Todas"
  }
  String buscar = request.getParameter("buscar");
  buscar = buscar == null ? "" : buscar.trim();


  int operativas = 0, afectadas = 0, sinSegmentos = 0;
  for (LandingStation ls : lista) {
      String estado = estadoLanding(ls.getIdLandingStation(), listaSegmentos);
      if (estado.equals("Operativa")) {
          operativas++;
      } else if (estado.equals("Afectada")) {
          afectadas++;
      } else {
          sinSegmentos++;
      }
  }
  int total = lista.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Landing stations</title>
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
      <h1 class="h3 fw-bold mb-0">Landing stations</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("vacio".equals(error)) { %>Completa el nombre, el país y la ciudad.
        <% } else if ("largo".equals(error)) { %>Cada campo puede tener como máximo 100 caracteres.
        <% } else if ("nombreRepetido".equals(error)) { %>Ya existe una landing station con ese nombre.
        <% } else if ("noBorrado".equals(error)) { %>No se puede eliminar la landing station porque tiene segmentos o mantenimientos asociados.
        <% } else { %>No se pudo completar la operación.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%--  --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Landing stations</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{operativas, afectadas, sinSegmentos}, new String[]{"success", "warning", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">landings</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-success me-1 small"></i>Operativas</div>
              <div class="fs-4 fw-semibold"><%=operativas%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-warning me-1 small"></i>Afectadas</div>
              <div class="fs-4 fw-semibold"><%=afectadas%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-secondary me-1 small"></i>Sin segmentos</div>
              <div class="fs-4 fw-semibold"><%=sinSegmentos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Landing stations registradas</div>
        <div class="d-flex flex-wrap align-items-center gap-2">
          <ul class="nav nav-pills small">
            <li class="nav-item"><a class="nav-link py-1 <%=filtro == null ? "active" : ""%>" href="<%=ctx%>/LandingStationServlet">Todas</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Operativa".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/LandingStationServlet?estado=Operativa">Operativas</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Afectada".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/LandingStationServlet?estado=Afectada">Afectadas</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Sin segmentos".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/LandingStationServlet?estado=Sin%20segmentos">Sin segmentos</a></li>
          </ul>
          <form method="get" action="<%=ctx%>/LandingStationServlet" class="input-group input-group-sm" style="width: 230px;">
            <% if (filtro != null) { %><input type="hidden" name="estado" value="<%=filtro%>"><% } %>
            <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
            <input type="search" name="buscar" class="form-control" placeholder="Buscar nombre o país" value="<%=Html.esc(buscar)%>">
          </form>
          <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalNuevaLanding">
            <i class="bi bi-plus-lg me-1"></i>Nueva landing
          </button>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <colgroup><col style="width: 35%"><col style="width: 22%"><col><col style="width: 12%"></colgroup>
          <thead>
            <tr>
              <th>Landing station</th>
              <th>Segmentos</th>
              <th>Estado</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
          <%
            int mostradas = 0;
            for (LandingStation ls : lista) {
                int id = ls.getIdLandingStation();
                String estado = estadoLanding(id, listaSegmentos);
                if (filtro != null && !filtro.equals(estado)) {
                    continue;
                }
                String b = buscar.toLowerCase();
                if (!b.isEmpty()
                        && !ls.getNombre().toLowerCase().contains(b)
                        && !ls.getPais().toLowerCase().contains(b)
                        && !ls.getCiudad().toLowerCase().contains(b)) {
                    continue;
                }
                mostradas++;
                int segmentos = contarSegmentos(id, listaSegmentos);
          %>
            <tr>
              <td>
                <div class="fw-medium"><%=Html.esc(ls.getNombre())%></div>
                <div class="small text-body-secondary"><%=Html.esc(ls.getCiudad())%>, <%=Html.esc(ls.getPais())%></div>
              </td>
              <td>
                <% if (segmentos > 0) { %>
                  <a href="<%=ctx%>/LandingStationServlet?action=verSegmentos&id=<%=id%>" class="btn btn-sm btn-light border">
                    <%=segmentos%> segmento<%=segmentos != 1 ? "s" : ""%> <i class="bi bi-chevron-right small"></i>
                  </a>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <td><span class="<%=Grafico.claseEstado(estado)%>"><%=estado%></span></td>
              <td class="text-end text-nowrap">
                <button type="button" class="btn btn-sm btn-light border me-1" title="Editar"
                        data-bs-toggle="modal" data-bs-target="#editar<%=id%>"><i class="bi bi-pencil"></i></button>
                <%-- con segmentos no se puede borrar (el servlet tambien lo revisa) --%>
                <button type="button" class="btn btn-sm btn-light border" <%=segmentos > 0 ? "disabled" : ""%>
                        title="<%=segmentos > 0 ? "Tiene segmentos: no se puede eliminar" : "Eliminar"%>"
                        data-bs-toggle="modal" data-bs-target="#borrar<%=id%>"><i class="bi bi-trash3"></i></button>
              </td>
            </tr>
          <% } %>
          <% if (mostradas == 0) { %>
            <tr><td colspan="4" class="text-center text-body-secondary py-4">No hay landing stations que coincidan.</td></tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<%-- nueva  --%>
<div class="modal fade" id="modalNuevaLanding" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Nueva landing station</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/LandingStationServlet?action=crear">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Nombre</label>
              <input type="text" name="nombre" class="form-control" maxlength="100" placeholder="Ej. Lurín CLS" required>
            </div>
            <div class="col-6">
              <label class="form-label">País</label>
              <input type="text" name="pais" class="form-control" maxlength="100" placeholder="Ej. Perú" required>
            </div>
            <div class="col-6">
              <label class="form-label">Ciudad</label>
              <input type="text" name="ciudad" class="form-control" maxlength="100" placeholder="Ej. Lima" required>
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

<% for (LandingStation ls : lista) { %>
<%-- editar  --%>
<div class="modal fade" id="editar<%=ls.getIdLandingStation()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar landing station</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/LandingStationServlet?action=actualizar">
        <input type="hidden" name="id" value="<%=ls.getIdLandingStation()%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Nombre</label>
              <input type="text" name="nombre" class="form-control" maxlength="100" value="<%=Html.esc(ls.getNombre())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">País</label>
              <input type="text" name="pais" class="form-control" maxlength="100" value="<%=Html.esc(ls.getPais())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Ciudad</label>
              <input type="text" name="ciudad" class="form-control" maxlength="100" value="<%=Html.esc(ls.getCiudad())%>" required>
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

<%-- elinminar confirmar --%>
<div class="modal fade" id="borrar<%=ls.getIdLandingStation()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar landing station</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar <b><%=Html.esc(ls.getNombre())%></b>?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/LandingStationServlet?action=borrar&id=<%=ls.getIdLandingStation()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<% } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
