<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.oceanlink.beans.Cliente" %>
<%@ page import="com.oceanlink.beans.Servicio" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<jsp:useBean id="todosClientes" type="java.util.ArrayList<com.oceanlink.beans.Cliente>" scope="request" />
<jsp:useBean id="listaClientes" type="java.util.ArrayList<com.oceanlink.beans.Cliente>" scope="request" />
<jsp:useBean id="listaServicios" type="java.util.ArrayList<com.oceanlink.beans.Servicio>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");
  boolean gestiona = Seguridad.puedeGestionar(request, Seguridad.PLANIFICADOR) || Seguridad.esAdmin(request);
  SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

  // Contador
  int activos = 0;
  for (Cliente c : todosClientes) {
      if ("Activo".equals(c.getEstado())) {
          activos++;
      }
  }
  int inactivos = todosClientes.size() - activos;
  int total = todosClientes.size();
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Clientes</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="sidebar.jsp">
    <jsp:param name="menu" value="Clientes"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Clientes empresariales</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("vacio".equals(error)) { %>Completa la razón social y el correo.
        <% } else if ("largo".equals(error)) { %>La razón social y el correo pueden tener como máximo 100 caracteres.
        <% } else if ("ruc".equals(error)) { %>El RUC debe tener 11 números.
        <% } else if ("correo".equals(error)) { %>El correo no es válido.
        <% } else if ("rucRepetido".equals(error)) { %>Ya existe un cliente con ese RUC.
        <% } else if ("enUso".equals(error)) { %>No se puede eliminar el cliente porque tiene solicitudes o servicios registrados.
        <% } else { %>No se pudo completar la operación.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%-- Contador --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Clientes</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{activos, inactivos}, new String[]{"primary", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=total%></span><small class="text-body-secondary">clientes</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-primary me-1 small"></i>Activos</div>
              <div class="fs-4 fw-semibold"><%=activos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-secondary me-1 small"></i>Inactivos</div>
              <div class="fs-4 fw-semibold"><%=inactivos%><span class="fs-6 fw-normal text-body-secondary">/<%=total%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Clientes registrados</div>
        <div class="d-flex flex-wrap align-items-center gap-2">
          <form method="get" action="<%=ctx%>/ClienteServlet" class="input-group input-group-sm" style="width: 250px;">
            <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
            <input type="search" name="buscar" class="form-control" placeholder="Buscar razón social o RUC"
                   value="<%=Html.esc(request.getParameter("buscar"))%>">
          </form>
          <% if (gestiona) { %>
          <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalRegistrarCliente">
            <i class="bi bi-plus-lg me-1"></i>Nuevo cliente
          </button>
          <% } %>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Cliente</th>
              <th>Correo</th>
              <th>Servicios</th>
              <th>Cliente desde</th>
              <th>Estado</th>
              <% if (gestiona) { %><th></th><% } %>
            </tr>
          </thead>
          <tbody>
          <% if (listaClientes.isEmpty()) { %>
            <tr><td colspan="6" class="text-center text-body-secondary py-4">No se encontraron clientes.</td></tr>
          <% } %>
          <% for (Cliente c : listaClientes) {
               int servicios = 0;
               for (Servicio sv : listaServicios) {
                   if (sv.getIdCliente() == c.getIdCliente()) {
                       servicios++;
                   }
               }
          %>
            <tr>
              <td>
                <div class="fw-medium"><%=Html.esc(c.getRazonSocial())%></div>
                <div class="small text-body-secondary">RUC <%=Html.esc(c.getRuc())%></div>
              </td>
              <td class="text-body-secondary"><%=Html.esc(c.getCorreo())%></td>
              <td>
                <% if (servicios > 0) { %>
                  <button type="button" class="btn btn-sm btn-light border" data-bs-toggle="modal" data-bs-target="#modalServicios<%=c.getIdCliente()%>">
                    <%=servicios%> servicio<%=servicios != 1 ? "s" : ""%> <i class="bi bi-chevron-right small"></i>
                  </button>
                <% } else { %>
                  <span class="text-body-tertiary">—</span>
                <% } %>
              </td>
              <td class="text-body-secondary"><%=c.getFechaRegistro() != null ? sdf.format(c.getFechaRegistro()) : "—"%></td>
              <td><span class="<%=Grafico.claseEstado(c.getEstado())%>"><%=c.getEstado()%></span></td>
              <% if (gestiona) { %>
              <td class="text-end text-nowrap">
                <button type="button" class="btn btn-sm btn-light border me-1" title="Editar"
                        data-bs-toggle="modal" data-bs-target="#modalEditar<%=c.getIdCliente()%>"><i class="bi bi-pencil"></i></button>
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar"
                        data-bs-toggle="modal" data-bs-target="#modalBorrar<%=c.getIdCliente()%>"><i class="bi bi-trash3"></i></button>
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

<% for (Cliente c : listaClientes) {
     ArrayList<Servicio> serviciosDelCliente = new ArrayList<>();
     for (Servicio sv : listaServicios) {
         if (sv.getIdCliente() == c.getIdCliente()) {
             serviciosDelCliente.add(sv);
         }
     }
     if (!serviciosDelCliente.isEmpty()) {
%>
<%-- Servicios --%>
<div class="modal fade" id="modalServicios<%=c.getIdCliente()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered modal-lg">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Servicios de <%=Html.esc(c.getRazonSocial())%></h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        <table class="table align-middle mb-0">
          <thead>
            <tr>
              <th>Servicio</th>
              <th>Segmento</th>
              <th class="text-end">Capacidad</th>
              <th class="text-end">Caduca</th>
            </tr>
          </thead>
          <tbody>
          <% for (Servicio sv : serviciosDelCliente) {
               String nombreServicio = (sv.getIdentificador() != null && !sv.getIdentificador().trim().isEmpty())
                                       ? sv.getIdentificador() : "Servicio " + sv.getIdServicio();
          %>
            <tr>
              <td class="font-monospace"><%=Html.esc(nombreServicio)%></td>
              <td class="font-monospace"><%=sv.getIdSegmento() > 0 ? "SEG-" + String.format("%03d", sv.getIdSegmento()) : "—"%></td>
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

<% if (gestiona) { %>
<%-- Nuevo --%>
<div class="modal fade" id="modalRegistrarCliente" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Nuevo cliente</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/ClienteServlet?action=crear">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Razón social</label>
              <input type="text" name="razonSocial" class="form-control" maxlength="100" placeholder="Ej. Andes Telecom S.A.C." required>
            </div>
            <div class="col-6">
              <label class="form-label">RUC</label>
              <input type="text" name="ruc" class="form-control" maxlength="11" placeholder="11 números" required>
            </div>
            <div class="col-6">
              <label class="form-label">Correo</label>
              <input type="email" name="correo" class="form-control" maxlength="100" placeholder="contacto@empresa.pe" required>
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

<% for (Cliente c : listaClientes) { %>
<%-- Editar --%>
<div class="modal fade" id="modalEditar<%=c.getIdCliente()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar <%=Html.esc(c.getIdentificador())%></h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/ClienteServlet?action=actualizar">
        <input type="hidden" name="idCliente" value="<%=c.getIdCliente()%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Razón social</label>
              <input type="text" name="razonSocial" class="form-control" maxlength="100" value="<%=Html.esc(c.getRazonSocial())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">RUC</label>
              <input type="text" name="ruc" class="form-control" maxlength="11" value="<%=Html.esc(c.getRuc())%>" required>
            </div>
            <div class="col-6">
              <label class="form-label">Correo</label>
              <input type="email" name="correo" class="form-control" maxlength="100" value="<%=Html.esc(c.getCorreo())%>" required>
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
<div class="modal fade" id="modalBorrar<%=c.getIdCliente()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar cliente</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar a <b><%=Html.esc(c.getRazonSocial())%></b>?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/ClienteServlet?action=borrar&id=<%=c.getIdCliente()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<% } %>
<% } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
