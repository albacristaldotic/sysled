<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String mensaje = "";
        
    try {
        conn = ((Connection) application.getAttribute("conn"));
        if (conn == null || conn.isClosed()) {
            Context initContext = new InitialContext();
            Context envContext = (Context) initContext.lookup("java:/comp/env");
            DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
            conn = ds.getConnection();
        }
        
        conn.setAutoCommit(false);
        
        // Opción 1: Primero limpiar la tabla inventario (CUIDADO - solo para desarrollo)
        String sqlLimpiar = "DELETE FROM inventario";
        PreparedStatement ps = conn.prepareStatement(sqlLimpiar);
        int eliminados = ps.executeUpdate();
        ps.close();
        
        // Opción 2: Insertar todos los productos en inventario
        String sqlInsertar = "INSERT INTO inventario (id_producto, almacen, stock_actual, stock_reservado, ubicacion, fecha_ultima_entrada) " +
                           "SELECT id, 'Principal', cantidad, 0, 'Estante Principal', NOW() " +
                           "FROM productos";
        
        ps = conn.prepareStatement(sqlInsertar);
        int insertados = ps.executeUpdate();
        ps.close();
        
        conn.commit();
        
        mensaje = "Se limpiaron " + eliminados + " registros y se insertaron " + insertados + " nuevos registros en inventario";
        
    } catch (Exception e) {
        if (conn != null) {
            try { conn.rollback(); } catch (SQLException ex) {}
        }
        mensaje = "Error: " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (conn != null) {
            try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Poblar Inventario Forzado</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Poblar Inventario (Forzado)</h1>
        <div class="alert alert-info">
            <%= mensaje %>
        </div>
        <a href="diagnosticoInventario.jsp" class="btn btn-primary">Ver Diagnóstico</a>
        <a href="reporteInventario.jsp" class="btn btn-secondary">Volver al Reporte</a>
    </div>
</body>
</html>