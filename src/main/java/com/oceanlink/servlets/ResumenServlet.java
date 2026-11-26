package com.oceanlink.servlets;

import com.oceanlink.daos.ResumenDao;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import com.oceanlink.util.Seguridad;

@WebServlet(name = "ResumenServlet", value = "/ResumenServlet")
public class ResumenServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!Seguridad.permitir(
                request,
                response,
                Seguridad.ADMIN)) {
            return;
        }

        ResumenDao resumenDao = new ResumenDao();


        request.setAttribute("totalUsuarios", resumenDao.contarUsuarios());
        request.setAttribute("usuariosActivos", resumenDao.contarUsuariosActivos());

        request.setAttribute("segOperativos", resumenDao.contarSegmentosOperativos());
        request.setAttribute("segMantenimiento", resumenDao.contarSegmentosPorEstado("En mantenimiento"));
        request.setAttribute("segFuera", resumenDao.contarSegmentosPorEstado("Fuera de servicio"));
        request.setAttribute("segDegradados", resumenDao.contarSegmentosPorEstado("Degradado"));

        request.setAttribute("totalLandings", resumenDao.contarLandings());
        request.setAttribute("landingsAfectadas", resumenDao.contarLandingsAfectadas());
        request.setAttribute("landingsSinSegmentos", resumenDao.contarLandingsSinSegmentos());

        request.setAttribute("incCritica", resumenDao.contarIncidenciasAbiertasPorSeveridad("Crítica"));
        request.setAttribute("incAlta", resumenDao.contarIncidenciasAbiertasPorSeveridad("Alta"));
        request.setAttribute("incMedia", resumenDao.contarIncidenciasAbiertasPorSeveridad("Media"));
        request.setAttribute("incBaja", resumenDao.contarIncidenciasAbiertasPorSeveridad("Baja"));

        request.setAttribute("mantPendientes", resumenDao.contarMantenimientosPorEstado("Pendiente"));
        request.setAttribute("mantActivos", resumenDao.contarMantenimientosPorEstado("Activo"));
        request.setAttribute("mantFinalizados", resumenDao.contarMantenimientosPorEstado("Finalizado"));

        request.setAttribute("servFuncionando", resumenDao.contarServiciosVigentesPorEstado("Funcionando"));
        request.setAttribute("servCaidos", resumenDao.contarServiciosVigentesPorEstado("Caído"));

        RequestDispatcher view = request.getRequestDispatcher("/WEB-INF/views/Administrador/admin_resumen.jsp");
        view.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!Seguridad.permitir(
                request,
                response,
                Seguridad.ADMIN)) {
            return;
        }
        doGet(request, response);
    }
}