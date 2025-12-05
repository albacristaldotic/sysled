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
    <title>Verificar Datos Inventario</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Datos Actuales en Tabla Inventario</h1>
        
        <%
            String sql = "SELECT i.id_inventario, p.codigo, p.nombre, p.cantidad as stock_producto, " +
                        "i.stock_actual, i.stock_reservado, i.almacen, i.ubicacion, " +
                        "i.fecha_ultima_entrada, i.fecha_ultima_salida " +
                        "FROM inventario i " +
                        "INNER JOIN productos p ON i.id_producto = p.id " +
                        "ORDER BY p.nombre";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
        %>
        
        <div class="table-responsive mt-4">
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Código</th>
                        <th>Producto</th>
                        <th>Stock en Productos</th>
                        <th>Stock en Inventario</th>
                        <th>Stock Reservado</th>
                        <th>Almacén</th>
                        <th>Ubicación</th>
                        <th>Última Entrada</th>
                        <th>Última Salida</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        while (rs.next()) {
                            int stockProducto = rs.getInt("stock_producto");
                            int stockInventario = rs.getInt("stock_actual");
                            String diferenciaClass = stockProducto != stockInventario ? "table-warning" : "";
                    %>
                    <tr class="<%= diferenciaClass %>">
                        <td><%= rs.getInt("id_inventario") %></td>
                        <td><%= rs.getString("codigo") %></td>
                        <td><%= rs.getString("nombre") %></td>
                        <td><%= stockProducto %></td>
                        <td><%= stockInventario %></td>
                        <td><%= rs.getInt("stock_reservado") %></td>
                        <td><%= rs.getString("almacen") %></td>
                        <td><%= rs.getString("ubicacion") %></td>
                        <td>
                            <%
                                Timestamp fechaEntrada = rs.getTimestamp("fecha_ultima_entrada");
                                out.print(fechaEntrada != null ? 
                                    new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(fechaEntrada) : "Nunca");
                            %>
                        </td>
                        <td>
                            <%
                                Timestamp fechaSalida = rs.getTimestamp("fecha_ultima_salida");
                                out.print(fechaSalida != null ? 
                                    new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(fechaSalida) : "Nunca");
                            %>
                        </td>
                    </tr>
                    <%
                        }
                        ps.close();
                    %>
                </tbody>
            </table>
        </div>
        
        <div class="mt-4">
            <a href="sincronizarInventario.jsp" class="btn btn-warning me-2">
                Sincronizar Inventario con Productos
            </a>
            <a href="reporteInventario.jsp" class="btn btn-primary">
                Ver Reporte de Inventario
            </a>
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