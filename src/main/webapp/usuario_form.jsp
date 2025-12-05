<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ include file="conexion.jsp" %>

<%
    String idStr = request.getParameter("id");
    int id = 0;
    String username = "";
    String password = "";
    String rol = "";
    int personal_id = 0;

    if(idStr != null && !idStr.isEmpty()) {
        id = Integer.parseInt(idStr);

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/tu_base", "usuario", "clave");

            String sql = "SELECT username, password, rol, personal_id FROM usuarios WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if(rs.next()) {
                username = rs.getString("username");
                password = rs.getString("password");
                rol = rs.getString("rol");
                personal_id = rs.getInt("personal_id");
            }
        } catch(Exception e) {
            out.println("Error: " + e.getMessage());
        } finally {
            if(rs != null) rs.close();
            if(ps != null) ps.close();
            if(conn != null) conn.close();
        }
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8" />
    <title><%= (id > 0) ? "Editar Usuario" : "Nuevo Usuario" %></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" />
</head>
<body>
<div class="container mt-4">
    <h2><%= (id > 0) ? "Editar Usuario" : "Nuevo Usuario" %></h2>
    <form action="usuarioscontrolador.jsp" method="post">
        <input type="hidden" name="id" value="<%= id %>" />
        <div class="mb-3">
            <label for="username" class="form-label">Usuario</label>
            <input type="text" id="username" name="username" class="form-control" required value="<%= username %>" />
        </div>

        <div class="mb-3">
            <label for="password" class="form-label">Contraseña</label>
            <input type="password" id="password" name="password" class="form-control" <%= (id == 0) ? "required" : "" %> />
            <% if(id > 0) { %>
                <small class="text-muted">Dejar en blanco para no cambiar la contraseña</small>
            <% } %>
        </div>

        <div class="mb-3">
            <label for="rol" class="form-label">Rol</label>
            <select id="rol" name="rol" class="form-select" required>
                <option value="">-- Seleccione rol --</option>
                <option value="admin" <%= "admin".equals(rol) ? "selected" : "" %>>Administrador</option>
                <option value="user" <%= "user".equals(rol) ? "selected" : "" %>>Usuario</option>
            </select>
        </div>

        <div class="mb-3">
            <label for="personal_id" class="form-label">Personal</label>
            <select id="personal_id" name="personal_id" class="form-select" required>
                <option value="">-- Seleccione personal --</option>
                <%
                    Connection conn2 = null;
                    PreparedStatement ps2 = null;
                    ResultSet rs2 = null;
                    try {
                        Class.forName("org.postgresql.Driver");
                        conn2 = DriverManager.getConnection("jdbc:postgresql://localhost:5432/tu_base", "usuario", "clave");

                        ps2 = conn2.prepareStatement("SELECT id, nombre FROM personales ORDER BY nombre");
                        rs2 = ps2.executeQuery();

                        while(rs2.next()) {
                            int pid = rs2.getInt("id");
                            String pnombre = rs2.getString("nombre");
                %>
                    <option value="<%= pid %>" <%= (pid == personal_id) ? "selected" : "" %>><%= pnombre %></option>
                <%
                        }
                    } catch(Exception e) {
                        out.println("<option value=''>Error: " + e.getMessage() + "</option>");
                    } finally {
                        if(rs2 != null) rs2.close();
                        if(ps2 != null) ps2.close();
                        if(conn2 != null) conn2.close();
                    }
                %>
            </select>
        </div>

        <button type="submit" class="btn btn-success">Guardar</button>
        <a href="usuarios.jsp" class="btn btn-secondary">Cancelar</a>
    </form>
</div>
</body>
</html>
