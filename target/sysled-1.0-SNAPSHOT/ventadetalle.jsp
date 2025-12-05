<%-- 
    Document   : ventadetalle
    Created on : 16/06/2025, 06:39:03 PM
    Author     : User
--%>

<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String ventaIdStr = request.getParameter("venta_id");
    int venta_id = (ventaIdStr != null) ? Integer.parseInt(ventaIdStr) : 0;
%>

<html>
<head>
  <title>Detalle de Venta</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<jsp:include page="sidebar.jsp" />
<main style="margin-left: 220px; padding: 20px;">
  <jsp:include page="navbar.jsp" />

  <div class="container mt-4">
    <h2>Detalle de Venta #<%= venta_id %></h2>
    <a href="detalle_form.jsp?venta_id=<%= venta_id %>" class="btn btn-primary mb-3">Agregar Producto</a>

    <table class="table table-bordered">
      <thead>
        <tr>
          <th>ID</th>
          <th>Producto</th>
          <th>Cantidad</th>
          <th>Precio Unitario</th>
          <th>Subtotal</th>
          <th>Acciones</th>
        </tr>
      </thead>
      <tbody>
      <%
        try {
            String sql = "SELECT d.id, p.nombre, d.cantidad, d.precio_unitario, d.subtotal " +
                         "FROM detalle_ventas d " +
                         "JOIN productos p ON d.producto_id = p.id " +
                         "WHERE d.venta_id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, venta_id);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
      %>
        <tr>
          <td><%= rs.getInt("id") %></td>
          <td><%= rs.getString("nombre") %></td>
          <td><%= rs.getInt("cantidad") %></td>
          <td>$<%= rs.getDouble("precio_unitario") %></td>
          <td>$<%= rs.getDouble("subtotal") %></td>
          <td>
            <a href="detalle_delete.jsp?id=<%= rs.getInt("id") %>&venta_id=<%= venta_id %>" class="btn btn-danger btn-sm" onclick="return confirm('¿Eliminar producto?')">Eliminar</a>
          </td>
        </tr>
      <%
            }
            rs.close();
            ps.close();
        } catch (Exception e) {
            out.println("<tr><td colspan='6'>Error al cargar detalle: " + e.getMessage() + "</td></tr>");
        }
      %>
      </tbody>
    </table>
    <a href="ventas.jsp" class="btn btn-secondary">Volver a Ventas</a>
  </div>
</main>
</body>
</html>
