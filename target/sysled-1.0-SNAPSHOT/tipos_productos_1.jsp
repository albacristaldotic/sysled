<%-- 
    Document   : tipos_productos
    Created on : 09/06/2025, 10:15:54 PM
    Author     : User
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<html>
<head>
  <title>Tipos de Productos - CASA LED</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body style="display: flex;">
  <jsp:include page="sidebar.jsp" />
  <main style="padding: 20px; width: 100%; background-color: #f8f9fa; min-height: 100vh;">
    <jsp:include page="navbar.jsp" />
    <div class="container mt-4">
      <h1>Tipos de Productos</h1>
      <a href="tipo_producto_form.jsp" class="btn btn-success mb-3">Agregar Tipo</a>
      <table class="table table-striped mt-3">
        <thead>
          <tr>
            <th>ID</th>
            <th>Nombre</th>
            <th>Acciones</th>
          </tr>
        </thead>
        <tbody>
          <%
           Connection conn = (Connection) request.getAttribute("conn");

            if (conn == null) {
              out.println("<tr><td colspan='3'>No hay conexión a la base de datos</td></tr>");
            } else {
              Statement st = conn.createStatement();
              ResultSet rs = st.executeQuery("SELECT id, nombre FROM tipos_productos ORDER BY id");
              while (rs.next()) {
          %>
          <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("nombre") %></td>
            <td>
              <a href="tipo_producto_form.jsp?id=<%= rs.getInt("id") %>" class="btn btn-primary btn-sm">Editar</a>
              <a href="tipo_producto_delete.jsp?id=<%= rs.getInt("id") %>" class="btn btn-danger btn-sm" onclick="return confirm('¿Eliminar este tipo de producto?');">Eliminar</a>
            </td>
          </tr>
          <%
              }
              rs.close();
              st.close();
            }
          %>
        </tbody>
      </table>
    </div>
  </main>
</body>
</html>
