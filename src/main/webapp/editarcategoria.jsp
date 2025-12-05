<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@ include file="conexion.jsp" %>

<%
    int id = Integer.parseInt(request.getParameter("id"));
    String nombre = "", codigo = "", descripcion = "";

    try {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM categorias WHERE id = ?");
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            nombre = rs.getString("nombre");
            codigo = rs.getString("codigo");
            descripcion = rs.getString("descripcion");
        }

        rs.close();
        ps.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error al cargar datos: " + e.getMessage() + "</div>");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Editar Categoría - CASA LED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { display: flex; min-height: 100vh; overflow-x: hidden; }
        #sidebar {
            width: 220px; background: #343a40; color: white; min-height: 100vh; padding-top: 20px; position: fixed;
        }
        #sidebar a { color: white; text-decoration: none; display: block; padding: 10px 20px; }
        #sidebar a:hover { background-color: #495057; }
        #content { margin-left: 220px; padding: 20px; flex-grow: 1; }
    </style>
</head>
<body>

<!-- Sidebar -->
<div id="sidebar">
  <h4 class="text-center">CASA LED</h4>
  <a href="dashboard.jsp">Dashboard</a>
  <a href="productos.jsp">Productos</a>
  <a href="categorias.jsp" class="bg-primary">Categorías</a>
  <a href="clientes.jsp">Clientes</a>
  <a href="proveedores.jsp">Proveedores</a>
  <a href="usuarios.jsp">Usuarios</a>
  <a href="personales.jsp">Personales</a>
  <a href="ventas.jsp">Ventas</a>
</div>

<!-- Contenido -->
<div id="content">
    <h1>Editar Categoría</h1>

    <div class="card">
        <div class="card-header">Modificar datos de la categoría</div>
        <div class="card-body">
            <form action="categoriacontrolador.jsp?accion=actualizar" method="post">
                <input type="hidden" name="id" value="<%= id %>">

                <div class="row g-3 mb-3">
                    <div class="col-md-4">
                        <label>Nombre</label>
                        <input type="text" name="nombre" class="form-control" value="<%= nombre %>" required>
                    </div>
                    <div class="col-md-4">
                        <label>Código</label>
                        <input type="text" name="codigo" class="form-control" value="<%= codigo %>" required>
                    </div>
                    <div class="col-md-12">
                        <label>Descripción</label>
                        <textarea name="descripcion" class="form-control" rows="4" required><%= descripcion %></textarea>
                    </div>
                </div>

                <button type="submit" class="btn btn-success">Actualizar Categoría</button>
                <a href="categorias.jsp" class="btn btn-secondary">Cancelar</a>
            </form>
        </div>
    </div>
</div>

</body>
</html>
