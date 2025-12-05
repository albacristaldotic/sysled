<%@ page contentType="text/plain" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
String idVenta = request.getParameter("id");

if (idVenta == null || idVenta.isEmpty()) {
    out.print("Error: ID de venta no proporcionado");
    return;
}

// Elimina esta línea redundante:
// Connection conn = null;
PreparedStatement ps = null;

try {
    // Usa directamente la conexión (conn) que ya viene de conexion.jsp
    
    // 1. Verificar que la venta existe y está activa
    ps = conn.prepareStatement("SELECT estado FROM ventas WHERE id = ?");
    ps.setInt(1, Integer.parseInt(idVenta));
    ResultSet rs = ps.executeQuery();
    
    if (!rs.next()) {
        out.print("Error: La venta no existe");
        return;
    }
    
    if (!"ACTIVA".equals(rs.getString("estado"))) {
        out.print("Error: La venta ya está anulada");
        return;
    }
    rs.close();
    
    // 2. Actualizar el estado de la venta
    ps = conn.prepareStatement("UPDATE ventas SET estado = 'ANULADA' WHERE id = ?");
    ps.setInt(1, Integer.parseInt(idVenta));
    int affectedRows = ps.executeUpdate();
    
    if (affectedRows == 0) {
        out.print("Error: No se pudo anular la venta");
    } else {
        out.print("Éxito: Venta anulada correctamente");
        
        // 3. (Opcional) Reintegrar stock de productos
        reintegrarStock(conn, Integer.parseInt(idVenta));
    }
    
} catch (Exception e) {
    out.print("Error: " + e.getMessage());
} finally {
    if (ps != null) try { ps.close(); } catch (SQLException e) {}
    // No cerramos conn aquí porque viene de conexion.jsp
}
%>

<%!
// Método para reintegrar stock (opcional)
private void reintegrarStock(Connection conn, int ventaId) throws SQLException {
    PreparedStatement ps = null;
    try {
        // Obtener los items de la venta
        ps = conn.prepareStatement(
            "SELECT producto_id, cantidad FROM detalle_ventas WHERE venta_id = ?");
        ps.setInt(1, ventaId);
        ResultSet rs = ps.executeQuery();
        
        // Para cada producto, reintegrar el stock
        while (rs.next()) {
            int productoId = rs.getInt("producto_id");
            int cantidad = rs.getInt("cantidad");
            
            PreparedStatement updatePs = conn.prepareStatement(
                "UPDATE productos SET stock = stock + ? WHERE id = ?");
            updatePs.setInt(1, cantidad);
            updatePs.setInt(2, productoId);
            updatePs.executeUpdate();
            updatePs.close();
        }
    } finally {
        if (ps != null) ps.close();
    }
}
%>