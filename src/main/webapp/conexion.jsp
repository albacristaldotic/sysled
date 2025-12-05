<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, javax.naming.*, javax.sql.DataSource" %>
<%
    Connection conn = null;
    try {
        // Usar Connection Pool (recomendado para producción)
        Context initContext = new InitialContext();
        Context envContext = (Context) initContext.lookup("java:/comp/env");
        DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
        conn = ds.getConnection();
        
    } catch (NamingException e) {
        // Fallback a conexión directa si no hay pool configurado
        try {
            Class.forName("org.postgresql.Driver");
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            conn = DriverManager.getConnection(url, user, password);
        } catch (Exception fallbackException) {
            out.println("<p style='color:red;'>Error de conexión: " + fallbackException.getMessage() + "</p>");
        }
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    }
    
    // Guardar conexión en el contexto de aplicación
    if (conn != null) {
        application.setAttribute("conn", conn);
    }
%>