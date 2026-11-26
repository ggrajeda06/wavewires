package com.oceanlink.util;

import java.util.Locale;

public class Grafico {

    public static String colorEstado(String estado) {
        if (estado == null) {
            return "secondary";
        }
        switch (estado) {
            case "Operativo":
            case "Operativa":
            case "Funcionando":
            case "Finalizado":
                return "success";

            case "En mantenimiento":
                return "info";

            case "Fuera de servicio":
            case "Caído":
                return "danger";

            case "Degradado":
            case "Afectada":
            case "Pendiente":
                return "warning";

            case "Activo":
                return "primary";

            case "En análisis":
                return "info";

            case "Reparación programada":
            case "En reparación":
                return "primary";

            case "Servicio restaurado":
                return "success";

            case "Cerrada":
                return "dark";

            default:
                return "secondary";
        }
    }

    public static String claseEstado(String estado) {
        String c = colorEstado(estado);
        return "badge rounded-pill bg-" + c + "-subtle text-" + c + "-emphasis border border-" + c + "-subtle";
    }
    public static String claseSeveridad(String severidad) {
        if ("Crítica".equals(severidad)) {
            return "badge text-bg-danger";
        }
        String c = "secondary";
        if ("Alta".equals(severidad)) {
            c = "danger";
        } else if ("Media".equals(severidad)) {
            c = "warning";
        }
        return "badge bg-" + c + "-subtle text-" + c + "-emphasis border border-" + c + "-subtle";
    }
    public static String anillo(int[] valores, String[] colores) {
        int total = 0;
        for (int v : valores) {
            total += v;
        }
        if (total == 0) {
            return "var(--bs-secondary-bg)";   // sin datos: anillo gris
        }

        StringBuilder fondo = new StringBuilder("conic-gradient(");
        double inicio = 0;
        boolean primero = true;
        for (int i = 0; i < valores.length; i++) {
            if (valores[i] == 0) {
                continue;
            }
            double fin = inicio + valores[i] * 100.0 / total;
            if (!primero) {
                fondo.append(", ");
            }
            fondo.append("var(--bs-").append(colores[i]).append(") ")
                    .append(String.format(Locale.US, "%.1f%% %.1f%%", inicio, fin));
            inicio = fin;
            primero = false;
        }
        return fondo.append(")").toString();
    }

    public static double porcentaje(double parte, double total) {
        if (total <= 0) {
            return 0;
        }
        return Math.min(100, parte * 100.0 / total);
    }
}