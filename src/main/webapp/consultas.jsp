<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%@ include file="navbar.jsp" %>
<%@ include file="sidebar.jsp" %>

<!DOCTYPE html>
<html>
<head>
    <title>Consultas Recibidas - CASA LED</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
            padding-top: 56px;
            padding-left: 220px;
        }

        #content {
            padding: 30px;
        }

        .card {
            border-radius: 10px;
            box-shadow: 0 3px 8px rgba(0, 0, 0, 0.1);
        }

        .card-header {
            background-color: #134A8B;
            color: white;
            font-weight: bold;
        }

        .table thead {
            background-color: #0f3a6e;
            color: white;
        }

        .verificada {
            background-color: #d4edda !important;
        }

        .btn-sm {
            font-size: 0.8rem;
        }
    </style>
</head>
<body>

<div id="content" class="container-fluid">
    <h3><i class="fas fa-inbox"></i> Consultas de Clientes</h3>
    <hr>

    <div class="card">
        <div class="card-header">Listado de Consultas</div>
        <div class="card-body table-responsive">
            <table class="table table-bordered table-hover">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nombre</th>
                        <th>Correo</th>
                        <th>Mensaje</th>
                        <th>Fecha</th>
                        <th>Estado</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try {
                        PreparedStatement ps = conn.prepareStatement("SELECT * FROM consultas ORDER BY fecha DESC");
                        ResultSet rs = ps.executeQuery();
                        while (rs.next()) {
                            String estado = rs.getString("estado");
                            boolean verificada = "verificada".equalsIgnoreCase(estado);
                %>
                    <tr class="<%= verificada ? "verificada" : "" %>">
                        <td><%= rs.getInt("id") %></td>
                        <td><%= rs.getString("nombre") %></td>
                        <td><%= rs.getString("correo") %></td>
                        <td><%= rs.getString("mensaje") %></td>
                        <td><%= rs.getDate("fecha") %></td>
                        <td><%= estado %></td>
                        <td>
                            <div class="btn-group btn-group-sm">
                                <% if (!verificada) { %>
                                <a href="consultasControlador.jsp?accion=verificar&id=<%= rs.getInt("id") %>" 
                                   class="btn btn-success" title="Marcar como verificada">
                                   <i class="fa fa-check"></i>
                                </a>
                                <% } %>
                                <a href="consultasControlador.jsp?accion=eliminar&id=<%= rs.getInt("id") %>" 
                                   class="btn btn-danger" 
                                   onclick="return confirm('¿Estás seguro de eliminar esta consulta?');">
                                   <i class="fa fa-trash"></i>
                                </a>
                            </div>
                        </td>
                    </tr>
                <%
                        }
                        rs.close();
                        ps.close();
                    } catch (Exception e) {
                %>
                    <tr>
                        <td colspan="7" class="text-danger text-center">Error: <%= e.getMessage() %></td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>
