package com.sysled.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConfig {
    
    // ⚠️ IMPORTANTE: CAMBIA ESTOS DATOS POR LOS TUYOS
    private static final String URL = "jdbc:postgresql://localhost:5432/sysled";
    private static final String USER = "postgres";
    private static final String PASSWORD = "123"; // tu contraseña real
    
    static {
        try {
            // Registrar el driver de PostgreSQL
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Error cargando driver PostgreSQL", e);
        }
    }
    
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static Object getDataSource() {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }
}