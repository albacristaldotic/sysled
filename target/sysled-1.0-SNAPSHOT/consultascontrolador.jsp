<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    String accion = request.getParameter("accion");
    String id = request.getParameter("id");

    if (accion == null || id == null) {
        response.sendRedirect("consultas.jsp");
        return;
    }

    try {
        PreparedStatement ps;

        if ("verificar".equals(accion)) {
            ps = conn.prepareStatement("UPDATE consultas SET estado = 'verificada' WHERE id = ?");
            ps.setInt(1, Integer.parseInt(id));
            ps.executeUpdate();
            ps.close();

        } else if ("eliminar".equals(accion)) {
            ps = conn.prepareStatement("DELETE FROM consultas WHERE id = ?");
            ps.setInt(1, Integer.parseInt(id));
            ps.executeUpdate();
            ps.close();
        }

        response.sendRedirect("consultas.jsp");

    } catch (Exception e) {
        out.print("Error: " + e.getMessage());
    }
%>
