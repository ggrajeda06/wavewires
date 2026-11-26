package com.oceanlink.daos;

import java.sql.*;


public class ResumenDao extends DaoBase {

    private int contar(String sql) {
        try (Connection conn = this.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int contarUsuarios() {
        return contar("SELECT COUNT(*) FROM usuario");
    }

    public int contarUsuariosActivos() {
        return contar("SELECT COUNT(*) FROM usuario WHERE estado = 'Activo'");
    }

    public int contarLandings() {
        return contar("SELECT COUNT(*) FROM landingstation");
    }

    public int contarSegmentosOperativos() {
        new SegmentoDao().recalcularEstados();
        return contar("SELECT COUNT(*) FROM segmento WHERE estado = 'Operativo'");
    }


    private int contar(String sql, String valor) {
        try (Connection conn = this.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, valor);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int contarSegmentosPorEstado(String estado) {
        return contar("SELECT COUNT(*) FROM segmento WHERE estado = ?", estado);
    }

    public int contarLandingsAfectadas() {
        return contar("SELECT COUNT(*) FROM landingstation l WHERE EXISTS ("
                + "SELECT 1 FROM segmento s "
                + "WHERE (s.idOrigen = l.idLandingStation OR s.idDestino = l.idLandingStation) "
                + "AND s.estado <> 'Operativo')");
    }

    public int contarLandingsSinSegmentos() {
        return contar("SELECT COUNT(*) FROM landingstation l WHERE NOT EXISTS ("
                + "SELECT 1 FROM segmento s "
                + "WHERE s.idOrigen = l.idLandingStation OR s.idDestino = l.idLandingStation)");
    }

    public int contarIncidenciasAbiertasPorSeveridad(String severidad) {
        return contar("SELECT COUNT(*) FROM incidencia "
                + "WHERE estado NOT IN ('Servicio restaurado', 'Cerrada') AND severidad = ?", severidad);
    }

    public int contarMantenimientosPorEstado(String estado) {
        return contar("SELECT COUNT(*) FROM mantenimiento WHERE estado = ?", estado);
    }

    // solo servicios vigentes (los caducados estan en el Historial del Capacity Planner)
    public int contarServiciosVigentesPorEstado(String estado) {
        return contar("SELECT COUNT(*) FROM servicio WHERE estado = ? AND fechaCaducidad >= CURDATE()", estado);
    }
}