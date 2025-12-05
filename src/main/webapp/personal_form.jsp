<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    int id = 0;
    String nombre = "", email = "", telefono = "", documento = "", rol = "";

    if (idStr != null && !idStr.isEmpty()) {
        try {
            id = Integer.parseInt(idStr);
            Connection conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM personales WHERE id = ?");
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                nombre = rs.getString("nombre");
                email = rs.getString("email");
                telefono = rs.getString("telefono");
                documento = rs.getString("documento");
                rol = rs.getString("rol");
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error al cargar personal: " + e.getMessage() + "</div>");
        }
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8" />
    <title><%= (id > 0) ? "Editar Personal" : "Nuevo Personal" %> - CASA LED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" />
    <style>
        :root {
            --sidebar-width: 220px;
            --navbar-height: 56px;
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8f9fa;
            padding-top: var(--navbar-height);
            padding-left: var(--sidebar-width);
        }
        #content {
            padding: 30px;
        }
    </style>
</head>
<body>

<%@ include file="sidebar.jsp" %>
<%@ include file="navbar.jsp" %>

<div id="content">
    <div class="container">
        <h2 class="mb-4"><%= (id > 0) ? "Editar Personal" : "Nuevo Personal" %></h2>
        <form action="personalcontrolador.jsp" method="post" class="needs-validation" novalidate>
            <input type="hidden" name="id" value="<%= id %>"/>
            <input type="hidden" name="accion" value="<%= (id > 0) ? "editar" : "guardar" %>" />

            <div class="mb-3">
                <label for="nombre" class="form-label">Nombre <span class="text-danger">*</span></label>
                <input type="text" class="form-control" id="nombre" name="nombre" required maxlength="100" value="<%= nombre %>" />
                <div class="invalid-feedback">Por favor ingrese un nombre válido.</div>
            </div>

            <div class="mb-3">
                <label for="email" class="form-label">Email <span class="text-danger">*</span></label>
                <input type="email" class="form-control" id="email" name="email" required maxlength="100" value="<%= email %>" />
                <div class="invalid-feedback">Por favor ingrese un email válido.</div>
            </div>

            <div class="mb-3">
                <label for="telefono" class="form-label">Teléfono</label>
                <input type="text" class="form-control" id="telefono" name="telefono" maxlength="30" value="<%= telefono %>" />
            </div>

            <div class="mb-3">
                <label for="documento" class="form-label">Documento</label>
                <input type="text" class="form-control" id="documento" name="documento" maxlength="30" value="<%= documento %>" />
            </div>

            <div class="mb-3">
                <label for="rol" class="form-label">Rol</label>
                <input type="text" class="form-control" id="rol" name="rol" maxlength="50" value="<%= rol %>" />
            </div>

            <button type="submit" class="btn btn-primary"><i class="bi bi-save"></i> Guardar</button>
            <a href="personales.jsp" class="btn btn-secondary">Cancelar</a>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Bootstrap form validation
    (() => {
        'use strict';
        const forms = document.querySelectorAll('.needs-validation');
        Array.from(forms).forEach(form => {
            form.addEventListener('submit', e => {
                if (!form.checkValidity()) {
                    e.preventDefault();
                    e.stopPropagation();
                }
                form.classList.add('was-validated');
            }, false);
        });
    })();
</script>
</body>
</html>
