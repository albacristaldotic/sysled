<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    // Obtener parámetros
    String idStr = request.getParameter("id");
    
    // Validar parámetro
    if (idStr == null || idStr.isEmpty()) {
        session.setAttribute("mensaje", "ID de proveedor no especificado");
        session.setAttribute("tipoMensaje", "danger");
        response.sendRedirect("proveedores.jsp");
        return;
    }

    try {
        // Convertir ID a entero
        int id = Integer.parseInt(idStr);
        
        // Verificar si el proveedor existe primero
        PreparedStatement checkStmt = conn.prepareStatement("SELECT id FROM proveedores WHERE id = ?");
        checkStmt.setInt(1, id);
        ResultSet rs = checkStmt.executeQuery();
        
        if (!rs.next()) {
            session.setAttribute("mensaje", "El proveedor con ID " + id + " no existe");
            session.setAttribute("tipoMensaje", "warning");
        } else {
            // Eliminar proveedor
            PreparedStatement deleteStmt = conn.prepareStatement("DELETE FROM proveedores WHERE id = ?");
            deleteStmt.setInt(1, id);
            int rowsAffected = deleteStmt.executeUpdate();
            
            if (rowsAffected > 0) {
                session.setAttribute("mensaje", "Proveedor eliminado correctamente");
                session.setAttribute("tipoMensaje", "success");
            } else {
                session.setAttribute("mensaje", "No se pudo eliminar el proveedor");
                session.setAttribute("tipoMensaje", "warning");
            }
            deleteStmt.close();
        }
        
        rs.close();
        checkStmt.close();
    } catch (NumberFormatException e) {
        session.setAttribute("mensaje", "ID de proveedor inválido");
        session.setAttribute("tipoMensaje", "danger");
    } catch (SQLException e) {
        session.setAttribute("mensaje", "Error al eliminar proveedor: " + e.getMessage());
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