<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    String idStr = request.getParameter("id");
    if (idStr != null && !idStr.isEmpty()) {
        int id = Integer.parseInt(idStr);
        try {
            String sql = "DELETE FROM ventas WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();
            response.sendRedirect("ventas.jsp");
        } catch (Exception e) {
            out.println("Error al eliminar: " + e.getMessage());
        }
    } else {
        out.println("ID no válido.");
    }
%>
