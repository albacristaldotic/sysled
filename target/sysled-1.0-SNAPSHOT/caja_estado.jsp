<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<html>
<head>
    <title>Estado de Cajas</title>
</head>
<body>
    <h2>📊 Estado Actual de las Cajas</h2>
    <table border="1" cellpadding="5">
        <tr style="background-color:#eee;">
            <th>ID</th>
            <th>Nombre</th>
            <th>Estado</th>
            <th>Saldo Inicial</th>
            <th>Saldo Actual</th>
            <th>Total Ventas</th>
            <th>Usuario</th>
            <th>Fecha Apertura</th>
            <th>Fecha Cierre</th>
        </tr>
        <%
            Connection conn = (Connection) application.getAttribute("conn");
            if (conn != null) {
                String query = "SELECT id, nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, fecha_apertura, fecha_cierre FROM cajas ORDER BY id DESC";
                Statement st = conn.createStatement();
                ResultSet rs = st.executeQuery(query);
                while (rs.next()) {
        %>
        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("nombre") %></td>
            <td><%= rs.getString("estado") %></td>
            <td><%= rs.getDouble("saldo_inicial") %></td>
            <td><%= rs.getDouble("saldo_actual") %></td>
            <td><%= rs.getDouble("total_ventas") %></td>
            <td><%= rs.getInt("user_id") %></td>
            <td><%= rs.getTimestamp("fecha_apertura") %></td>
            <td><%= rs.getTimestamp("fecha_cierre") %></td>
        </tr>
        <%
                }
                rs.close();
                st.close();
            } else {
        %>
        <tr><td colspan="9" style="color:red;">No hay conexión con la base de datos.</td></tr>
        <%
            }
        %>
    </table>
</body>
</html>
