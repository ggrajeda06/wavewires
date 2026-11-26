<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.oceanlink.util.Grafico" %>
<%
  // si se entra directo al JSP no hay datos: se manda al servlet que los trae
  if (request.getAttribute("totalUsuarios") == null) {
      response.sendRedirect(request.getContextPath() + "/ResumenServlet");
      return;
  }
  String ctx = request.getContextPath();

  // Cada numero lo manda ResumenServlet (un SELECT COUNT por numero)
  int totalUsuarios = (Integer) request.getAttribute("totalUsuarios");
  int usuariosActivos = (Integer) request.getAttribute("usuariosActivos");
  int usuariosInactivos = totalUsuarios - usuariosActivos;

  int segOperativos = (Integer) request.getAttribute("segOperativos");
  int segMantenimiento = (Integer) request.getAttribute("segMantenimiento");
  int segFuera = (Integer) request.getAttribute("segFuera");
  int segDegradados = (Integer) request.getAttribute("segDegradados");
  int totalSegmentos = segOperativos + segMantenimiento + segFuera + segDegradados;

  int totalLandings = (Integer) request.getAttribute("totalLandings");
  int landingsAfectadas = (Integer) request.getAttribute("landingsAfectadas");
  int landingsSinSegmentos = (Integer) request.getAttribute("landingsSinSegmentos");
  int landingsOperativas = totalLandings - landingsAfectadas - landingsSinSegmentos;

  int incCritica = (Integer) request.getAttribute("incCritica");
  int incAlta = (Integer) request.getAttribute("incAlta");
  int incMedia = (Integer) request.getAttribute("incMedia");
  int incBaja = (Integer) request.getAttribute("incBaja");
  int totalIncidencias = incCritica + incAlta + incMedia + incBaja;

  int mantPendientes = (Integer) request.getAttribute("mantPendientes");
  int mantActivos = (Integer) request.getAttribute("mantActivos");
  int mantFinalizados = (Integer) request.getAttribute("mantFinalizados");
  int totalMantenimientos = mantPendientes + mantActivos + mantFinalizados;

  int servFuncionando = (Integer) request.getAttribute("servFuncionando");
  int servCaidos = (Integer) request.getAttribute("servCaidos");
  int totalServicios = servFuncionando + servCaidos;
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>OceanLink - Resumen</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
  <link rel="stylesheet" href="<%=ctx%>/css/oceanlink.css">
