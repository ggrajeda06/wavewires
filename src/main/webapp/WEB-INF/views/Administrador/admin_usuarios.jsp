<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Usuario" %>
<%@ page import="com.oceanlink.beans.Rol" %>
<%@ page import="com.oceanlink.util.Html" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<jsp:useBean id="lista" type="java.util.ArrayList<com.oceanlink.beans.Usuario>" scope="request" />
<jsp:useBean id="listaRoles" type="java.util.ArrayList<com.oceanlink.beans.Rol>" scope="request" />
<%
  String ctx = request.getContextPath();
  String error = request.getParameter("error");
  int idYo = Seguridad.obtenerUsuario(request).getIdUsuario();


  String filtro = request.getParameter("estado");
  if (!"Activo".equals(filtro) && !"Inactivo".equals(filtro)) {
      filtro = null;   // cualquier otro valor = "Todos"
  }
  String buscar = request.getParameter("buscar");
  buscar = buscar == null ? "" : buscar.trim();

  int activos = 0;
  for (Usuario u : lista) {
      if ("Activo".equals(u.getEstado())) {
          activos++;
      }
  }
  int inactivos = lista.size() - activos;
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Usuarios</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/Administrador/sidebar.jsp">
    <jsp:param name="menu" value="Usuarios"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Usuarios</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- errores --%>
    <% if (error != null) { %>
    <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2" role="alert">
      <i class="bi bi-exclamation-circle"></i>
      <div>
        <% if ("vacio".equals(error)) { %>Completa el nombre, el correo y la contraseña.
        <% } else if ("largo".equals(error)) { %>El nombre y el correo pueden tener como máximo 100 caracteres.
        <% } else if ("correo".equals(error)) { %>El correo no es válido.
        <% } else if ("rol".equals(error)) { %>Elige un rol y un estado válidos.
        <% } else if ("clave".equals(error)) { %>Las contraseñas no coinciden. Inténtalo de nuevo.
        <% } else if ("correoRepetido".equals(error)) { %>Ya existe un usuario registrado con ese correo.
        <% } else if ("propio".equals(error)) { %>No puedes desactivar, eliminar ni cambiar el rol de tu propia cuenta.
        <% } else { %>No se pudo completar la operación.
        <% } %>
      </div>
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
    </div>
    <% } %>

    <%-- graficainical --%>
    <div class="card mb-3"><div class="card-body">
      <h2 class="h6 fw-semibold mb-3">Usuarios</h2>
      <div class="row align-items-center g-4">
        <div class="col-4 col-md-2">
          <div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{activos, inactivos}, new String[]{"primary", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=lista.size()%></span><small class="text-body-secondary">usuarios</small>
              </div>
            </div>
          </div>
        </div>
        <div class="col-8 col-md-10">
          <div class="row g-3">
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-primary me-1 small"></i>Activos</div>
              <div class="fs-4 fw-semibold"><%=activos%><span class="fs-6 fw-normal text-body-secondary">/<%=lista.size()%></span></div>
            </div>
            <div class="col-6 col-md-auto pe-md-5">
              <div class="small text-body-secondary"><i class="bi bi-circle-fill text-secondary me-1 small"></i>Inactivos</div>
              <div class="fs-4 fw-semibold"><%=inactivos%><span class="fs-6 fw-normal text-body-secondary">/<%=lista.size()%></span></div>
            </div>
          </div>
        </div>
      </div>
    </div></div>

    <div class="card"><div class="card-body">
      <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div class="fw-semibold">Usuarios registrados</div>
        <div class="d-flex flex-wrap align-items-center gap-2">
          <%-- Filtros: links normales que agregan ?estado= a la URL --%>
          <ul class="nav nav-pills small">
            <li class="nav-item"><a class="nav-link py-1 <%=filtro == null ? "active" : ""%>" href="<%=ctx%>/UsuarioServlet">Todos</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Activo".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/UsuarioServlet?estado=Activo">Activos</a></li>
            <li class="nav-item"><a class="nav-link py-1 <%="Inactivo".equals(filtro) ? "active" : ""%>" href="<%=ctx%>/UsuarioServlet?estado=Inactivo">Inactivos</a></li>
          </ul>
          <%-- Buscador: formulario GET; se busca al presionar Enter --%>
          <form method="get" action="<%=ctx%>/UsuarioServlet" class="input-group input-group-sm" style="width: 230px;">
            <% if (filtro != null) { %><input type="hidden" name="estado" value="<%=filtro%>"><% } %>
            <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
            <input type="search" name="buscar" class="form-control" placeholder="Buscar nombre o correo" value="<%=Html.esc(buscar)%>">
          </form>
          <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalRegistrarUsuario">
            <i class="bi bi-plus-lg me-1"></i>Nuevo usuario
          </button>
        </div>
      </div>

      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead>
            <tr>
              <th>Usuario</th>
              <th>Rol</th>
              <th>Estado</th>
              <th></th>
            </tr>
          </thead>
          <tbody>
          <%
            int mostrados = 0;
            for (Usuario u : lista) {
                if (filtro != null && !filtro.equals(u.getEstado())) {
                    continue;
                }
                if (!buscar.isEmpty()
                        && !u.getNombre().toLowerCase().contains(buscar.toLowerCase())
                        && !u.getCorreo().toLowerCase().contains(buscar.toLowerCase())) {
                    continue;
                }
                mostrados++;
                boolean esYo = u.getIdUsuario() == idYo;
                boolean activo = "Activo".equals(u.getEstado());
          %>
            <tr>
              <td>
                <div class="fw-medium"><%=Html.esc(u.getNombre())%>
                  <% if (esYo) { %><span class="badge text-bg-light border ms-1">Tú</span><% } %>
                </div>
                <div class="small text-body-secondary"><%=Html.esc(u.getCorreo())%></div>
              </td>
              <td><%=Html.esc(u.getNombreRol())%></td>
              <td>
                <% if (esYo) { %>
                  <span class="d-inline-flex align-items-center gap-2 opacity-50" title="No puedes desactivar tu propia cuenta">
                    <i class="bi bi-toggle-on fs-4 text-primary"></i><span>Activo</span>
                  </span>
                <% } else { %>
                  <%-- swithc estado o --%>
                  <form method="post" action="<%=ctx%>/UsuarioServlet?action=cambiarEstado" class="m-0">
                    <input type="hidden" name="idUsuario" value="<%=u.getIdUsuario()%>">
                    <button type="submit" class="btn btn-link p-0 text-decoration-none d-inline-flex align-items-center gap-2"
                            title="<%=activo ? "Desactivar" : "Activar"%>">
                      <% if (activo) { %>
                        <i class="bi bi-toggle-on fs-4 text-primary"></i><span class="text-body">Activo</span>
                      <% } else { %>
                        <i class="bi bi-toggle-off fs-4 text-secondary"></i><span class="text-body-secondary">Inactivo</span>
                      <% } %>
                    </button>
                  </form>
                <% } %>
              </td>
              <td class="text-end text-nowrap">
                <button type="button" class="btn btn-sm btn-light border me-1" title="Editar"
                        data-bs-toggle="modal" data-bs-target="#editar<%=u.getIdUsuario()%>"><i class="bi bi-pencil"></i></button>
                <button type="button" class="btn btn-sm btn-light border" title="Eliminar" <%=esYo ? "disabled" : ""%>
                        data-bs-toggle="modal" data-bs-target="#borrar<%=u.getIdUsuario()%>"><i class="bi bi-trash3"></i></button>
              </td>
            </tr>
          <% } %>
          <% if (mostrados == 0) { %>
            <tr><td colspan="4" class="text-center text-body-secondary py-4">No hay usuarios que coincidan.</td></tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </div></div>
  </main>
</div>

<%-- nuevo usuario --%>
<div class="modal fade" id="modalRegistrarUsuario" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Nuevo usuario</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/UsuarioServlet?action=crear">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Nombre</label>
              <input type="text" name="nombre" class="form-control" maxlength="100" placeholder="Nombre y apellido" required>
            </div>
            <div class="col-12">
              <label class="form-label">Correo</label>
              <input type="email" name="correo" class="form-control" maxlength="100" placeholder="usuario@oceanlink.pe" required>
            </div>
            <div class="col-6">
              <label class="form-label">Rol</label>
              <select name="idRol" class="form-select" required>
                <option value="" selected disabled>Seleccionar rol</option>
                <% for (Rol r : listaRoles) { %>
                  <option value="<%=r.getIdRoles()%>"><%=r.getRol()%></option>
                <% } %>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Estado</label>
              <select name="estado" class="form-select" required>
                <option value="Activo">Activo</option>
                <option value="Inactivo">Inactivo</option>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label">Contraseña</label>
              <input type="password" name="contrasenia" class="form-control" required>
            </div>
            <div class="col-6">
              <label class="form-label">Confirmar contraseña</label>
              <input type="password" name="confirmar" class="form-control" required>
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

<% for (Usuario u : lista) {
     boolean esYo = u.getIdUsuario() == idYo;
%>
<%-- editar usuario --%>
<div class="modal fade" id="editar<%=u.getIdUsuario()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Editar usuario</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <form method="POST" action="<%=ctx%>/UsuarioServlet?action=actualizar">
        <input type="hidden" name="idUsuario" value="<%=u.getIdUsuario()%>">
        <input type="hidden" name="estado" value="<%=u.getEstado()%>">
        <div class="modal-body">
          <div class="row g-3">
            <div class="col-12">
              <label class="form-label">Nombre</label>
              <input type="text" name="nombre" class="form-control" maxlength="100" value="<%=Html.esc(u.getNombre())%>" required>
            </div>
            <div class="col-12">
              <label class="form-label">Correo</label>
              <input type="email" name="correo" class="form-control" maxlength="100" value="<%=Html.esc(u.getCorreo())%>" required>
            </div>
            <div class="col-12">
              <label class="form-label">Rol</label>
              <% if (esYo) { %>
                <%-- tu propio rol no se cambia: se manda el actual oculto --%>
                <input type="hidden" name="idRol" value="<%=u.getIdRol()%>">
                <input type="text" class="form-control" value="<%=Html.esc(u.getNombreRol())%>" disabled>
              <% } else { %>
                <select name="idRol" class="form-select" required>
                  <% for (Rol r : listaRoles) { %>
                    <option value="<%=r.getIdRoles()%>" <%=r.getIdRoles() == u.getIdRol() ? "selected" : ""%>><%=r.getRol()%></option>
                  <% } %>
                </select>
              <% } %>
            </div>
            <div class="col-6">
              <label class="form-label">Nueva contraseña</label>
              <input type="password" name="contrasenia" class="form-control">
            </div>
            <div class="col-6">
              <label class="form-label">Confirmar contraseña</label>
              <input type="password" name="confirmar" class="form-control">
            </div>
            <div class="col-12">
              <div class="form-text">*Dejar vacío para no cambiar la contraseña.</div>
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

<%-- confirmar eliminacion --%>
<div class="modal fade" id="borrar<%=u.getIdUsuario()%>" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Eliminar usuario</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
      </div>
      <div class="modal-body">
        ¿Seguro que deseas eliminar a <b><%=Html.esc(u.getNombre())%></b>?
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
        <a href="<%=ctx%>/UsuarioServlet?action=borrar&id=<%=u.getIdUsuario()%>" class="btn btn-danger">Sí, eliminar</a>
      </div>
    </div>
  </div>
</div>
<% } %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
