<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    String nombre = request.getParameter("nombre");
    String documento = request.getParameter("documento");
    String email = request.getParameter("email");
    String telefono = request.getParameter("telefono");
    String rol = request.getParameter("rol");

    Connection conn = null;
    PreparedStatement ps = null;

    try {
        conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/cas_led_abm", "postgres", "123");

        if (idStr == null || idStr.isEmpty()) {
            // Insertar nuevo personal
            String sql = "INSERT INTO personales (nombre, documento, email, telefono, rol) VALUES (?, ?, ?, ?, ?)";
            ps = conn.prepareStatement(sql);
            ps.setString(1, nombre);
            ps.setString(2, documento);
            ps.setString(3, email);
            ps.setString(4, telefono);
            ps.setString(5, rol);
            ps.executeUpdate();
        } else {
            // Actualizar personal existente
            int id = Integer.parseInt(idStr);
            String sql = "UPDATE personales SET nombre = ?, documento = ?, email = ?, telefono = ?, rol = ? WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, nombre);
            ps.setString(2, documento);
            ps.setString(3, email);
            ps.setString(4, telefono);
            ps.setString(5, rol);
            ps.setInt(6, id);
            ps.executeUpdate();
        }

        response.sendRedirect("personales.jsp?success=1");
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error al guardar personal: " + e.getMessage() + "</div>");
    } finally {
        if (ps != null) try { ps.close(); } catch (Exception e) {}
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>
