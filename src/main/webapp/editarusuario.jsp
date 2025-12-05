<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%@ include file="navbar.jsp" %>

<%
    int id = Integer.parseInt(request.getParameter("id"));
    String username = "", password = "", rol = "", personal_id = "";

    try {
        String sql = "SELECT * FROM usuarios WHERE id = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            username = rs.getString("username");
            password = rs.getString("password");
            rol = rs.getString("rol");
            personal_id = rs.getString("personal_id");
        }
        rs.close();
        ps.close();
    } catch (Exception e) {
        out.println("<p class='text-danger'>Error al cargar datos del usuario: " + e.getMessage() + "</p>");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Editar Usuario</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" />
    <style>
        body {
            padding-top: 56px;
            padding-left: 220px;
            background-color: #f8f9fa;
        }
        #sidebar {
            width: 220px;
            background-color: #2c3e50;
            position: fixed;
            height: 100%;
            left: 0;
            top: 0;
        }
        #content {
            padding: 30px;
        }
        .card {
            border: none;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .card-header {
            background-color: #2c3e50;
            color: white;
            font-weight: bold;
            border-radius: 10px 10px 0 0;
        }
    </style>
</head>
<body>

<%@ include file="sidebar.jsp" %>

<div id="content">
    <div class="container">
        <div class="card">
            <div class="card-header">
                <i class="bi bi-pencil-square me-2"></i> Editar Usuario
            </div>
            <div class="card-body">
                <form action="usuarioscontrolador.jsp?accion=actualizar" method="post" class="needs-validation" novalidate>
                    <input type="hidden" name="id" value="<%= id %>">
                    <div class="row g-3">
                        <div class="col-md-3">
                            <label class="form-label">Username <span class="text-danger">*</span></label>
                            <input type="text" name="username" value="<%= username %>" class="form-control" required maxlength="30">
                            <div class="invalid-feedback">Ingrese un nombre de usuario válido.</div>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Password <span class="text-danger">*</span></label>
                            <input type="password" name="password" value="<%= password %>" class="form-control" required minlength="4" maxlength="20">
                            <div class="invalid-feedback">Ingrese una contraseña válida (mínimo 4 caracteres).</div>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Rol <span class="text-danger">*</span></label>
                            <select name="rol" class="form-select" required>
                                <option value="" disabled>Seleccione un rol</option>
                                <option value="admin" <%= rol.equals("admin") ? "selected" : "" %>>Administrador</option>
                                <option value="usuario" <%= rol.equals("usuario") ? "selected" : "" %>>Usuario</option>
                            </select>
                            <div class="invalid-feedback">Seleccione un rol válido.</div>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">Personal ID</label>
                            <input type="number" name="personal_id" value="<%= personal_id %>" class="form-control" min="1">
                        </div>
                    </div>
                    <div class="mt-4 d-flex justify-content-end">
                        <a href="usuarios.jsp" class="btn btn-secondary me-2"><i class="bi bi-arrow-left-circle"></i> Cancelar</a>
                        <button type="submit" class="btn btn-primary"><i class="bi bi-check-circle"></i> Actualizar</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Validación Bootstrap
    (function () {
        'use strict'
        var forms = document.querySelectorAll('.needs-validation')
        Array.prototype.slice.call(forms).forEach(function (form) {
            form.addEventListener('submit', function (event) {
                if (!form.checkValidity()) {
                    event.preventDefault()
                    event.stopPropagation()
                }
                form.classList.add('was-validated')
            }, false)
        })
    })()
</script>
</body>
</html>
