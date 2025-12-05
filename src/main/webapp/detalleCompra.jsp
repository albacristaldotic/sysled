<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String idCompra = request.getParameter("id");
%>
<!DOCTYPE html>
<html>
<head>
    <style>
    body {
        padding-left: 220px;
        padding-top: 56px;
        background-color: #f8f9fa;
        font-family: 'Segoe UI', sans-serif;
    }

    @media (max-width: 992px) {
        body {
            padding-left: 0;
        }
    }
</style>

    <meta charset="UTF-8">
    <title>Detalle de Compra</title>
    <link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
</head>
<body>

<jsp:include page="navbar.jsp" />
<jsp:include page="sidebar.jsp" />

<div class="container mt-5">
    <h4>Detalle de la Compra N° <%= idCompra %></h4>
    <table class="table table-striped table-hover">
        <thead class="table-dark">
            <tr>
                <th>#</th>
                <th>Producto</th>
                <th>Cantidad</th>
                <th>Precio Unitario</th>
                <th>Subtotal</th>
            </tr>
        </thead>
        <tbody>
        <%
            try {
                String sql =
    "SELECT p.nombre, d.cantidad, d.precio, " +
    "       (d.cantidad * d.precio) AS subtotal " +
    "FROM detallecompras d " +
    "JOIN productos p ON d.idproducto = p.id " +
    "WHERE d.idcompra = ?";

                PreparedStatement pst = conn.prepareStatement(sql);
                pst.setInt(1, Integer.parseInt(idCompra));
                ResultSet rs = pst.executeQuery();
                int i = 1;
                double total = 0;

                while (rs.next()) {
                    double subtotal = rs.getDouble("subtotal");
                    total += subtotal;
        %>
            <tr>
                <td><%= i++ %></td>
                <td><%= rs.getString("nombre") %></td>
                <td><%= rs.getInt("cantidad") %></td>
                <td><%= rs.getDouble("precio") %></td>
                <td><%= subtotal %></td>
            </tr>
        <%
                }
        %>
            <tr class="table-secondary fw-bold">
                <td colspan="4" class="text-end">Total:</td>
                <td><%= total %> Gs</td>
            </tr>
        <%
                rs.close();
                pst.close();
            } catch (Exception e) {
                out.print("<tr><td colspan='5'>Error: " + e.getMessage() + "</td></tr>");
            }
        %>
        </tbody>
    </table>

    <a href="reporteCompras.jsp" class="btn btn-secondary">← Volver al reporte</a>
</div>

</body>
</html>
    