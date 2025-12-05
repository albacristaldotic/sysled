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
        
        // Sincronizar stock_actual en inventario con cantidad en productos
        String sqlSincronizar = "UPDATE inventario i " +
                              "SET stock_actual = p.cantidad, " +
                              "fecha_ultima_entrada = CASE WHEN i.stock_actual != p.cantidad THEN NOW() ELSE i.fecha_ultima_entrada END " +
                              "FROM productos p " +
                              "WHERE i.id_producto = p.id AND i.stock_actual != p.cantidad";
        
        PreparedStatement ps = conn.prepareStatement(sqlSincronizar);
        int actualizados = ps.executeUpdate();
        ps.close();
        
        conn.commit();
        
        mensaje = "Se sincronizaron " + actualizados + " registros entre productos e inventario";
        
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
    <title>Sincronizar Inventario</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Sincronizar Inventario</h1>
        <div class="alert alert-info">
            <%= mensaje %>
        </div>
        <a href="verificarDatosInventario.jsp" class="btn btn-primary">Ver Datos Actualizados</a>
        <a href="reporteInventario.jsp" class="btn btn-secondary">Ir al Reporte</a>
    </div>
</body>
</html>