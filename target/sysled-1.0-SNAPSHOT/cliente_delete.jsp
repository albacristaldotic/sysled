<%-- 
    Document   : cliente_delete
    Created on : 03/06/2025, 07:10:26 PM
    Author     : User
--%>

<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.isEmpty()) {
        response.sendRedirect("clientes.jsp");
        return;
    }

    int id = Integer.parseInt(idStr);
    Connection conn = (Connection) request.getAttribute("conn");


    try {
        PreparedStatement ps = conn.prepareStatement("DELETE FROM clientes WHERE id = ?");
        ps.setInt(1, id);
        ps.executeUpdate();
        ps.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
        return;
    }
    response.sendRedirect("clientes.jsp");
%>