</head>
<body>
<div class="row g-0">
  <jsp:include page="/WEB-INF/views/Administrador/sidebar.jsp">
    <jsp:param name="menu" value="Resumen"/>
  </jsp:include>
  <main class="col p-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3 fw-bold mb-0">Resumen</h1>
      <jsp:include page="/WEB-INF/views/includes/usuario_menu.jsp"/>
    </div>

    <%-- Cada tarjeta: un anillo (el JSP calcula los cortes con Grafico.anillo) y debajo cada parte como fraccion --%>
    <div class="row g-3">

      <%-- Usuarios --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Usuarios</h2>
            <a href="<%=ctx%>/UsuarioServlet" class="small text-decoration-none">Ver usuarios <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{usuariosActivos, usuariosInactivos}, new String[]{"primary", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalUsuarios%></span><small class="text-body-secondary">usuarios</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-primary me-2 small"></i>Activos</span><span><b><%=usuariosActivos%></b><span class="text-body-secondary">/<%=totalUsuarios%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-secondary me-2 small"></i>Inactivos</span><span><b><%=usuariosInactivos%></b><span class="text-body-secondary">/<%=totalUsuarios%></span></span></li>
          </ul>
        </div></div>
      </div>

      <%-- Segmentos --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Segmentos</h2>
            <a href="<%=ctx%>/SegmentoServlet" class="small text-decoration-none">Ver segmentos <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{segOperativos, segMantenimiento, segFuera, segDegradados}, new String[]{"success", "info", "danger", "warning"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalSegmentos%></span><small class="text-body-secondary">segmentos</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-success me-2 small"></i>Operativos</span><span><b><%=segOperativos%></b><span class="text-body-secondary">/<%=totalSegmentos%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-info me-2 small"></i>En mantenimiento</span><span><b><%=segMantenimiento%></b><span class="text-body-secondary">/<%=totalSegmentos%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-danger me-2 small"></i>Fuera de servicio</span><span><b><%=segFuera%></b><span class="text-body-secondary">/<%=totalSegmentos%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-warning me-2 small"></i>Degradados</span><span><b><%=segDegradados%></b><span class="text-body-secondary">/<%=totalSegmentos%></span></span></li>
          </ul>
        </div></div>
      </div>

      <%-- Landing stations --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Landing stations</h2>
            <a href="<%=ctx%>/LandingStationServlet" class="small text-decoration-none">Ver landings <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{landingsOperativas, landingsAfectadas, landingsSinSegmentos}, new String[]{"success", "warning", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalLandings%></span><small class="text-body-secondary">landings</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-success me-2 small"></i>Operativas</span><span><b><%=landingsOperativas%></b><span class="text-body-secondary">/<%=totalLandings%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-warning me-2 small"></i>Afectadas</span><span><b><%=landingsAfectadas%></b><span class="text-body-secondary">/<%=totalLandings%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-secondary me-2 small"></i>Sin segmentos</span><span><b><%=landingsSinSegmentos%></b><span class="text-body-secondary">/<%=totalLandings%></span></span></li>
          </ul>
        </div></div>
      </div>

      <%-- Incidencias abiertas por severidad --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Incidencias abiertas</h2>
            <a href="<%=ctx%>/IncidenciaServlet" class="small text-decoration-none">Ver todas <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{incCritica, incAlta, incMedia, incBaja}, new String[]{"danger", "danger-border-subtle", "warning", "secondary"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalIncidencias%></span><small class="text-body-secondary">abiertas</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-danger me-2 small"></i>Crítica</span><span><b><%=incCritica%></b><span class="text-body-secondary">/<%=totalIncidencias%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-danger opacity-50 me-2 small"></i>Alta</span><span><b><%=incAlta%></b><span class="text-body-secondary">/<%=totalIncidencias%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-warning me-2 small"></i>Media</span><span><b><%=incMedia%></b><span class="text-body-secondary">/<%=totalIncidencias%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-secondary me-2 small"></i>Baja</span><span><b><%=incBaja%></b><span class="text-body-secondary">/<%=totalIncidencias%></span></span></li>
          </ul>
        </div></div>
      </div>

      <%-- Mantenimientos --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Mantenimientos</h2>
            <a href="<%=ctx%>/MantenimientoServlet" class="small text-decoration-none">Ver todos <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{mantPendientes, mantActivos, mantFinalizados}, new String[]{"warning", "primary", "success"})%>">
                 <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalMantenimientos%></span><small class="text-body-secondary">mantenimientos</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
               <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-warning me-2 small"></i>Pendientes</span><span><b><%=mantPendientes%></b><span class="text-body-secondary">/<%=totalMantenimientos%></span></span></li>            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-primary me-2 small"></i>Activos</span><span><b><%=mantActivos%></b><span class="text-body-secondary">/<%=totalMantenimientos%></span></span></li>
<li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-success me-2 small"></i>Finalizados</span><span><b><%=mantFinalizados%></b><span class="text-body-secondary">/<%=totalMantenimientos%></span></span></li>          </ul>
        </div></div>
      </div>

      <%-- Servicios vigentes --%>
      <div class="col-lg-4">
        <div class="card h-100"><div class="card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h6 fw-semibold mb-0">Servicios</h2>
            <a href="<%=ctx%>/ServicioServlet" class="small text-decoration-none">Ver servicios <i class="bi bi-arrow-right"></i></a>
          </div>
          <div class="w-50 mx-auto"><div class="ratio ratio-1x1">
            <div class="rounded-circle d-flex align-items-center justify-content-center"
                 style="background: <%=Grafico.anillo(new int[]{servFuncionando, servCaidos}, new String[]{"success", "danger"})%>">
              <div class="bg-white rounded-circle w-75 h-75 d-flex flex-column align-items-center justify-content-center">
                <span class="fs-2 fw-semibold lh-1"><%=totalServicios%></span><small class="text-body-secondary">servicios</small>
              </div>
            </div>
          </div></div>
          <ul class="list-unstyled small mb-0 mt-3">
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-success me-2 small"></i>Funcionando</span><span><b><%=servFuncionando%></b><span class="text-body-secondary">/<%=totalServicios%></span></span></li>
            <li class="d-flex justify-content-between py-1"><span><i class="bi bi-circle-fill text-danger me-2 small"></i>Caídos</span><span><b><%=servCaidos%></b><span class="text-body-secondary">/<%=totalServicios%></span></span></li>
          </ul>
        </div></div>
      </div>

    </div>
  </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
