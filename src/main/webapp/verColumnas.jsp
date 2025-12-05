<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String tabla = request.getParameter("tabla");

String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
String user = "postgres";
String password = "123";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Columnas de <%= tabla %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<div class="container mt-4">
    <h3>Columnas de la tabla: <%= tabla %></h3>
    
    <%
    Connection conn = null;
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        
        DatabaseMetaData meta = conn.getMetaData();
        ResultSet columns = meta.getColumns(null, null, tabla, null);
    %>

    <div class="card">
        <div class="card-body">
            <table class="table table-sm table-striped">
                <thead class="table-dark">
                    <tr>
                        <th>Nombre Columna</th>
                        <th>Tipo</th>
                        <th>Tamaño</th>
                        <th>Nulable</th>
                    </tr>
                </thead>
                <tbody>
                <%
                while (columns.next()) {
                    String columnName = columns.getString("COLUMN_NAME");
                    String typeName = columns.getString("TYPE_NAME");
                    int columnSize = columns.getInt("COLUMN_SIZE");
                    String isNullable = columns.getString("IS_NULLABLE");
                %>
                    <tr>
                        <td><strong><%= columnName %></strong></td>
                        <td><%= typeName %></td>
                        <td><%= columnSize %></td>
                        <td><%= "YES".equals(isNullable) ? "Sí" : "No" %></td>
                    </tr>
                <%
                }
                columns.close();
                %>
                </tbody>
            </table>
        </div>
    </div>

    <%
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
    %>
    
    <div class="mt-3">
        <a href="explorarTablas.jsp" class="btn btn-primary">Volver a Lista de Tablas</a>
        <a href="productos.jsp" class="btn btn-secondary">Volver a Productos</a>
    </div>
</div>
</body>
</html>