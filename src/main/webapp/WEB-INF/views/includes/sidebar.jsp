<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.beans.Usuario" %>
<%@ page import="com.oceanlink.util.Seguridad" %>

<%!
  String claseLink(String texto, String menuActivo) {
      return "nav-link sidebar-link mb-1 d-flex align-items-center" + (texto.equals(menuActivo) ? " active" : "");
  }
%>
<%
  Usuario usuarioMenu = Seguridad.obtenerUsuario(request);
  boolean menuAdmin = Seguridad.tieneRol(usuarioMenu, Seguridad.ADMIN);
  boolean menuPlanner = menuAdmin || Seguridad.tieneRol(usuarioMenu, Seguridad.PLANIFICADOR);
  boolean menuNoc = menuAdmin || Seguridad.tieneRol(usuarioMenu, Seguridad.OPERADOR);
  boolean menuMant = menuAdmin || Seguridad.tieneRol(usuarioMenu, Seguridad.MANTENIMIENTO);
  boolean menuSupervisor = menuAdmin || Seguridad.tieneRol(usuarioMenu, Seguridad.SUPERVISOR);
  String ctx = request.getContextPath();
  String menu = request.getParameter("menu");
  boolean vistaNueva = menu != null;
%>
<link rel="stylesheet" href="<%= ctx %>/css/sidebar.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

<div class="col-auto sidebar-custom p-3 d-flex flex-column">

  <div class="d-flex align-items-center mb-4 px-2">
    <i class="bi bi-broadcast-pin me-2 fs-4 text-primary"></i>
    <h5 class="sidebar-title mb-0">OceanLink</h5>
  </div>
  <% if (!vistaNueva) { %>
  <jsp:include page="/WEB-INF/views/includes/identidad.jsp" />
  <% } %>

  <nav class="nav flex-column mb-auto">
    <% if (menuAdmin) { %>
    <a class="<%= claseLink("Resumen", menu) %>" href="<%= ctx %>/ResumenServlet"><i class="bi bi-grid me-2"></i>Resumen</a>
    <a class="<%= claseLink("Usuarios", menu) %>" href="<%= ctx %>/UsuarioServlet"><i class="bi bi-people me-2"></i>Usuarios</a>
    <a class="<%= claseLink("Landing Stations", menu) %>" href="<%= ctx %>/LandingStationServlet"><i class="bi bi-geo-alt me-2"></i>Landing Stations</a>
    <a class="<%= claseLink("Segmentos de Fibra", menu) %>" href="<%= ctx %>/SegmentoServlet"><i class="bi bi-bezier2 me-2"></i>Segmentos de Fibra</a>
    <% } %>

    <% if (menuPlanner) { %>
    <% if (menuAdmin) { %><div class="border-top border-secondary opacity-25 my-2"></div><% } %>
    <a class="<%= claseLink("Capacidad de red", menu) %>" href="<%= ctx %>/CapacidadServlet"><i class="bi bi-bar-chart me-2"></i>Capacidad de red</a>
    <a class="<%= claseLink("Solicitudes", menu) %>" href="<%= ctx %>/SolicitudesServlet"><i class="bi bi-inbox me-2"></i>Solicitudes</a>
    <a class="<%= claseLink("Registro de reservas", menu) %>" href="<%= ctx %>/ReservaServlet"><i class="bi bi-calendar2-check me-2"></i>Registro de reservas</a>
    <a class="<%= claseLink("Servicios", menu) %>" href="<%= ctx %>/ServicioServlet"><i class="bi bi-hdd-rack me-2"></i>Servicios</a>
    <a class="<%= claseLink("Clientes", menu) %>" href="<%= ctx %>/ClienteServlet"><i class="bi bi-briefcase me-2"></i>Clientes</a>
    <a class="<%= claseLink("Historial de segmentos", menu) %>" href="<%= ctx %>/HistorialServlet"><i class="bi bi-clock-history me-2"></i>Historial de segmentos</a>
    <% } %>

    <% if (menuNoc) { %>
    <% if (menuAdmin) { %><div class="border-top border-secondary opacity-25 my-2"></div><% } %>
    <a class="<%= claseLink("Incidencias activas", menu) %>" href="<%= ctx %>/IncidenciaServlet"><i class="bi bi-exclamation-triangle me-2"></i>Incidencias activas</a>
    <a class="<%= claseLink("Estado de la red", menu) %>" href="<%= ctx %>/IncidenciaServlet?action=estadoRed"><i class="bi bi-activity me-2"></i>Estado de la red</a>
    <a class="<%= claseLink("Restauraciones", menu) %>" href="<%= ctx %>/IncidenciaServlet?action=restauraciones"><i class="bi bi-arrow-repeat me-2"></i>Restauraciones</a>
    <a class="<%= claseLink("Historial de incidencias", menu) %>" href="<%= ctx %>/IncidenciaServlet?action=historial"><i class="bi bi-archive me-2"></i>Historial de incidencias</a>
    <% } %>

    <% if (menuMant) { %>
    <% if (menuAdmin) { %><div class="border-top border-secondary opacity-25 my-2"></div><% } %>
    <a class="<%= claseLink("Mantenimiento", menu) %>" href="<%= ctx %>/MantenimientoServlet"><i class="bi bi-tools me-2"></i>Mantenimiento</a>
    <% } %>

    <% if (menuSupervisor) { %>
    <% if (menuAdmin) { %><div class="border-top border-secondary opacity-25 my-2"></div><% } %>
    <a class="<%= claseLink("Estado general de la red", menu) %>" href="<%= ctx %>/SupervisorServlet"><i class="bi bi-globe me-2"></i>Estado general de la red</a>
    <a class="<%= claseLink("Reportes", menu) %>" href="<%= ctx %>/SupervisorServlet?action=reportes"><i class="bi bi-file-earmark-text me-2"></i>Reportes</a>
    <a class="<%= claseLink("Indicadores históricos", menu) %>" href="<%= ctx %>/SupervisorServlet?action=indicadores"><i class="bi bi-graph-up me-2"></i>Indicadores históricos</a>
    <% } %>
  </nav>

  <% if (!vistaNueva) { %>
  <div class="border-top border-secondary opacity-25 my-3"></div>
  <form action="<%= ctx %>/LogoutServlet" method="post">
    <button type="submit" class="nav-link sidebar-link sidebar-link-danger border-0 bg-transparent text-start w-100">
      <i class="bi bi-box-arrow-right me-2"></i>
      Cerrar sesión
    </button>
  </form>
  <% } %>
</div>
