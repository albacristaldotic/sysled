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
</head>
<body>
<div class="container mt-4">
    <%
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        conn.setAutoCommit(false);
        
        // Descubrir tablas con relaciones
        DatabaseMetaData meta = conn.getMetaData();
        ResultSet tables = meta.getTables(null, null, "%", new String[]{"TABLE"});
        
        // Eliminar de tablas relacionadas
        while (tables.next()) {
            String tableName = tables.getString("TABLE_NAME");
            
            // Verificar si tiene columna producto_id
            ResultSet columns = meta.getColumns(null, null, tableName, "producto_id");
            if (columns.next()) {
                String deleteSQL = "DELETE FROM " + tableName + " WHERE producto_id = ?";
                PreparedStatement ps = conn.prepareStatement(deleteSQL);
                ps.setInt(1, Integer.parseInt(productoId));
                int eliminados = ps.executeUpdate();
                totalEliminados += eliminados;
                ps.close();
            }
            columns.close();
        }
        tables.close();
        
        // Finalmente eliminar el producto
        String deleteProducto = "DELETE FROM productos WHERE id = ?";
        PreparedStatement psProducto = conn.prepareStatement(deleteProducto);
        psProducto.setInt(1, Integer.parseInt(productoId));
        int productoEliminado = psProducto.executeUpdate();
        psProducto.close();
        
        conn.commit();
        exito = true;
        mensaje = "Producto '" + productoNombre + "' eliminado exitosamente. " +
                 "Se eliminaron " + totalEliminados + " registros relacionados.";
                 
    } catch (Exception e) {
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ex) {}
        }
        mensaje = "Error al eliminar: " + e.getMessage();
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
    %>
    
    <div class="card">
        <div class="card-header">
            Resultado de Eliminación
        </div>
        <div class="card-body">
            <% if (exito) { %>
                <div class="alert alert-success">
                    <h4>✅ Eliminación Exitosa</h4>
                    <p><%= mensaje %></p>
                </div>
            <% } else { %>
                <div class="alert alert-danger">
                    <h4>❌ Error en Eliminación</h4>
                    <p><%= mensaje %></p>
                </div>
            <% } %>
            
            <div class="mt-3">
                <a href="productos.jsp" class="btn btn-primary">Volver a Productos</a>
                <a href="dashboard.jsp" class="btn btn-secondary">Ir al Dashboard</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>