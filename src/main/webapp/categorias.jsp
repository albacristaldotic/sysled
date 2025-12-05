<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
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
    <title>Gestión de Categorías - SYSLED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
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

  <div id="sidebar">
    <div class="sidebar-header">
      <h4><i class="fas fa-lightbulb me-2"></i>SYSLED</h4>
      <small class="text-light">Sistema de Gestión</small>
    </div>
    
    <nav class="nav flex-column">
      <div class="nav-item">
        <a href="dashboard.jsp" class="nav-link">
          <i class="fas fa-tachometer-alt"></i>
          <span>Dashboard</span>
        </a>
      </div>

      <div class="nav-item">
        <button class="btn-toggle" data-bs-toggle="collapse" data-bs-target="#submenuReferenciales" aria-expanded="true" aria-controls="submenuReferenciales">
          <div>
            <i class="fas fa-folder-open me-2"></i>
            <span>Referenciales</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse show" id="submenuReferenciales">
          <li class="nav-item"><a href="categorias.jsp" class="nav-link active"><i class="fas fa-tags"></i> <span>Categorías</span></a></li>
          <li class="nav-item"><a href="productos.jsp" class="nav-link"><i class="fas fa-box-open"></i> <span>Productos</span></a></li>
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
          <li class="nav-item"><a href="usuarios.jsp" class="nav-link"><i class="fas fa-user-cog"></i> <span>Usuarios</span></a></li>
        </ul>
      </div>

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
          <li class="nav-item"><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
          <li class="nav-item"><a href="ajustarStock.jsp" class="nav-link"><i class="fas fa-exchange-alt"></i> <span>Ajustes de Stock</span></a></li>
        </ul>
      </div>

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

      <% if ("admin".equalsIgnoreCase(rol)) { %>
      <div class="nav-item">
        <a href="configuracion.jsp" class="nav-link">
          <i class="fas fa-cog"></i>
          <span>Configuración</span>
        </a>
      </div>
      <% } %>
    </nav>

    <div class="p-3 border-top border-light border-opacity-10">
      <div class="d-flex align-items-center">
        <div class="flex-grow-1">
          <small class="text-light opacity-75">Conectado como:</small>
          <div class="fw-bold"><%= nombre %></div>
        </div>
      </div>
    </div>
  </div>

  <div id="content">
    <div class="user-info">
      <div class="user-details">
        <div class="user-avatar">
          <i class="fas fa-user-circle fa-2x"></i>
        </div>
        <div>
          <div class="fw-bold fs-5"><%= nombre %></div>
          <div class="opacity-75">Gestión de Categorías</div>
        </div>
       
      </div>
      <a href="logout.jsp" class="btn btn-light btn-sm">
        <i class="fas fa-sign-out-alt me-1"></i> Cerrar sesión
      </a>
    </div>

    <div id="mensaje" class="alert alert-dismissible fade show" style="display: none;">
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        <span id="mensajeTexto"></span>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-tags me-2"></i>Gestión de Categorías</span>
            <div>
                <button class="btn btn-light btn-sm me-2" onclick="mostrarFormulario('nuevo')" id="btnNuevo">
                    <i class="fas fa-plus"></i> Nueva Categoría
                </button>
                <button class="btn btn-danger btn-sm" onclick="generarReporteGeneral()">
                    <i class="fas fa-file-pdf"></i> Reporte General
                </button>
            </div>
        </div>
        
        <div class="card-body">
            <div id="loadingMessage" class="loading">
                <i class="fas fa-spinner fa-spin me-2"></i>Cargando categorías...
            </div>
            <div class="table-responsive">
                <!-- TABLA CON HEADER AZUL DEL PROYECTO -->
                <table class="table table-hover table-striped table-custom">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombre</th>
                            <th>Código</th>
                            <th>Descripción</th>
                            <th width="180">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaCategorias"></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalCategoria" tabindex="-1" aria-labelledby="modalCategoriaLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalCategoriaLabel">Nueva Categoría</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="formCategoria">
                    <input type="hidden" id="id" name="id" value="">
                    <div class="mb-3">
                        <label for="nombre" class="form-label">Nombre <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="nombre" name="nombre" required autocomplete="off" maxlength="100">
                    </div>
                    <div class="mb-3">
                        <label for="codigo" class="form-label">Código <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="codigo" name="codigo" required autocomplete="off" maxlength="50">
                    </div>
                    <div class="mb-3">
                        <label for="descripcion" class="form-label">Descripción</label>
                        <textarea class="form-control" id="descripcion" name="descripcion" rows="3" maxlength="255"></textarea>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-success" onclick="guardarCategoria()">
                    <i class="fas fa-save me-1"></i> Guardar
                </button>
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i> Cancelar
                </button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    // Función para listar todas las categorías en la tabla
    function listarCategorias() {
        $('#loadingMessage').show();
        var timestamp = new Date().getTime();
        
        $.get('categoriaControlador.jsp?campo=listar&t=' + timestamp, function(data) {
            $('#tablaCategorias').html(data);
            $('#loadingMessage').hide();
        }).fail(function(xhr, status, error) {
            $('#loadingMessage').hide();
            console.error('Error al listar categorías:', error);
            mostrarMensaje('Error al cargar las categorías: ' + error, 'danger');
            $('#tablaCategorias').html('<tr><td colspan="5" class="text-center text-danger">Error al cargar las categorías</td></tr>');
        });
    }

    // Función para mostrar el formulario de nuevo/editar
    function mostrarFormulario(tipo, id = null) {
        $('#formCategoria')[0].reset();
        
        if (tipo === 'nuevo') {
            $('#modalCategoriaLabel').text('Nueva Categoría');
            $('#id').val('');
            mostrarModal();
        } else {
            $('#modalCategoriaLabel').text('Editar Categoría');
            cargarCategoria(id);
        }
    }

    // Función para mostrar el modal
    function mostrarModal() {
        const modal = new bootstrap.Modal(document.getElementById('modalCategoria'));
        modal.show();
    }

    // Función para cargar los datos de una categoría para edición
    function cargarCategoria(id) {
        $.post('categoriaControlador.jsp', { 
            campo: 'obtener', 
            id: id,
            t: new Date().getTime() 
        }, function(data) {
            const datos = data.trim().split('|');
            if (datos.length >= 4 && datos[0] !== 'error') {
                $('#id').val(datos[0]);
                $('#nombre').val(datos[1]);
                $('#codigo').val(datos[2]);
                $('#descripcion').val(datos[3]);
                mostrarModal();
            } else {
                mostrarMensaje('Error: Categoría no encontrada o datos incompletos. ID: ' + id, 'danger');
            }
        }).fail(function() {
            mostrarMensaje('Error de red al cargar la categoría.', 'danger');
        });
    }

    // Función para guardar (nuevo o editar) una categoría
    function guardarCategoria() {
        if (!$('#formCategoria')[0].checkValidity()) {
            $('#formCategoria')[0].reportValidity();
            return;
        }

        const id = $('#id').val();
        const campo = (id === '') ? 'guardar' : 'modificar';
        
        const formData = {
            campo: campo,
            id: id,
            nombre: $('#nombre').val(),
            codigo: $('#codigo').val(),
            descripcion: $('#descripcion').val()
        };
        
        $.post('categoriaControlador.jsp', formData, function(response) {
            const res = response.trim();
            if (res === 'ok') {
                const accion = (campo === 'guardar') ? 'creada' : 'actualizada';
                mostrarMensaje('Categoría ' + accion + ' correctamente');
                $('#modalCategoria').modal('hide');
                listarCategorias();
            } else if (res === 'codigo_duplicado') {
                mostrarMensaje('Error: El código de la categoría ya existe.', 'warning');
            } else {
                mostrarMensaje('Error al guardar: ' + res, 'danger');
            }
        }).fail(function() {
            mostrarMensaje('Error de red al guardar la categoría.', 'danger');
        });
    }

    // Función para editar categoría (para usar con los botones existentes)
    function editarCategoria(id, nombre, codigo, descripcion) {
        $('#id').val(id);
        $('#nombre').val(nombre);
        $('#codigo').val(codigo);
        $('#descripcion').val(descripcion);
        $('#modalCategoriaLabel').text('Editar Categoría');
        mostrarModal();
    }

    // Función para eliminar una categoría
    function eliminarCategoria(id) {
        if (confirm('¿Está seguro de eliminar esta categoría?')) {
            $.post('categoriaControlador.jsp', { 
                campo: 'eliminar', 
                id: id 
            }, function(response) {
                const res = response.trim();
                if (res === 'ok') {
                    mostrarMensaje('Categoría eliminada correctamente');
                    listarCategorias();
                } else {
                    mostrarMensaje('Error al eliminar: ' + res, 'danger');
                }
            }).fail(function() {
                mostrarMensaje('Error de red al intentar eliminar la categoría.', 'danger');
            });
        }
    }

    // Función para generar reporte general
    function generarReporteGeneral() {
        window.open('ReporteCategoriasPDF', '_blank');
    }

    // Función para generar reporte individual
    function imprimirCategoria(id) {
        if (id) {
            window.open('ReporteCategoriasPDF?id=' + id, '_blank');
        } else {
            mostrarMensaje('ID de categoría no válido', 'warning');
        }
    }

    // Función para mostrar mensajes temporales en la interfaz
    function mostrarMensaje(texto, tipo = 'success') {
        $('#mensaje').removeClass('alert-success alert-danger alert-warning alert-info')
                     .addClass('alert-' + tipo)
                     .find('#mensajeTexto').text(texto);
        $('#mensaje').fadeIn();
        setTimeout(() => { $('#mensaje').fadeOut(); }, 5000);
    }

    // Inicialización cuando la página carga
    $(document).ready(function() {
        listarCategorias();
        
        // Cerrar modal con escape key
        $(document).keydown(function(e) {
            if (e.key === 'Escape') {
                $('#modalCategoria').modal('hide');
            }
        });
    });
</script>

</body>
</html>