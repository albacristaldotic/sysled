<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    // Obtener parámetros del formulario
    String idStr = request.getParameter("id");
    String nombre = request.getParameter("nombre");
    String ruc = request.getParameter("ruc");
    String email = request.getParameter("email");
    String telefono = request.getParameter("telefono");
    String direccion = request.getParameter("direccion");
    String rubro = request.getParameter("rubro");
    String estado = request.getParameter("estado");

    // Validaciones básicas
    if (nombre == null || nombre.trim().isEmpty() || ruc == null || ruc.trim().isEmpty()) {
        session.setAttribute("mensaje", "Nombre y RUC son campos obligatorios");
        session.setAttribute("tipoMensaje", "danger");
        response.sendRedirect("proveedor_form.jsp" + (idStr != null ? "?id=" + idStr : ""));
        return;
    }

    try {
        if (idStr == null || idStr.isEmpty()) {
            // INSERT de nuevo proveedor
            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO proveedores (nombre, ruc, email, telefono, direccion, rubro, estado) VALUES (?, ?, ?, ?, ?, ?, ?)");
            ps.setString(1, nombre.trim());
            ps.setString(2, ruc.trim());
            ps.setString(3, email != null ? email.trim() : null);
            ps.setString(4, telefono != null ? telefono.trim() : null);
            ps.setString(5, direccion != null ? direccion.trim() : null);
            ps.setString(6, rubro != null ? rubro.trim() : null);
            ps.setString(7, estado != null ? estado.trim() : "Activo");
            
            int rowsAffected = ps.executeUpdate();
            
            if (rowsAffected > 0) {
                session.setAttribute("mensaje", "Proveedor creado exitosamente");
                session.setAttribute("tipoMensaje", "success");
            } else {
                session.setAttribute("mensaje", "No se pudo crear el proveedor");
                session.setAttribute("tipoMensaje", "warning");
            }
            ps.close();
        } else {
            // UPDATE de proveedor existente
            int id = Integer.parseInt(idStr);
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE proveedores SET nombre=?, ruc=?, email=?, telefono=?, direccion=?, rubro=?, estado=? WHERE id=?");
            ps.setString(1, nombre.trim());
            ps.setString(2, ruc.trim());
            ps.setString(3, email != null ? email.trim() : null);
            ps.setString(4, telefono != null ? telefono.trim() : null);
            ps.setString(5, direccion != null ? direccion.trim() : null);
            ps.setString(6, rubro != null ? rubro.trim() : null);
            ps.setString(7, estado != null ? estado.trim() : "Activo");
            ps.setInt(8, id);
            
            int rowsAffected = ps.executeUpdate();
            
            if (rowsAffected > 0) {
                session.setAttribute("mensaje", "Proveedor actualizado exitosamente");
                session.setAttribute("tipoMensaje", "success");
            } else {
                session.setAttribute("mensaje", "No se encontró el proveedor para actualizar");
                session.setAttribute("tipoMensaje", "warning");
            }
            ps.close();
        }
    } catch (NumberFormatException e) {
        session.setAttribute("mensaje", "ID de proveedor inválido");
        session.setAttribute("tipoMensaje", "danger");
    } catch (SQLException e) {
        session.setAttribute("mensaje", "Error en la base de datos: " + e.getMessage());
        session.setAttribute("tipoMensaje", "danger");
    } finally {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                // Log error closing connection if needed
            }
        }
    }
    
    response.sendRedirect("proveedores.jsp");
%>