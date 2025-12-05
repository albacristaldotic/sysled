<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.isEmpty()) {
        response.sendRedirect("personales.jsp"); // Si no hay id, redirigir a la lista
        return;
    }

    int id = Integer.parseInt(idStr);
    String nombre = "";
    String documento = "";
    String email = "";
    String telefono = "";
    String direccion = "";
    String rol = "";

    try {
        Connection conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/proyecto2025", "postgre", "123");
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM personales WHERE id = ?");
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            nombre = rs.getString("nombre");
            documento = rs.getString("documento");
            email = rs.getString("email");
            telefono = rs.getString("telefono");
            direccion = rs.getString("direccion");
            rol = rs.getString("rol");
        } else {
            // Si no encontró el registro, redirigir
            response.sendRedirect("personales.jsp");
            return;
        }

        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error al cargar personal: " + e.getMessage() + "</div>");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title>Editar Personal - CASA LED</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
  <style>
    body {
      display: flex;
      min-height: 100vh;
      background-color: #f8f9fa;
      margin: 0;
    }
    .sidebar {
      width: 240px;
      background-color: #343a40;
      padding: 20px;
      color: white;
      height: 100vh;
      position: fixed;
      top: 0;
      left: 0;
      overflow-y: auto;
    }
    .sidebar h4 {
      color: #ffc107;
      margin-bottom: 1rem;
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
      margin-left: 240px;
      flex-grow: 1;
      padding: 40px 30px;
      max-width: 800px;
      width: 100%;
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
    <jsp:include page="navbar.jsp" />

    <h1>Editar Personal</h1>

    <form action="personalcontrolador.jsp" method="post" novalidate>
      <input type="hidden" name="id" value="<%= id %>" />
      <input type="hidden" name="accion" value="actualizar" />

      <div class="mb-3">
        <label for="nombre" class="form-label">Nombre <span class="text-danger">*</span></label>
        <input
          type="text"
          class="form-control"
          id="nombre"
          name="nombre"
          value="<%= nombre %>"
          required
          minlength="3"
          placeholder="Ingrese nombre completo"
        >
        <div class="invalid-feedback">
          Por favor ingresa un nombre válido (mínimo 3 caracteres).
        </div>
      </div>

      <div class="mb-3">
        <label for="documento" class="form-label">Documento</label>
        <input
          type="text"
          class="form-control"
          id="documento"
          name="documento"
          value="<%= documento %>"
          pattern="[0-9]+"
          title="Solo números, sin espacios ni símbolos."
          placeholder="Documento (solo números)"
        >
      </div>

      <div class="mb-3">
        <label for="email" class="form-label">Email</label>
        <input
          type="email"
          class="form-control"
          id="email"
          name="email"
          value="<%= email %>"
          placeholder="ejemplo@dominio.com"
        >
        <div class="invalid-feedback">
          Por favor ingresa un email válido.
        </div>
      </div>

      <div class="mb-3">
        <label for="telefono" class="form-label">Teléfono</label>
        <input
          type="tel"
          class="form-control"
          id="telefono"
          name="telefono"
          value="<%= telefono %>"
          placeholder="Ej: 0981234567"
          pattern="[\d\s\+\-]{7,15}"
          title="7 a 15 dígitos, puede incluir espacios, + y guiones."
        >
      </div>

      <div class="mb-3">
        <label for="direccion" class="form-label">Dirección</label>
        <input
          type="text"
          class="form-control"
          id="direccion"
          name="direccion"
          value="<%= direccion %>"
          placeholder="Dirección completa"
        >
      </div>

      <div class="mb-3">
        <label for="rol" class="form-label">Rol <span class="text-danger">*</span></label>
        <select
          id="rol"
          name="rol"
          class="form-select"
          required
        >
          <option value="">-- Seleccione un rol --</option>
          <option value="Administrador" <%= "Administrador".equals(rol) ? "selected" : "" %>>Administrador</option>
          <option value="Vendedor" <%= "Vendedor".equals(rol) ? "selected" : "" %>>Vendedor</option>
          <option value="Técnico" <%= "Técnico".equals(rol) ? "selected" : "" %>>Técnico</option>
          <option value="Soporte" <%= "Soporte".equals(rol) ? "selected" : "" %>>Soporte</option>
        </select>
        <div class="invalid-feedback">Seleccione un rol.</div>
      </div>

      <button type="submit" class="btn btn-primary">Guardar Cambios</button>
      <a href="personales.jsp" class="btn btn-secondary">Cancelar</a>
    </form>
  </div>

  <script>
    // Validación Bootstrap
    (function () {
      'use strict'
      const forms = document.querySelectorAll('form')
      Array.from(forms).forEach(form => {
        form.addEventListener('submit', event => {
          if (!form.checkValidity()) {
            event.preventDefault()
            event.stopPropagation()
          }
          form.classList.add('was-validated')
        }, false)
      })
    })()
  </script>
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
