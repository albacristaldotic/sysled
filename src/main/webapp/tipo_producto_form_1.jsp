<%-- 
    Document   : tipo_producto_form
    Created on : 09/06/2025, 10:16:37 PM
    Author     : User
--%>

<<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    int id = 0;
    String nombre = "";

    if (idStr != null) {
        id = Integer.parseInt(idStr);
        Connection conn = (Connection) request.getAttribute("conn");

        try {
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM tipos_productos WHERE id = ?");
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                nombre = rs.getString("nombre");
            }
            rs.close();
            ps.close();
        } catch (Exception e) {
            out.println("Error: " + e.getMessage());
        }
    }
%>

<html>
<head>
  <title><%= (id == 0) ? "Agregar Tipo de Producto" : "Editar Tipo de Producto" %></title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body style="display: flex;">
  <jsp:include page="sidebar.jsp" />
  <main style="padding: 20px; width: 100%; background-color: #f8f9fa; min-height: 100vh;">
    <jsp:include page="navbar.jsp" />
    <div class="container mt-4">
      <h1><%= (id == 0) ? "Agregar Tipo" : "Editar Tipo" %></h1>
      <form action="tipo_producto_save.jsp" method="post">
        <% if (id != 0) { %>
          <input type="hidden" name="id" value="<%= id %>"/>
        <% } %>
        <div class="mb-3">
          <label for="nombre" class="form-label">Nombre</label>
          <input type="text" class="form-control" id="nombre" name="nombre" value="<%= nombre %>" required>
        </div>
        <button type="submit" class="btn btn-primary"><%= (id == 0) ? "Agregar" : "Guardar Cambios" %></button>
        <a href="tipos_productos.jsp" class="btn btn-secondary">Cancelar</a>
      </form>
    </div>
  </main>
</body>
</html>
