<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String nombre = request.getParameter("nombre");
    String correo = request.getParameter("correo");
    String mensaje = request.getParameter("mensaje");

    if (nombre == null || nombre.trim().isEmpty() ||
        correo == null || correo.trim().isEmpty() ||
        mensaje == null || mensaje.trim().isEmpty()) {
        out.print("Error: Todos los campos son obligatorios.");
        return;
    }

    try {
        String sql = "INSERT INTO consultas (nombre, correo, mensaje, estado, fecha) VALUES (?, ?, ?, ?, now())";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, nombre);
        ps.setString(2, correo);
        ps.setString(3, mensaje);
        ps.setString(4, "pendiente");  // Estado inicial

        ps.executeUpdate();
        ps.close();

        out.print("Consulta enviada con éxito.");
    } catch (Exception e) {
        out.print("Error: " + e.getMessage());
    }
%>
