<%-- 
    Document   : usuario_save
    Created on : 10/06/2025, 04:50:06 PM
    Author     : User
--%>
<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String rol = request.getParameter("rol");
    int personal_id = Integer.parseInt(request.getParameter("personal_id"));

    Connection conn = (Connection) request.getAttribute("conn");


    try {
        if (idStr == null || idStr.isEmpty()) {
            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO usuarios (username, password, rol, personal_id) VALUES (?, ?, ?, ?)");
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, rol);
            ps.setInt(4, personal_id);
            ps.executeUpdate();
            ps.close();
        } else {
            int id = Integer.parseInt(idStr);
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE usuarios SET username = ?, password = ?, rol = ?, personal_id = ? WHERE id = ?");
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, rol);
            ps.setInt(4, personal_id);
            ps.setInt(5, id);
            ps.executeUpdate();
            ps.close();
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
        return;
    }
    response.sendRedirect("usuarios.jsp");
%>
