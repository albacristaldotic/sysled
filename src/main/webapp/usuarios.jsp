<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, javax.naming.*, javax.sql.DataSource" %>
<%
    // Obtener datos de la sesión
    String rol = (String) session.getAttribute("user_role");
    String nombre = (String) session.getAttribute("nombre");
    if (nombre == null) {
        nombre = (String) session.getAttribute("user_name");
    }
    if (nombre == null) {
        nombre = "Usuario";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de Usuarios - SYSLED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.5/css/dataTables.bootstrap5.min.css">
    
    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            display: flex;
            min-height: 100vh;
            background-color: #f5f5f5;
        }

        /* Sidebar */
        #sidebar {
            width: 260px;
            background: linear-gradient(180deg, #0d6efd 0%, #0b5ed7 100%);
            color: white;
            height: 100vh;
            position: fixed;
            transition: all 0.3s;
            overflow-y: auto;
            z-index: 1000;
            padding: 0;
            box-shadow: 2px 0 10px rgba(0,0,0,0.1);
        }

        #sidebar .sidebar-header {
            padding: 1.5rem 1rem;
            border-bottom: 1px solid rgba(255,255,255,0.1);
            text-align: center;
        }

        #sidebar .sidebar-header h4 {
            margin: 0;
            font-weight: 700;
        }

        #sidebar .nav-item {
            border-bottom: 1px solid rgba(255,255,255,0.05);
        }

        #sidebar a {
            color: white;
            text-decoration: none;
            transition: all 0.3s;
        }

        #sidebar .nav-link {
            padding: 12px 20px;
            display: flex;
            align-items: center;
            font-size: 0.95rem;
        }

        #sidebar .nav-link.active {
            background-color: rgba(255,255,255,0.15);
            border-left: 4px solid #fff;
            font-weight: 600;
        }

        #sidebar .nav-link:hover {
            background-color: rgba(255,255,255,0.1);
            color: #fff;
        }

        #sidebar .nav-link i {
            width: 20px;
            margin-right: 10px;
            text-align: center;
        }

        .btn-toggle {
            background: none;
            border: none;
            color: white;
            width: 100%;
            text-align: left;
            padding: 15px 20px;
            font-weight: 600;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 0.95rem;
            transition: all 0.3s;
        }

        .btn-toggle:hover {
            background-color: rgba(255,255,255,0.1);
        }

        .btn-toggle .icon {
            transition: transform 0.3s ease;
            font-size: 0.8rem;
        }

        .btn-toggle:not(.collapsed) .icon {
            transform: rotate(0deg);
        }

        .btn-toggle.collapsed .icon {
            transform: rotate(-90deg);
        }

        .btn-toggle div {
            display: flex;
            align-items: center;
        }

        ul.submenu {
            list-style: none;
            padding: 0;
            margin: 0;
            background-color: rgba(0,0,0,0.1);
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.3s ease;
        }

        ul.submenu.show {
            max-height: 500px;
        }

        ul.submenu .nav-link {
            padding: 10px 20px 10px 50px;
            font-size: 0.9rem;
            border-left: 4px solid transparent;
        }

        ul.submenu .nav-link:hover {
            background-color: rgba(255,255,255,0.05);
        }

        ul.submenu .nav-link.active {
            background-color: rgba(255,255,255,0.1);
            border-left: 4px solid #fff;
        }

        /* Content */
        #content {
            margin-left: 260px;
            padding: 20px;
            flex: 1;
            transition: margin-left 0.3s;
            width: calc(100% - 260px);
        }

        .user-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 25px;
            background: linear-gradient(120deg, #134A8B, #3498db);
            color: white;
            border-radius: 12px;
            margin-bottom: 25px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .user-details {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .rol-badge {
            padding: 6px 15px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            background-color: rgba(255,255,255,0.2);
            backdrop-filter: blur(10px);
        }

        .admin-badge { background-color: rgba(243, 156, 18, 0.8); }
        .user-badge { background-color: rgba(52, 152, 219, 0.8); }

        .card {
            border-radius: 12px;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid rgba(0,0,0,0.05);
            margin-bottom: 25px;
        }

        .card-header {
            background: linear-gradient(135deg, #134A8B, #3498db);
            color: white;
            border-radius: 12px 12px 0 0;
            padding: 20px;
            font-weight: 600;
            font-size: 1.2rem;
        }

        /* TABLA CON HEADER AZUL DEL PROYECTO */
        .table-custom thead th {
            background: linear-gradient(135deg, #134A8B, #3498db) !important;
            color: white !important;
            border: none;
            padding: 12px 8px;
            font-weight: 600;
            text-align: center;
        }

        .table-custom tbody td {
            padding: 10px 8px;
            vertical-align: middle;
            border-color: #e9ecef;
        }

        .table-hover tbody tr:hover {
            background-color: rgba(19, 74, 139, 0.05);
            transform: translateY(-1px);
            transition: all 0.3s ease;
        }

        .btn-action {
            margin: 2px;
            padding: 6px 10px;
            font-size: 0.8rem;
        }

        .input-group-text {
            background-color: #e9ecef;
            border: 1px solid #ced4da;
        }

        .loading {
            text-align: center;
            padding: 20px;
            color: #6c757d;
        }

        /* Botones con colores del proyecto */
        .btn-outline-primary {
            border-color: #134A8B;
            color: #134A8B;
        }

        .btn-outline-primary:hover {
            background-color: #134A8B;
            border-color: #134A8B;
            color: white;
        }

        .btn-outline-info {
            border-color: #3498db;
            color: #3498db;
        }

        .btn-outline-info:hover {
            background-color: #3498db;
            border-color: #3498db;
            color: white;
        }

        .btn-outline-danger {
            border-color: #dc3545;
            color: #dc3545;
        }

        .btn-outline-danger:hover {
            background-color: #dc3545;
            border-color: #dc3545;
            color: white;
        }

        .password-container {
            position: relative;
        }

        .password-toggle {
            position: absolute;
            right: 10px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            z-index: 5;
        }

        /* Responsive */
        @media (max-width: 768px) {
            #sidebar {
                width: 100%;
                height: auto;
                position: relative;
            }
            
            #content {
                margin-left: 0;
                width: 100%;
            }
            
            .btn-action {
                padding: 4px 6px;
                font-size: 0.7rem;
            }
        }
    </style>
</head>
<body>

  <!-- Sidebar integrado directamente -->
  <div id="sidebar">
    <div class="sidebar-header">
      <h4><i class="fas fa-lightbulb me-2"></i>SYSLED</h4>
      <small class="text-light">Sistema de Gestión</small>
    </div>
    
    <nav class="nav flex-column">
      <!-- Dashboard -->
      <div class="nav-item">
        <a href="dashboard.jsp" class="nav-link">
          <i class="fas fa-tachometer-alt"></i>
          <span>Dashboard</span>
        </a>
      </div>

      <!-- Referenciales -->
      <div class="nav-item">
        <button class="btn-toggle" data-bs-toggle="collapse" data-bs-target="#submenuReferenciales" aria-expanded="true" aria-controls="submenuReferenciales">
          <div>
            <i class="fas fa-folder-open me-2"></i>
            <span>Referenciales</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse show" id="submenuReferenciales">
          <li class="nav-item"><a href="categorias.jsp" class="nav-link"><i class="fas fa-tags"></i> <span>Categorías</span></a></li>
          <li class="nav-item"><a href="productos.jsp" class="nav-link"><i class="fas fa-box-open"></i> <span>Productos</span></a></li>
          <li class="nav-item"><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
          <li class="nav-item"><a href="usuarios.jsp" class="nav-link active"><i class="fas fa-user-cog"></i> <span>Usuarios</span></a></li>
        </ul>
      </div>

      <!-- Procesos -->
      <div class="nav-item">
        <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuProcesos" aria-expanded="false" aria-controls="submenuProcesos">
          <div>
            <i class="fas fa-cogs me-2"></i>
            <span>Procesos</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse" id="submenuProcesos">
          <li class="nav-item"><a href="compras.jsp" class="nav-link"><i class="fas fa-shopping-cart"></i> <span>Compras</span></a></li>
          <li class="nav-item"><a href="ventas.jsp" class="nav-link"><i class="fas fa-cash-register"></i> <span>Ventas</span></a></li>
          <li class="nav-item"><a href="ajustarStock.jsp" class="nav-link"><i class="fas fa-exchange-alt"></i> <span>Ajustes de Stock</span></a></li>
        </ul>
      </div>

      <!-- Reportes -->
      <div class="nav-item">
        <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuReportes" aria-expanded="false" aria-controls="submenuReportes">
          <div>
            <i class="fas fa-chart-bar me-2"></i>
            <span>Reportes</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse" id="submenuReportes">
          <li class="nav-item"><a href="reporteCompras.jsp" class="nav-link"><i class="fas fa-file-invoice-dollar"></i> <span>Reporte Compras</span></a></li>
          <li class="nav-item"><a href="reporteVentas.jsp" class="nav-link"><i class="fas fa-chart-line"></i> <span>Reporte Ventas</span></a></li>
          <li class="nav-item"><a href="reporteInventario.jsp" class="nav-link"><i class="fas fa-history"></i> <span>Reporte Inventario</span></a></li>
        </ul>
      </div>
    </nav>

    <!-- Información del usuario en el sidebar -->
    <div class="p-3 border-top border-light border-opacity-10">
      <div class="d-flex align-items-center">
        <div class="flex-grow-1">
          <small class="text-light opacity-75">Conectado como:</small>
          <div class="fw-bold"><%= nombre %></div>
        </div>
      </div>
    </div>
  </div>

  <!-- Contenido principal -->
  <div id="content">
    <!-- Navbar superior -->
    <div class="user-info">
      <div class="user-details">
        <div class="user-avatar">
          <i class="fas fa-user-circle fa-2x"></i>
        </div>
        <div>
          <div class="fw-bold fs-5"><%= nombre %></div>
          <div class="opacity-75">Gestión de Usuarios</div>
        </div>
        
      </div>
      <a href="logout.jsp" class="btn btn-light btn-sm">
        <i class="fas fa-sign-out-alt me-1"></i> Cerrar sesión
      </a>
    </div>

    <!-- Mensajes de alerta -->
    <div id="mensaje" class="alert alert-dismissible fade show" style="display: none;">
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        <span id="mensajeTexto"></span>
    </div>

    <!-- Gestión de Usuarios -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-user-cog me-2"></i>Gestión de Usuarios</span>
            <div>
                <button class="btn btn-light btn-sm" data-bs-toggle="modal" data-bs-target="#modalUsuario" id="btnNuevo">
                    <i class="fas fa-plus me-1"></i> Nuevo Usuario
                </button>
                <a href="ReporteUsuariosPDF" class="btn btn-danger btn-sm" target="_blank">
                    <i class="fas fa-file-pdf me-1"></i> Reporte General
                </a>
            </div>
        </div>
        
        <div class="card-body">
            <div class="table-responsive">
                <!-- TABLA CON HEADER AZUL DEL PROYECTO -->
                <table id="tablaUsuarios" class="table table-hover table-striped table-custom">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Usuario</th>
                            <th>Rol</th>
                            <th width="150">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaUsuariosBody"></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal Usuario -->
<div class="modal fade" id="modalUsuario" tabindex="-1" aria-labelledby="modalUsuarioLabel" aria-hidden="true">
    <div class="modal-dialog">
        <form id="formUsuario" class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalUsuarioLabel">Nuevo Usuario</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="campo" id="campo" value="guardar">
                <input type="hidden" name="id" id="id">

                <div class="mb-3">
                    <label for="username" class="form-label">Nombre de Usuario <span class="text-danger">*</span></label>
                    <input type="text" class="form-control" name="username" id="username" required 
                           pattern="[a-zA-Z0-9_]{4,50}" title="Mínimo 4 caracteres, solo letras, números y guiones bajos">
                    <div class="form-text">Mínimo 4 caracteres, solo letras, números y guiones bajos</div>
                </div>

                <div class="mb-3">
                    <label for="rol" class="form-label">Rol <span class="text-danger">*</span></label>
                    <select class="form-control" name="rol" id="rol" required>
                        <option value="">Seleccione un rol</option>
                        <option value="admin">Administrador</option>
                        <option value="usuario">Usuario</option>
                    </select>
                </div>

                <div class="mb-3 password-container">
                    <label for="password" class="form-label">Contraseña <span id="passwordRequired" class="text-danger">*</span></label>
                    <input type="password" class="form-control" name="password" id="password" 
                           autocomplete="new-password" minlength="6" required>
                    <i class="fas fa-eye password-toggle" id="togglePassword"></i>
                    <div class="form-text">Mínimo 6 caracteres</div>
                </div>

                <div class="mb-3 password-container">
                    <label for="confirm_password" class="form-label">Confirmar Contraseña <span class="text-danger">*</span></label>
                    <input type="password" class="form-control" name="confirm_password" id="confirm_password" 
                           autocomplete="new-password" minlength="6" required>
                    <i class="fas fa-eye password-toggle" id="toggleConfirmPassword"></i>
                </div>
            </div>
            <div class="modal-footer">
                <button type="submit" class="btn btn-success" id="btnGuardar">
                    <i class="fas fa-save me-1"></i> Guardar
                </button>
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i> Cancelar
                </button>
            </div>
        </form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>

<script>
    function listarUsuarios() {
        $.get("usuarioscontrolador.jsp", { campo: "listar" }, function(data) {
            $("#tablaUsuariosBody").html(data);
        });
    }

    function mostrarMensaje(texto, tipo = "success") {
        $("#mensaje").removeClass("alert-success alert-danger alert-warning")
                     .addClass("alert-" + tipo)
                     .find("#mensajeTexto").text(texto);
        $("#mensaje").fadeIn();
        setTimeout(() => { $("#mensaje").fadeOut(); }, 5000);
    }

    function editarUsuario(id, username, rol) {
        $("#campo").val("modificar");
        $("#id").val(id);
        $("#username").val(username);
        $("#rol").val(rol);
        $("#password, #confirm_password").prop('required', false);
        $("#passwordRequired").hide();
        $("#modalUsuarioLabel").text("Editar Usuario");
        new bootstrap.Modal(document.getElementById('modalUsuario')).show();
    }

    function eliminarUsuario(id) {
        if (confirm("¿Está seguro que desea eliminar este usuario?")) {
            $.post("usuarioscontrolador.jsp", { campo: "eliminar", id: id }, function(res) {
                if (res.trim() === "ok") {
                    listarUsuarios();
                    mostrarMensaje("Usuario eliminado exitosamente.");
                } else {
                    mostrarMensaje("Error al eliminar: " + res, "danger");
                }
            });
        }
    }

    // Función para imprimir usuario individual
    function imprimirUsuario(id) {
        window.open('ReporteUsuariosPDF?id=' + id, '_blank');
    }

    // Función para toggle de contraseñas
    function setupPasswordToggle() {
        $("#togglePassword").click(function() {
            const field = $("#password");
            const icon = $(this);
            const type = field.attr("type") === "password" ? "text" : "password";
            field.attr("type", type);
            icon.toggleClass("fa-eye fa-eye-slash");
        });

        $("#toggleConfirmPassword").click(function() {
            const field = $("#confirm_password");
            const icon = $(this);
            const type = field.attr("type") === "password" ? "text" : "password";
            field.attr("type", type);
            icon.toggleClass("fa-eye fa-eye-slash");
        });
    }

    function validarFormulario() {
        let username = $("#username").val().trim();
        let password = $("#password").val();
        let confirm_password = $("#confirm_password").val();
        let rol = $("#rol").val();
        let esNuevo = $("#campo").val() === "guardar";

        if (!/^[a-zA-Z0-9_]{4,50}$/.test(username)) {
            mostrarMensaje("Nombre de usuario inválido. Solo se permiten letras, números y guiones bajos (mínimo 4 caracteres).", "danger");
            return false;
        }

        if ((esNuevo || password.length > 0) && password.length < 6) {
            mostrarMensaje("La contraseña debe tener al menos 6 caracteres.", "danger");
            return false;
        }

        if (password !== confirm_password) {
            mostrarMensaje("Las contraseñas no coinciden.", "danger");
            return false;
        }

        if (!rol) {
            mostrarMensaje("Debe seleccionar un rol.", "danger");
            return false;
        }

        return true;
    }

    $(document).ready(function() {
        listarUsuarios();
        setupPasswordToggle();

        // Inicializar DataTable SIN search y show entries
        $('#tablaUsuarios').DataTable({
            language: {
                url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
            },
            pageLength: 25,
            order: [[1, 'asc']],
            // Configuración para ocultar search y show entries
            dom: 'rtip',
            searching: false,
            lengthChange: false,
            info: true,
            paging: true
        });

        $("#btnNuevo").click(function() {
            $("#formUsuario")[0].reset();
            $("#campo").val("guardar");
            $("#password, #confirm_password").prop('required', true);
            $("#passwordRequired").show();
            $("#modalUsuarioLabel").text("Nuevo Usuario");
        });

        $("#formUsuario").submit(function(e) {
            e.preventDefault();
            if (!validarFormulario()) return;
            
            $.post("usuarioscontrolador.jsp", $(this).serialize(), function(res) {
                if (res.includes("username_duplicado")) {
                    mostrarMensaje("El nombre de usuario ya está registrado.", "warning");
                } else if (res.trim() === "ok") {
                    $("#modalUsuario").modal("hide");
                    listarUsuarios();
                    mostrarMensaje("Usuario guardado correctamente.");
                } else {
                    mostrarMensaje("Error: " + res, "danger");
                }
            });
        });

        $('#modalUsuario').on('hidden.bs.modal', function() {
            $("#formUsuario")[0].reset();
            $("#password, #confirm_password").prop('required', true);
            $("#passwordRequired").show();
        });
    });
</script>

</body>
</html>