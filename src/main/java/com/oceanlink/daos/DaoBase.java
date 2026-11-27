package com.oceanlink.daos;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.sql.DataSource;

public abstract class DaoBase {

    private static final String JNDI_NAME = "java:comp/env/jdbc/MyDB";
    private static final String URL_POR_DEFECTO = "jdbc:mysql://localhost:3306/db_ocealink?serverTimezone=America/Lima";
    private static final String USER_POR_DEFECTO = "oceanlink";
    private static final String PASS_POR_DEFECTO = "oceanlink123";

    private static volatile DataSource dataSource;
    private static volatile boolean jndiRevisado = false;

    public Connection getConnection() throws SQLException {
        DataSource ds = buscarDataSource();
        if (ds != null) {
            return ds.getConnection();
        }
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("No se encontro el driver de MySQL", e);
        }
        String url = leer("DB_URL", URL_POR_DEFECTO);
        String user = leer("DB_USER", USER_POR_DEFECTO);
        String pass = leer("DB_PASS", PASS_POR_DEFECTO);
        return DriverManager.getConnection(url, user, pass);
    }

    private static DataSource buscarDataSource() {
        if (!jndiRevisado) {
            synchronized (DaoBase.class) {
                if (!jndiRevisado) {
                    try {
                        dataSource = (DataSource) new InitialContext().lookup(JNDI_NAME);
                    } catch (NamingException | ClassCastException e) {
                        dataSource = null;
                    }
                    jndiRevisado = true;
                }
            }
        }
        return dataSource;
    }

    private static String leer(String clave, String porDefecto) {
        String valor = System.getProperty(clave);
        if (valor == null || valor.isBlank()) {
            valor = System.getenv(clave);
        }
        return (valor == null || valor.isBlank()) ? porDefecto : valor;
    }
}
