<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    request.setCharacterEncoding("UTF-8");

    String editarId = request.getParameter("editar");
    boolean modoEdicion = (editarId != null);
    int id = 0;
    int clienteId = 0;
    int usuarioId = 0;
    double total = 0.0;

    if (modoEdicion) {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM ventas WHERE id = ?");
        ps.setInt(1, Integer.parseInt(editarId));
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            id = rs.getInt("id");
            clienteId = rs.getInt("cliente_id");
            usuarioId = rs.getInt("usuario_id");
            total = rs.getDouble("total");
        }
        rs.close();
        ps.close();
    }

    // Para cargar lista de clientes y usuarios (para el select)
    Statement stmt = conn.createStatement();
    ResultSet rsClientes = stmt.executeQuery("SELECT id, nombre FROM clientes ORDER BY nombre");
    ResultSet rsUsuarios = stmt.executeQuery("SELECT id, username FROM usuarios ORDER BY username");
%>

<!DOCTYPE html>
<html>
<head>
    <title><%= modoEdicion ? "Editar Venta" : "Nueva Venta" %> - Casa LED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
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
    <h2><%= modoEdicion ? "Editar Venta" : "Nueva Venta" %></h2>

    <form action="ventacontrolador.jsp" method="post" class="row g-3">
        <input type="hidden" name="accion" value="<%= modoEdicion ? "actualizar" : "insertar" %>" />
        <% if (modoEdicion) { %>
            <input type="hidden" name="id" value="<%= id %>" />
        <% } %>

        <div class="col-md-4">
            <label for="cliente_id" class="form-label">Cliente</label>
            <select name="cliente_id" id="cliente_id" class="form-select" required>
                <option value="">Seleccione cliente</option>
                <%
                    rsClientes.beforeFirst();
                    while(rsClientes.next()) {
                        int cId = rsClientes.getInt("id");
                        String cNombre = rsClientes.getString("nombre");
                %>
                    <option value="<%= cId %>" <%= (cId == clienteId) ? "selected" : "" %>><%= cNombre %></option>
                <%
                    }
                    rsClientes.close();
                %>
            </select>
        </div>

        <div class="col-md-4">
            <label for="usuario_id" class="form-label">Usuario</label>
            <select name="usuario_id" id="usuario_id" class="form-select" required>
                <option value="">Seleccione usuario</option>
                <%
                    while(rsUsuarios.next()) {
                        int uId = rsUsuarios.getInt("id");
                        String uNombre = rsUsuarios.getString("username");
                %>
                    <option value="<%= uId %>" <%= (uId == usuarioId) ? "selected" : "" %>><%= uNombre %></option>
                <%
                    }
                    rsUsuarios.close();
                    stmt.close();
                %>
            </select>
        </div>

        <div class="col-md-4">
            <label for="total" class="form-label">Total</label>
            <input type="number" step="0.01" min="0" name="total" id="total" class="form-control" required value="<%= total %>" />
        </div>

        <div class="col-12">
            <button type="submit" class="btn btn-<%= modoEdicion ? "warning" : "primary" %>">
                <%= modoEdicion ? "Actualizar" : "Guardar" %>
            </button>
            <a href="ventas.jsp" class="btn btn-secondary">Cancelar</a>
        </div>
    </form>
</div>

</body>
</html>
