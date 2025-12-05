<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String editarId = request.getParameter("editar");
    boolean modoEdicion = (editarId != null);
    String nombre = "";
    String ruc = "";

    if (modoEdicion) {
        PreparedStatement psEdit = conn.prepareStatement("SELECT * FROM proveedores WHERE id = ?");
        psEdit.setInt(1, Integer.parseInt(editarId));
        ResultSet rsEdit = psEdit.executeQuery();
        if (rsEdit.next()) {
            nombre = rsEdit.getString("nombre");
            ruc = rsEdit.getString("ruc");
        }
        rsEdit.close();
        psEdit.close();
    }

    String filtroNombre = request.getParameter("buscar");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Gestión de Proveedores</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            display: flex;
            min-height: 100vh;
        }
        .sidebar {
            width: 240px;
            background-color: #343a40;
            padding: 20px;
            color: white;
            height: 100vh;
        }
        .sidebar h4 {
            color: #ffc107;
        }
        .sidebar a {
            color: white;
            text-decoration: none;
            display: block;
            margin: 10px 0;
        }
        .sidebar a:hover {
            text-decoration: underline;
        }
        .content {
            flex-grow: 1;
            padding: 40px;
        }
    </style>
</head>
<body>

    <div class="sidebar">
        <h4>Casa LED</h4>
        <a href="dashboard.jsp">Dashboard</a>
        <a href="productos.jsp">Productos</a>
        <a href="categorias.jsp">Categorías</a>
        <a href="clientes.jsp">Clientes</a>
        <a href="proveedores.jsp">Proveedores</a>
        <a href="ventas.jsp">Ventas</a>
        <a href="usuarios.jsp">Usuarios</a>
        <a href="personales.jsp">Personales</a>
        <a href="#">Cerrar sesión</a>
    </div>

    <div class="content">

        <h2 class="mb-4"><%= modoEdicion ? "Editar Proveedor" : "Agregar Nuevo Proveedor" %></h2>

        <form action="proveedorcontrolador.jsp?accion=<%= modoEdicion ? "actualizar" : "insertar" %>" method="post" class="row g-3">
            <% if (modoEdicion) { %>
                <input type="hidden" name="id" value="<%= editarId %>">
            <% } %>

            <div class="col-md-6">
                <label class="form-label">Nombre</label>
                <input type="text" name="nombre" class="form-control" required value="<%= nombre %>">
            </div>

            <div class="col-md-6">
                <label class="form-label">RUC</label>
                <input type="text" name="ruc" class="form-control" required value="<%= ruc %>">
            </div>

            <div class="col-12">
                <button type="submit" class="btn btn-<%= modoEdicion ? "warning" : "primary" %>">
                    <%= modoEdicion ? "Actualizar" : "Guardar" %>
                </button>
                <% if (modoEdicion) { %>
                    <a href="proveedores.jsp" class="btn btn-secondary">Cancelar</a>
                <% } %>
            </div>
        </form>

        <hr class="my-5">

        <h3>Listado de Proveedores</h3>

        <form method="get" class="row g-3 mb-3">
            <div class="col-md-6">
                <input type="text" name="buscar" class="form-control" placeholder="Buscar por nombre..." value="<%= filtroNombre != null ? filtroNombre : "" %>">
            </div>
            <div class="col-md-2">
                <button class="btn btn-dark">Buscar</button>
            </div>
            <div class="col-md-2">
                <a href="proveedores.jsp" class="btn btn-secondary">Limpiar</a>
            </div>
        </form>

        <table class="table table-striped">
            <thead class="table-dark">
                <tr>
                    <th>Nombre</th>
                    <th>RUC</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <%
                String query = "SELECT * FROM proveedores";
                if (filtroNombre != null && !filtroNombre.trim().isEmpty()) {
                    query += " WHERE LOWER(nombre) LIKE LOWER(?)";
                }
                query += " ORDER BY id DESC";

                PreparedStatement ps = conn.prepareStatement(query);
                if (filtroNombre != null && !filtroNombre.trim().isEmpty()) {
                    ps.setString(1, "%" + filtroNombre + "%");
                }
                ResultSet rs = ps.executeQuery();
                while (rs.next()) {
                %>
                    <tr>
                        <td><%= rs.getString("nombre") %></td>
                        <td><%= rs.getString("ruc") %></td>
                        <td>
                            <a href="proveedores.jsp?editar=<%= rs.getInt("id") %>" class="btn btn-sm btn-outline-warning">Editar</a>
                            <a href="proveedorcontrolador.jsp?accion=eliminar&id=<%= rs.getInt("id") %>" 
                               class="btn btn-sm btn-outline-danger"
                               onclick="return confirm('¿Deseás eliminar este proveedor?');">Eliminar</a>
                        </td>
                    </tr>
                <%
                }
                rs.close();
                ps.close();
                %>
            </tbody>
        </table>

    </div>

</body>
</html>
