<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String mensaje = "";
    try {
        // Insertar datos desde productos a inventario
        String sql = "INSERT INTO inventario (id_producto, almacen, stock_actual, stock_reservado, ubicacion, fecha_ultima_entrada) " +
                    "SELECT id, 'Principal', cantidad, 0, 'Estante Principal', NOW() " +
                    "FROM productos " +
                    "WHERE id NOT IN (SELECT id_producto FROM inventario)";
        
        PreparedStatement ps = conn.prepareStatement(sql);
        int filasInsertadas = ps.executeUpdate();
        ps.close();
        
        mensaje = "Se insertaron " + filasInsertadas + " registros en la tabla inventario";
        
    } catch (Exception e) {
        mensaje = "Error: " + e.getMessage();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Poblar Inventario</title>
</head>
<body>
    <h1>Poblar Tabla Inventario</h1>
    <p><%= mensaje %></p>
    <a href="reporteInventario.jsp">Volver al Reporte de Inventario</a>
</body>
</html>