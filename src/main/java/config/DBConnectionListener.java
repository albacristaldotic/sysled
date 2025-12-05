package config;

import java.sql.*;
import javax.servlet.*;

public class DBConnectionListener implements ServletContextListener {

    private Connection conn;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try {
            Class.forName("org.postgresql.Driver");
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            conn = DriverManager.getConnection(url, user, password);
            sce.getServletContext().setAttribute("conn", conn);
            System.out.println("✅ Conexión a PostgreSQL establecida correctamente.");
        } catch (Exception e) {
            System.err.println("❌ Error al conectar a la base de datos: " + e.getMessage());
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        try {
            if (conn != null && !conn.isClosed()) {
                conn.close();
                System.out.println("🔒 Conexión a la base de datos cerrada.");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
