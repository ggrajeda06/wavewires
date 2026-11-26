<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Usuario" %>
<%@ page import="com.oceanlink.util.Seguridad" %>
<%@ page import="com.oceanlink.util.Html" %>
<%--
  Menu del usuario en la esquina superior derecha: nombre, rol y cerrar sesion.
  Es un "dropdown" de Bootstrap: lo abre el JavaScript de Bootstrap (bootstrap.bundle), no hay JS propio.
--%>
<%
  Usuario usuarioArriba = Seguridad.obtenerUsuario(request);
%>
<div class="dropdown">
  <button class="btn btn-light border rounded-circle" type="button" data-bs-toggle="dropdown" aria-expanded="false" aria-label="Mi cuenta">
    <i class="bi bi-person fs-5"></i>
  </button>
  <ul class="dropdown-menu dropdown-menu-end shadow-sm">
    <% if (usuarioArriba != null) { %>
    <li class="px-3 py-2">
      <div class="fw-semibold"><%= Html.esc(usuarioArriba.getNombre()) %></div>
      <div class="small text-body-secondary"><%= Html.esc(usuarioArriba.getNombreRol()) %></div>
    </li>
    <li><hr class="dropdown-divider"></li>
    <% } %>
    <li>
      <form action="<%= request.getContextPath() %>/LogoutServlet" method="post" class="m-0">
        <button type="submit" class="dropdown-item text-danger"><i class="bi bi-box-arrow-right me-2"></i>Cerrar sesión</button>
      </form>
    </li>
  </ul>
</div>
