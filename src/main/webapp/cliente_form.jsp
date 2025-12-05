<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
    String idStr = request.getParameter("id");
    int id = 0;
    String nombre = "";
    String documento = "";
    String email = "";
    String telefono = "";
    String direccion = "";

    if (idStr != null && !idStr.isEmpty()) {
        id = Integer.parseInt(idStr);
        try {
            Connection conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");
            PreparedStatement ps = conn.prepareStatement("SELECT * FROM clientes WHERE id = ?");
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                nombre = rs.getString("nombre");
                documento = rs.getString("documento");
                email = rs.getString("email");
                telefono = rs.getString("telefono");
                direccion = rs.getString("direccion");
            }
            rs.close();
            ps.close();
            conn.close();
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error al cargar cliente: " + e.getMessage() + "</div>");
        }
    }

    String success = request.getParameter("success");
%>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <title><%= (id == 0) ? "Agregar Cliente" : "Editar Cliente" %> - CASA LED</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
  <style>
    /* Sidebar azul bootstrap primary */
    #sidebar {
      width: 220px;
      height: 100vh;
      position: fixed;
      top: 0; left: 0;
      background-color: #0d6efd;
      color: white;
      padding: 1rem;
      overflow-y: auto;
      z-index: 1000;
    }

    #sidebar a {
      color: white;
      text-decoration: none;
      display: flex;
      align-items: center;
      padding: 0.5rem 0.75rem;
      border-radius: 0.375rem;
      margin-bottom: 0.25rem;
      font-weight: 500;
      transition: background-color 0.2s;
    }
    #sidebar a i {
      margin-right: 0.5rem;
      width: 20px;
      text-align: center;
    }
    #sidebar a:hover, #sidebar a.active {
      background-color: #0b5ed7;
      color: #fff;
      font-weight: 600;
    }

    /* Contenido al lado del sidebar */
    .content {
      margin-left: 220px;
      padding: 2.5rem 2rem;
      max-width: 900px;
      width: 100%;
      background: #f8f9fa;
      min-height: 100vh;
    }
  </style>
</head>
<body>

  <!-- Sidebar -->
  <div id="sidebar">
    <a href="dashboard.jsp" class="<%= request.getRequestURI().endsWith("dashboard.jsp") ? "active" : "" %>">
      <i class="fas fa-tachometer-alt"></i> Dashboard
    </a>
    <a href="productos.jsp" class="<%= request.getRequestURI().endsWith("productos.jsp") ? "active" : "" %>">
      <i class="fas fa-box-open"></i> Productos
    </a>
    <a href="categorias.jsp" class="<%= request.getRequestURI().endsWith("categorias.jsp") ? "active" : "" %>">
      <i class="fas fa-tags"></i> Categorías
    </a>
    <a href="clientes.jsp" class="<%= request.getRequestURI().endsWith("clientes.jsp") ? "active" : "" %>">
      <i class="fas fa-users"></i> Clientes
    </a>
    <a href="proveedores.jsp" class="<%= request.getRequestURI().endsWith("proveedores.jsp") ? "active" : "" %>">
      <i class="fas fa-truck"></i> Proveedores
    </a>
    <a href="ventas.jsp" class="<%= request.getRequestURI().endsWith("ventas.jsp") ? "active" : "" %>">
      <i class="fas fa-cash-register"></i> Ventas
    </a>
    <a href="usuarios.jsp" class="<%= request.getRequestURI().endsWith("usuarios.jsp") ? "active" : "" %>">
      <i class="fas fa-user-cog"></i> Usuarios
    </a>
    <a href="personales.jsp" class="<%= request.getRequestURI().endsWith("personales.jsp") ? "active" : "" %>">
      <i class="fas fa-id-badge"></i> Personal
    </a>
    <a href="#" onclick="return confirm('¿Cerrar sesión?');">
      <i class="fas fa-sign-out-alt"></i> Cerrar sesión
    </a>
  </div>

  <!-- Contenido principal -->
  <div class="content">
    <jsp:include page="navbar.jsp" />

    <h2 class="mb-4"><%= (id == 0) ? "Agregar Cliente" : "Editar Cliente" %></h2>

    <% if ("1".equals(success)) { %>
      <div class="alert alert-success" role="alert">
        Cliente <%= (id == 0) ? "agregado" : "actualizado" %> con éxito.
      </div>
    <% } %>

    <form action="cliente_save.jsp" method="post" novalidate class="needs-validation">
      <% if (id != 0) { %>
        <input type="hidden" name="id" value="<%= id %>" />
      <% } %>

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
          placeholder="Documento"
        >
        <div class="invalid-feedback">
          Por favor ingresa un documento válido (solo números).
        </div>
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
          title="Teléfono válido (7 a 15 dígitos, puede incluir espacios, + y guiones)."
        >
        <div class="invalid-feedback">
          Por favor ingresa un teléfono válido.
        </div>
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

      <button type="submit" class="btn btn-primary">
        <i class="fas fa-save me-1"></i>
        <%= (id == 0) ? "Agregar" : "Guardar Cambios" %>
      </button>
      <a href="clientes.jsp" class="btn btn-secondary ms-2">
        <i class="fas fa-arrow-left me-1"></i> Cancelar
      </a>
    </form>
  </div>

  <script>
    // Bootstrap validation
    (function () {
      'use strict'
      const forms = document.querySelectorAll('.needs-validation')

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
