<%-- 
    Document   : eliminar_usuario
    Created on : 10/06/2025, 04:07:43 PM
    Author     : User
--%>
<%@ page import="java.sql.*, java.net.URLEncoder" %>
<%@ include file="conexion.jsp" %>

<%
// Verificar permisos (opcional pero recomendado)
if(session.getAttribute("userRole") == null || !session.getAttribute("userRole").equals("admin")) {
    response.sendRedirect("acceso_denegado.jsp");
    return;
}

try {
    // 1. Obtener y validar parámetro ID
    int id = 0;
    try {
        id = Integer.parseInt(request.getParameter("id"));
    } catch(NumberFormatException e) {
        throw new Exception("ID de usuario inválido");
    }
    
    // 2. Validación adicional
    if(id <= 0) {
        throw new Exception("El ID debe ser un número positivo");
    }
    
    // 3. Verificar que no sea el último administrador
    boolean isLastAdmin = false;
    try (PreparedStatement checkStmt = conn.prepareStatement(
            "SELECT COUNT(*) FROM usuarios WHERE rol = 'admin' AND id = ?")) {
        checkStmt.setInt(1, id);
        ResultSet rs = checkStmt.executeQuery();
        if(rs.next() && rs.getInt(1) > 0) {
            try (PreparedStatement countStmt = conn.prepareStatement(
                    "SELECT COUNT(*) FROM usuarios WHERE rol = 'admin'")) {
                ResultSet countRs = countStmt.executeQuery();
                if(countRs.next() && countRs.getInt(1) <= 1) {
                    isLastAdmin = true;
                }
            }
        }
    }
    
    if(isLastAdmin) {
        throw new Exception("No se puede eliminar el único administrador del sistema");
    }
    
    // 4. Eliminar usuario usando PreparedStatement (seguro contra SQL injection)
    try (PreparedStatement ps = conn.prepareStatement(
            "DELETE FROM usuarios WHERE id = ?")) {
        ps.setInt(1, id);
        int affectedRows = ps.executeUpdate();
        
        if(affectedRows == 0) {
            throw new Exception("No se encontró el usuario con ID: " + id);
        }
    }
    
    // 5. Redireccionar con mensaje de éxito
    response.sendRedirect("usuarios.jsp?success=Usuario+eliminado+correctamente");
    
} catch(Exception e) {
    // 6. Manejo de errores con registro y redirección
    String errorMsg = "Error al eliminar usuario: " + e.getMessage();
    System.err.println("ERROR [eliminar_usuario.jsp]: " + errorMsg);
    response.sendRedirect("usuarios.jsp?error=" + URLEncoder.encode(errorMsg, "UTF-8"));
}
%>