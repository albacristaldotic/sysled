<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String productoId = request.getParameter("id");
String productoNombre = request.getParameter("nombre");

String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
String user = "postgres";
String password = "123";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Verificar Relaciones</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<div class="container mt-4">
    <h3>Verificando relaciones para: <%= productoNombre %></h3>
    
    <%
    Connection conn = null;
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        
        int totalRelaciones = 0;
    %>
    
    <div class="card mt-3">
        <div class="card-header">
            Búsqueda de Relaciones
        </div>
        <div class="card-body">
            <h5>Verificando en tablas comunes...</h5>
            
            <%
            // Lista de posibles tablas donde puede haber relaciones
            String[] posiblesTablas = {
                "ventas_detalle", "venta_detalle", "detalle_venta", "ventas_detalles",
                "compras_detalle", "compra_detalle", "detalle_compra", "compras_detalles", 
                "movimientos_inventario", "movimiento_inventario", "inventario_movimientos",
                "inventario", "stock", "kardex", "movimientos"
            };
            
            for (String tabla : posiblesTablas) {
                try {
                    String sql = "SELECT COUNT(*) as total FROM " + tabla + " WHERE producto_id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setInt(1, Integer.parseInt(productoId));
                    ResultSet rs = ps.executeQuery();
                    rs.next();
                    int total = rs.getInt("total");
                    
                    if (total > 0) {
                        out.println("<p class='text-danger'><strong>" + tabla + ":</strong> " + total + " registros</p>");
                        totalRelaciones += total;
                    } else {
                        out.println("<p class='text-success'><strong>" + tabla + ":</strong> 0 registros</p>");
                    }
                    
                    rs.close();
                    ps.close();
                } catch (SQLException e) {
                    out.println("<p class='text-secondary'><strong>" + tabla + ":</strong> Tabla no existe</p>");
                }
            }
            %>
            
            <div class="mt-3">
                <%
                if (totalRelaciones > 0) {
                %>
                <div class="alert alert-warning">
                    <strong>Se encontraron relaciones!</strong> Total de registros relacionados: <%= totalRelaciones %>
                </div>
                
                <form action="eliminarProductoCompleto.jsp" method="post" 
                      onsubmit="return confirm('¿ESTÁ SEGURO? Esto eliminará TODOS los registros relacionados permanentemente.')">
                    <input type="hidden" name="id" value="<%= productoId %>">
                    <input type="hidden" name="nombre" value="<%= productoNombre %>">
                    <button type="submit" class="btn btn-danger">Eliminar Producto y Todos sus Registros</button>
                    <a href="productos.jsp" class="btn btn-secondary">Cancelar</a>
                </form>
                <%
                } else {
                %>
                <div class="alert alert-success">
                    No se encontraron relaciones en las tablas comunes. Puedes eliminar el producto normalmente.
                </div>
                
                <form action="eliminarProductoDirecto.jsp" method="post">
                    <input type="hidden" name="id" value="<%= productoId %>">
                    <input type="hidden" name="nombre" value="<%= productoNombre %>">
                    <button type="submit" class="btn btn-danger">Eliminar Producto</button>
                    <a href="productos.jsp" class="btn btn-secondary">Cancelar</a>
                </form>
                <%
                }
                %>
            </div>
        </div>
    </div>
    
    <%
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
    %>
</div>
</body>
</html>