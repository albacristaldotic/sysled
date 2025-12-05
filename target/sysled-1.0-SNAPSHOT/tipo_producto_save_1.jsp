<%-- 
    Document   : tipo_producto_save
    Created on : 09/06/2025, 10:17:09 PM
    Author     : User
--%>

<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    String nombre = request.getParameter("nombre");

    Connection conn = (Connection) request.getAttribute("conn");


    try {
        if (idStr == null || idStr.isEmpty()) {
            PreparedStatement ps = conn.prepareStatement("INSERT INTO tipos_productos (nombre) VALUES (?)");
            ps.setString(1, nombre);
            ps.executeUpdate();
            ps.close();
        } else {
            int id = Integer.parseInt(idStr);
            PreparedStatement ps = conn.prepareStatement("UPDATE tipos_productos SET nombre = ? WHERE id = ?");
            ps.setString(1, nombre);
            ps.setInt(2, id);
            ps.executeUpdate();
            ps.close();
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
        return;
    }
    response.sendRedirect("tipos_productos.jsp");
%>

