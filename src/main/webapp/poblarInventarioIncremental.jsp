<%@page import="javax.naming.Context"%>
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
        
        // Verificar si hay productos sin inventario
        String sqlVerificar = "SELECT COUNT(*) as faltantes FROM productos p " +
                            "WHERE NOT EXISTS (SELECT 1 FROM inventario i WHERE i.id_producto = p.id)";
        PreparedStatement ps = conn.prepareStatement(sqlVerificar);
        ResultSet rs = ps.executeQuery();
        rs.next();
        int productosFaltantes = rs.getInt("faltantes");
        ps.close();
        
        if (productosFaltantes > 0) {
            // Insertar solo los productos faltantes
            String sqlInsertar = "INSERT INTO inventario (id_producto, almacen, stock_actual, stock_reservado, ubicacion, fecha_ultima_entrada) " +
                               "SELECT id, 'Principal', cantidad, 0, 'Estante ' || id, NOW() " +
                               "FROM productos p " +
                               "WHERE NOT EXISTS (SELECT 1 FROM inventario i WHERE i.id_producto = p.id)";
            
            ps = conn.prepareStatement(sqlInsertar);
            int insertados = ps.executeUpdate();
            ps.close();
            
            mensaje = "Se insertaron " + insertados + " productos en el inventario";
        } else {
            mensaje = "No hay productos faltantes en el inventario. Todos los productos ya tienen registro.";
        }
        
    } catch (Exception e) {
        mensaje = "Error: " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Poblar Inventario Incremental</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Poblar Inventario (Incremental)</h1>
        <div class="alert alert-info">
            <%= mensaje %>
        </div>
        <a href="diagnosticoInventario.jsp" class="btn btn-primary">Ver Diagnóstico</a>
        <a href="reporteInventario.jsp" class="btn btn-secondary">Volver al Reporte</a>
    </div>
</body>
</html>