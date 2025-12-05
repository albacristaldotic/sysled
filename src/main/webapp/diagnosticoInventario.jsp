<%@page import="javax.naming.Context"%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    
    try {
        conn = ((Connection) application.getAttribute("conn"));
        if (conn == null || conn.isClosed()) {
            Context initContext = new InitialContext();
            Context envContext = (Context) initContext.lookup("java:/comp/env");
            DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
            conn = ds.getConnection();
        }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Diagnóstico Inventario</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Diagnóstico del Sistema de Inventario</h1>
        
        <div class="row mt-4">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5>Conteo de Tablas</h5>
                    </div>
                    <div class="card-body">
                        <%
                            // Conteo de productos
                            String sqlProductos = "SELECT COUNT(*) as total FROM productos";
                            PreparedStatement ps = conn.prepareStatement(sqlProductos);
                            ResultSet rs = ps.executeQuery();
                            rs.next();
                            int totalProductos = rs.getInt("total");
                            ps.close();
                            
                            // Conteo de inventario
                            String sqlInventario = "SELECT COUNT(*) as total FROM inventario";
                            ps = conn.prepareStatement(sqlInventario);
                            rs = ps.executeQuery();
                            rs.next();
                            int totalInventario = rs.getInt("total");
                            ps.close();
                        %>
                        <p><strong>Productos:</strong> <%= totalProductos %> registros</p>
                        <p><strong>Inventario:</strong> <%= totalInventario %> registros</p>
                        <p><strong>Diferencia:</strong> <%= totalProductos - totalInventario %> productos por insertar</p>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5>Productos sin registro en Inventario</h5>
                    </div>
                    <div class="card-body">
                        <%
                            String sqlSinInventario = "SELECT p.id, p.codigo, p.nombre, p.cantidad " +
                                                    "FROM productos p " +
                                                    "WHERE p.id NOT IN (SELECT id_producto FROM inventario) " +
                                                    "LIMIT 10";
                            ps = conn.prepareStatement(sqlSinInventario);
                            rs = ps.executeQuery();
                            
                            boolean hayProductos = false;
                            while (rs.next()) {
                                hayProductos = true;
                        %>
                        <div class="mb-2">
                            <strong><%= rs.getString("codigo") %></strong> - 
                            <%= rs.getString("nombre") %> 
                            (Stock: <%= rs.getInt("cantidad") %>)
                        </div>
                        <%
                            }
                            ps.close();
                            
                            if (!hayProductos) {
                        %>
                        <p class="text-muted">No hay productos sin registro en inventario</p>
                        <%
                            }
                        %>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="row mt-4">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h5>Estructura de Tablas</h5>
                    </div>
                    <div class="card-body">
                        <%
                            // Mostrar estructura de productos
                            String sqlEstructuraProductos = "SELECT column_name, data_type, is_nullable " +
                                                          "FROM information_schema.columns " +
                                                          "WHERE table_name = 'productos' " +
                                                          "ORDER BY ordinal_position";
                            ps = conn.prepareStatement(sqlEstructuraProductos);
                            rs = ps.executeQuery();
                        %>
                        <h6>Estructura de tabla 'productos':</h6>
                        <table class="table table-sm">
                            <thead>
                                <tr>
                                    <th>Columna</th>
                                    <th>Tipo</th>
                                    <th>Nulo</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    while (rs.next()) {
                                %>
                                <tr>
                                    <td><%= rs.getString("column_name") %></td>
                                    <td><%= rs.getString("data_type") %></td>
                                    <td><%= rs.getString("is_nullable") %></td>
                                </tr>
                                <%
                                    }
                                    ps.close();
                                %>
                            </tbody>
                        </table>
                        
                        <%
                            // Mostrar estructura de inventario
                            String sqlEstructuraInventario = "SELECT column_name, data_type, is_nullable " +
                                                           "FROM information_schema.columns " +
                                                           "WHERE table_name = 'inventario' " +
                                                           "ORDER BY ordinal_position";
                            ps = conn.prepareStatement(sqlEstructuraInventario);
                            rs = ps.executeQuery();
                        %>
                        <h6>Estructura de tabla 'inventario':</h6>
                        <table class="table table-sm">
                            <thead>
                                <tr>
                                    <th>Columna</th>
                                    <th>Tipo</th>
                                    <th>Nulo</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    while (rs.next()) {
                                %>
                                <tr>
                                    <td><%= rs.getString("column_name") %></td>
                                    <td><%= rs.getString("data_type") %></td>
                                    <td><%= rs.getString("is_nullable") %></td>
                                </tr>
                                <%
                                    }
                                    ps.close();
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="row mt-4">
            <div class="col-md-12">
                <div class="card">
                    <div class="card-header">
                        <h5>Acciones</h5>
                    </div>
                    <div class="card-body">
                        <a href="poblarInventarioForzado.jsp" class="btn btn-primary me-2">
                            Poblar Inventario (Forzado)
                        </a>
                        <a href="reporteInventario.jsp" class="btn btn-secondary">
                            Volver al Reporte
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
<%
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>