<%@page import="java.sql.PreparedStatement"%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="conexion.jsp" %>
<html>
<head><title>Prueba Listar Categorías</title></head>
<body>
<h3>Listado de categorías desde BD</h3>
<table border="1" cellpadding="5" cellspacing="0">
    <thead>
        <tr><th>ID</th><th>Nombre</th><th>Código</th><th>Descripción</th></tr>
    </thead>
    <tbody>
<%
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        ps = conn.prepareStatement("SELECT * FROM categorias ORDER BY id");
        rs = ps.executeQuery();
        int filas = 0;
        while (rs.next()) {
            filas++;
%>
        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("nombre") %></td>
            <td><%= rs.getString("codigo") %></td>
            <td><%= rs.getString("descripcion") %></td>
        </tr>
<%
        }
        if (filas == 0) {
%>
        <tr><td colspan="4">No se encontraron categorías.</td></tr>
<%
        }
    } catch (Exception e) {
%>
        <tr><td colspan="4" style="color:red;">Error: <%= e.getMessage() %></td></tr>
<%
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception e) {}
        if (ps != null) try { ps.close(); } catch (Exception e) {}
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>
    </tbody>
</table>
</body>
</html>
