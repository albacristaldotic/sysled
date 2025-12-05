<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    if (idStr != null && !idStr.isEmpty()) {
        int id = Integer.parseInt(idStr);
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");
            ps = conn.prepareStatement("DELETE FROM personales WHERE id = ?");
            ps.setInt(1, id);
            ps.executeUpdate();
            response.sendRedirect("personales.jsp?deleted=1");
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error al eliminar personal: " + e.getMessage() + "</div>");
        } finally {
            if (ps != null) try { ps.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }
    } else {
        response.sendRedirect("personales.jsp");
    }
%>
