<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@ include file="conexion.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <title>Test Caja Servlet</title>
</head>
<body>
    <h1>Test Directo - Cajas desde Base de Datos</h1>
    
    <%
    try {
        if (conn != null && !conn.isClosed()) {
            out.println("<p style='color:green'>✅ Conexión OK</p>");
            
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT * FROM cajas ORDER BY id");
            
            out.println("<h2>Cajas en Base de Datos:</h2>");
            out.println("<table border='1' style='width:100%'>");
            out.println("<tr><th>ID</th><th>Nombre</th><th>Estado</th><th>Saldo Inicial</th><th>Saldo Actual</th></tr>");
            
            int count = 0;
            while (rs.next()) {
                count++;
                out.println("<tr>");
                out.println("<td>" + rs.getLong("id") + "</td>");
                out.println("<td>" + rs.getString("nombre") + "</td>");
                out.println("<td>" + rs.getString("estado") + "</td>");
                out.println("<td>" + rs.getBigDecimal("saldo_inicial") + "</td>");
                out.println("<td>" + rs.getBigDecimal("saldo_actual") + "</td>");
                out.println("</tr>");
            }
            
            out.println("</table>");
            out.println("<p><strong>Total cajas encontradas: " + count + "</strong></p>");
            
            rs.close();
            stmt.close();
        } else {
            out.println("<p style='color:red'>❌ No hay conexión</p>");
        }
    } catch (Exception e) {
        out.println("<p style='color:red'>❌ Error: " + e.getMessage() + "</p>");
        e.printStackTrace();
    }
    %>
    
    <hr>
    <h2>Probar Servlet de Cajas:</h2>
    <a href="caja" style="font-size: 18px; padding: 10px; background: #007bff; color: white; text-decoration: none;">
        Ir a http://localhost:8080/sysled/caja
    </a>
</body>
</html>