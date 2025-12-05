<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    String nombreCliente = request.getParameter("cliente");
    String idServicioStr = request.getParameter("servicio");

    if (nombreCliente != null && idServicioStr != null) {
        int idServicio = Integer.parseInt(idServicioStr);
        int idCliente = -1;

        // Buscar cliente por nombre
        PreparedStatement buscarCliente = conn.prepareStatement("SELECT id FROM clientes WHERE nombre = ?");
        buscarCliente.setString(1, nombreCliente);
        ResultSet rs = buscarCliente.executeQuery();

        if (rs.next()) {
            idCliente = rs.getInt("id");
        } else {
            out.print("⚠ Cliente no encontrado. Verifique el nombre.");
            return;
        }

        rs.close();
        buscarCliente.close();

        // Insertar solicitud
        PreparedStatement insertar = conn.prepareStatement(
            "INSERT INTO solicitudes_servicio (id_cliente, id_servicio, fecha, estado) VALUES (?, ?, CURRENT_DATE, 'pendiente')"
        );
        insertar.setInt(1, idCliente);
        insertar.setInt(2, idServicio);
        insertar.executeUpdate();
        insertar.close();

        out.print("✅ Solicitud registrada exitosamente.");
    } else {
        out.print("⚠ Parámetros inválidos.");
    }
%>
