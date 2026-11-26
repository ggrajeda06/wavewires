package com.oceanlink.daos;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

// version garbiekl pc

public abstract class DaoBase {

    public Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("No se encontro el driver de MySQL", e);
        }

        String url = "jdbc:mysql://localhost:3306/db_ocealink?serverTimezone=America/Lima";
        String user = "oceanlink";
        String pass = "oceanlink123";

        return DriverManager.getConnection(url, user, pass);
    }
}