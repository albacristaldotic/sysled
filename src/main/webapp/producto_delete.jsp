<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
// Configuración de respuesta
response.setContentType("text/html;charset=UTF-8");

// Manejo de mensajes
String mensaje = "";
String tipoMensaje = "success";

try {
    // 1. Obtener y validar el ID del producto
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.trim().isEmpty()) {
        throw new Exception("No se proporcionó ID de producto");
    }
    
    int id = Integer.parseInt(idParam);
    
    // 2. Verificar si el producto existe
    boolean productoExiste = false;
    try (PreparedStatement psCheck = conn.prepareStatement("SELECT id FROM productos WHERE id = ?")) {
        psCheck.setInt(1, id);
        try (ResultSet rs = psCheck.executeQuery()) {
            productoExiste = rs.next();
        }
    }
    
    if (!productoExiste) {
        tipoMensaje = "warning";
        mensaje = "El producto no existe o ya fue eliminado";
    } else {
        // 3. Eliminar el producto
        try (PreparedStatement psDelete = conn.prepareStatement("DELETE FROM productos WHERE id = ?")) {
            psDelete.setInt(1, id);
            int filasEliminadas = psDelete.executeUpdate();
            
            if (filasEliminadas > 0) {
                conn.commit();
                mensaje = "Producto eliminado correctamente";
            } else {
                tipoMensaje = "warning";
                mensaje = "No se pudo eliminar el producto";
            }
        }
    }
} catch (NumberFormatException e) {
    tipoMensaje = "danger";
    mensaje = "ID de producto inválido: debe ser un número";
} catch (SQLException e) {
    try { conn.rollback(); } catch (SQLException ex) {}
    tipoMensaje = "danger";
    mensaje = "Error de base de datos: " + e.getMessage();
    e.printStackTrace();
} catch (Exception e) {
    try { conn.rollback(); } catch (SQLException ex) {}
    tipoMensaje = "danger";
    mensaje = "Error: " + e.getMessage();
}

// Redireccionar con mensaje
String redirectURL = "productos.jsp?mensaje=" + java.net.URLEncoder.encode(mensaje, "UTF-8") +
                    "&tipo=" + tipoMensaje;
response.sendRedirect(redirectURL);
%>