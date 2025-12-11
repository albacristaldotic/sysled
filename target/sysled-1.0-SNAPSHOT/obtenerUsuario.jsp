<%-- obtenerUsuario.jsp --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
String id = request.getParameter("id");
String resultado = "";

if (id != null && !id.isEmpty()) {
    Connection conn = null;
    try {
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";

        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        
        String sql = "SELECT id, username, rol FROM usuarios WHERE id = ?";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(id));
        ResultSet rs = pstmt.executeQuery();
        
        if (rs.next()) {
            resultado = rs.getInt("id") + "|" + 
                       rs.getString("username") + "|" + 
                       rs.getString("rol");
        } else {
            resultado = "error|Usuario no encontrado";
        }
        
        rs.close();
        pstmt.close();
    } catch (Exception e) {
        resultado = "error|" + e.getMessage();
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { }
        }
    }
} else {
    resultado = "error|ID no proporcionado";
}

out.print(resultado);
%>