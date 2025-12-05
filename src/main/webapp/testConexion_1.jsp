<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
try {
    out.println("<h2>Probando conexión a PostgreSQL</h2>");
    out.println("<p>Conexión establecida: " + (conn != null && !conn.isClosed()) + "</p>");
    
    if (conn != null) {
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM categorias");
        if (rs.next()) {
            out.println("<p>Categorías en la base de datos: " + rs.getInt(1) + "</p>");
        }
        rs.close();
        st.close();
    }
} catch (Exception e) {
    out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
} finally {
    if (conn != null) try { conn.close(); } catch (Exception e) {}
}
%>