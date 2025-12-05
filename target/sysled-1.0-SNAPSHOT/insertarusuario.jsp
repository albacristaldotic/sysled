<%-- 
    Document   : insertarusuario
    Created on : 08/06/2025, 10:20:33 AM
    Author     : User
--%>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    if (conn == null || conn.isClosed()) {
        response.sendRedirect("error.jsp?mensaje=No hay conexión a la base de datos");
        return;
    }

    boolean modoEdicion = false;
    String username = "";
    String rol = "user";
    int personal_id = 0;
    int usuarioId = 0;

    if (request.getParameter("id") != null) {
        try {
            modoEdicion = true;
            usuarioId = Integer.parseInt(request.getParameter("id"));
            String sql = "SELECT username, rol, personal_id FROM usuarios WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, usuarioId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                username = rs.getString("username");
                rol = rs.getString("rol");
                personal_id = rs.getInt("personal_id");
            } else {
                throw new Exception("Usuario no encontrado con ID: " + usuarioId);
            }
            rs.close();
            ps.close();
        } catch (Exception e) {
            request.setAttribute("mensaje", "Error al cargar usuario: " + e.getMessage());
            request.setAttribute("tipoMensaje", "danger");
            RequestDispatcher rd = request.getRequestDispatcher("usuarios.jsp");
            rd.forward(request, response);
            return;
        }
    }

    String mensaje = request.getParameter("mensaje");
    if (mensaje == null) mensaje = (String) request.getAttribute("mensaje");
    String tipoMensaje = request.getParameter("tipoMensaje");
    if (tipoMensaje == null) tipoMensaje = (String) request.getAttribute("tipoMensaje");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= modoEdicion ? "Editar Usuario" : "Nuevo Usuario" %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
    <style>
        .card { max-width: 600px; margin: 0 auto; }
    </style>
</head>
<body class="bg-light">
    <div class="container py-4">
        <div class="card shadow">
            <div class="card-header bg-primary text-white">
                <h3 class="mb-0">
                    <i class="bi bi-person-<%= modoEdicion ? "gear" : "plus" %>"></i>
                    <%= modoEdicion ? "Editar Usuario" : "Nuevo Usuario" %>
                </h3>
            </div>
            <div class="card-body">
                <% if (mensaje != null) { %>
                    <div class="alert alert-<%= tipoMensaje != null ? tipoMensaje : "info" %>">
                        <%= mensaje %>
                    </div>
                <% } %>
                <form action="usuarioscontrolador.jsp?accion=<%= modoEdicion ? "actualizar" : "insertar" %>" method="post">
                    <% if (modoEdicion) { %>
                        <input type="hidden" name="id" value="<%= usuarioId %>">
                    <% } %>
                    <div class="mb-3">
                        <label for="username" class="form-label">Nombre de usuario</label>
                        <input type="text" class="form-control" id="username" name="username" 
                               value="<%= username %>" required <%= modoEdicion ? "readonly" : "" %>>
                    </div>
                    <div class="mb-3">
                        <label for="password" class="form-label">Contraseña</label>
                        <input type="password" class="form-control" id="password" name="pwd" 
                               <%= modoEdicion ? "placeholder='Dejar en blanco para no cambiar'" : "required" %>>
                        <% if (modoEdicion) { %>
                            <div class="form-text">Dejar en blanco para mantener la contraseña actual</div>
                        <% } %>
                    </div>
                    <div class="mb-3">
                        <label for="rol" class="form-label">Rol</label>
                        <select class="form-select" id="rol" name="rol" required>
                            <option value="user" <%= "user".equals(rol) ? "selected" : "" %>>Usuario Normal</option>
                            <option value="admin" <%= "admin".equals(rol) ? "selected" : "" %>>Administrador</option>
                        </select>
                    </div>
                    <div class="mb-4">
                        <label for="personal_id" class="form-label">Personal Asociado</label>
                        <select class="form-select" id="personal_id" name="personal_id" required>
                            <option value="">Seleccionar personal...</option>
                            <%
                                try {
                                    String sql = "SELECT id, nombre FROM personales ORDER BY nombre";
                                    Statement st = conn.createStatement();
                                    ResultSet rs = st.executeQuery(sql);
                                    while (rs.next()) {
                                        int idPersonal = rs.getInt("id");
                                        String nombreCompleto = rs.getString("nombre");
                            %>
                                        <option value="<%= idPersonal %>" 
                                                <%= idPersonal == personal_id ? "selected" : "" %>>
                                            <%= nombreCompleto %>
                                        </option>
                            <%
                                    }
                                    rs.close();
                                    st.close();
                                } catch (SQLException e) {
                            %>
                                    <option value="">Error al cargar personales</option>
                            <%
                                }
                            %>
                        </select>
                        <div class="form-text">Seleccione el empleado asociado a este usuario</div>
                    </div>
                    <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                        <a href="usuarios.jsp" class="btn btn-secondary me-md-2">
                            <i class="bi bi-arrow-left"></i> Cancelar
                        </a>
                        <button type="submit" class="btn btn-primary">
                            <i class="bi bi-save"></i> <%= modoEdicion ? "Actualizar" : "Guardar" %>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>