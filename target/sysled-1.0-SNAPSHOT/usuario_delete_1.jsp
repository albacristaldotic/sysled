<%-- 
    Document   : usuario_delete
    Created on : 10/06/2025, 04:50:41 PM
    Author     : User
--%>

<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.isEmpty()) {
        response.sendRedirect("usuarios.jsp");
        return;
    }

    int id = Integer.parseInt(idStr);
    Connection conn = (Connection) request.getAttribute("conn");


    try {
        PreparedStatement ps = conn.prepareStatement("DELETE FROM usuarios WHERE id = ?");
        ps.setInt(1, id);
        ps.executeUpdate();
        ps.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
        return;
    }
    response.sendRedirect("usuarios.jsp");
%>

