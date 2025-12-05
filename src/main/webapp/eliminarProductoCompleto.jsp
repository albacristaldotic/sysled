<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String productoId = request.getParameter("id");
String productoNombre = request.getParameter("nombre");

String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
String user = "postgres";
String password = "123";

Connection conn = null;
boolean exito = false;
String mensaje = "";
int totalEliminados = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Eliminando Producto</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
</head>
<body>
<div class="container mt-4">
    <%
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        conn.setAutoCommit(false); // Iniciar transacción
        
        // 1. Primero eliminar de detalle_ventas
        String deleteVentas = "DELETE FROM detalle_ventas WHERE producto_id = ?";
        PreparedStatement psVentas = conn.prepareStatement(deleteVentas);
        psVentas.setInt(1, Integer.parseInt(productoId));
        int ventasEliminadas = psVentas.executeUpdate();
        psVentas.close();
        totalEliminados += ventasEliminadas;
        
        System.out.println("Eliminados de detalle_ventas: " + ventasEliminadas);
        
        // 2. Luego eliminar de movimientos_inventario
        String deleteMovimientos = "DELETE FROM movimientos_inventario WHERE producto_id = ?";
        PreparedStatement psMovimientos = conn.prepareStatement(deleteMovimientos);
        psMovimientos.setInt(1, Integer.parseInt(productoId));
        int movimientosEliminados = psMovimientos.executeUpdate();
        psMovimientos.close();
        totalEliminados += movimientosEliminados;
        
        System.out.println("Eliminados de movimientos_inventario: " + movimientosEliminados);
        
        // 3. Finalmente eliminar el producto
        String deleteProducto = "DELETE FROM productos WHERE id = ?";
        PreparedStatement psProducto = conn.prepareStatement(deleteProducto);
        psProducto.setInt(1, Integer.parseInt(productoId));
        int productoEliminado = psProducto.executeUpdate();
        psProducto.close();
        
        conn.commit(); // Confirmar transacción
        exito = true;
        mensaje = "Producto '" + productoNombre + "' eliminado exitosamente. " +
                 "Se eliminaron " + totalEliminados + " registros relacionados " +
                 "(" + ventasEliminadas + " de ventas, " + movimientosEliminados + " de inventario).";
                 
        System.out.println("Eliminación completada: " + mensaje);
                 
    } catch (Exception e) {
        if (conn != null) {
            try { 
                conn.rollback(); 
                System.out.println("Transacción revertida por error: " + e.getMessage());
            } catch (Exception ex) {}
        }
        mensaje = "Error al eliminar: " + e.getMessage();
        System.out.println("Error en eliminación: " + e.getMessage());
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
    %>
    
    <div class="card">
        <div class="card-header">
            <h4><i class="fas fa-trash-alt"></i> Resultado de Eliminación</h4>
        </div>
        <div class="card-body">
            <% if (exito) { %>
                <div class="alert alert-success">
                    <h4><i class="fas fa-check-circle"></i> Eliminación Exitosa</h4>
                    <p><%= mensaje %></p>
                    <p class="mb-0"><small>El producto y todos sus registros relacionados han sido eliminados permanentemente.</small></p>
                </div>
            <% } else { %>
                <div class="alert alert-danger">
                    <h4><i class="fas fa-exclamation-triangle"></i> Error en Eliminación</h4>
                    <p><%= mensaje %></p>
                    <p class="mb-0"><small>El producto no pudo ser eliminado. Verifica los logs para más detalles.</small></p>
                </div>
            <% } %>
            
            <div class="mt-3">
                <a href="productos.jsp" class="btn btn-primary">
                    <i class="fas fa-arrow-left"></i> Volver a Productos
                </a>
                <a href="dashboard.jsp" class="btn btn-secondary">
                    <i class="fas fa-tachometer-alt"></i> Ir al Dashboard
                </a>
            </div>
        </div>
    </div>
</div>
</body>
</html>