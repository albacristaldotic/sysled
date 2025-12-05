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
    <title>Gestión de Personal - SYSLED</title>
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

        /* BUSCADOR ESTÉTICO */
        .search-container {
            position: relative;
            width: 320px;
        }

        .search-input {
            width: 100%;
            padding: 10px 45px 10px 40px;
            border: 2px solid #e0e0e0;
            border-radius: 30px;
            font-size: 0.9rem;
            transition: all 0.3s ease;
            background-color: #fff;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .search-input:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 2px 12px rgba(52, 152, 219, 0.2);
        }

        .search-input::placeholder {
            color: #9e9e9e;
        }

        .search-icon {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #3498db;
            font-size: 1rem;
        }

        .search-clear {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: #9e9e9e;
            cursor: pointer;
            padding: 5px;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .search-clear:hover {
            color: #e74c3c;
            transform: translateY(-50%) scale(1.1);
        }

        .search-clear i {
            font-size: 0.9rem;
        }

        .result-counter {
            position: absolute;
            top: 100%;
            left: 0;
            right: 0;
            text-align: center;
            font-size: 0.8rem;
            color: #3498db;
            margin-top: 5px;
            opacity: 0.8;
            font-weight: 500;
        }

        /* Animación para el buscador */
        @keyframes pulse {
            0% { box-shadow: 0 2px 8px rgba(52, 152, 219, 0); }
            50% { box-shadow: 0 2px 15px rgba(52, 152, 219, 0.3); }
            100% { box-shadow: 0 2px 8px rgba(52, 152, 219, 0); }
        }

        .search-input:focus {
            animation: pulse 2s infinite;
        }

        /* Tooltip para el contador */
        .tooltip-container {
            position: relative;
            display: inline-block;
        }

        .tooltip-container:hover .tooltip-text {
            visibility: visible;
            opacity: 1;
        }

        .tooltip-text {
            visibility: hidden;
            width: 200px;
            background-color: #134A8B;
            color: #fff;
            text-align: center;
            border-radius: 6px;
            padding: 8px;
            position: absolute;
            z-index: 1;
            bottom: 125%;
            left: 50%;
            margin-left: -100px;
            opacity: 0;
            transition: opacity 0.3s;
            font-size: 0.8rem;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        .tooltip-text::after {
            content: "";
            position: absolute;
            top: 100%;
            left: 50%;
            margin-left: -5px;
            border-width: 5px;
            border-style: solid;
            border-color: #134A8B transparent transparent transparent;
        }

        /* Estado sin resultados */
        .no-results td {
            text-align: center;
            padding: 40px 20px !important;
            background-color: #f8f9fa;
        }

        .no-results i {
            font-size: 2rem;
            margin-bottom: 15px;
            color: #adb5bd;
        }

        .no-results .h5 {
            color: #6c757d;
            margin-bottom: 5px;
        }

        .no-results small {
            color: #adb5bd;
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
            
            .card-header > div {
                flex-direction: column;
                gap: 10px;
            }
            
            .search-container {
                width: 100%;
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
              <ul class="submenu collapse" id="submenuReferenciales">
          <li class="nav-item"><a href="categorias.jsp" class="nav-link"><i class="fas fa-tags"></i> <span>Categorías</span></a></li>
          <li class="nav-item"><a href="productos.jsp" class="nav-link"><i class="fas fa-box-open"></i> <span>Productos</span></a></li>
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
         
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
          <li class="nav-item"><a href="ajustarStock.jsp" class="nav-link"><i class="fas fa-exchange-alt"></i> <span>Ajustes de Inventario</span></a></li>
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
          <div class="opacity-75">Gestión de Personal</div>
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
            <span><i class="fas fa-id-badge me-2"></i>Gestión de Personal</span>
            <div class="d-flex align-items-center gap-3">
                <div class="search-container tooltip-container">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" 
                           class="form-control search-input" 
                           id="buscadorPersonal" 
                           placeholder="Buscar personal..."
                           autocomplete="off">
                    <button class="search-clear" onclick="limpiarBusqueda()" title="Limpiar búsqueda">
                        <i class="fas fa-times"></i>
                    </button>
                    <div id="resultCounter" class="result-counter"></div>
                    <div class="tooltip-text">
                        <strong>Consejos de búsqueda:</strong><br>
                        • Busca por nombre, apellido, CI o cargo<br>
                        • Presiona Enter para buscar<br>
                        • Haz clic en la X para limpiar
                    </div>
                </div>
                <button class="btn btn-light btn-sm" data-bs-toggle="modal" data-bs-target="#modalPersonal" id="btnNuevo">
                    <i class="fas fa-plus me-1"></i> Nuevo
                </button>
                <button class="btn btn-danger btn-sm" id="btnReporte" title="Generar reporte PDF">
                    <i class="fas fa-file-pdf"></i>
                </button>
            </div>
        </div>
        
        <div class="card-body">
            <div id="loadingMessage" class="loading" style="display: none;">
                <i class="fas fa-spinner fa-spin me-2"></i>Cargando personal...
            </div>
            <div class="table-responsive">
                <!-- TABLA CON HEADER AZUL DEL PROYECTO -->
                <table class="table table-hover table-striped table-custom">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombre</th>
                            <th>Apellido</th>
                            <th>CI</th>
                            <th>Correo</th>
                            <th>Teléfono</th>
                            <th>Cargo</th>
                            <th width="180">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaPersonal"></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal Personal -->
<div class="modal fade" id="modalPersonal" tabindex="-1" aria-labelledby="modalPersonalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <form id="formPersonal" class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalPersonalLabel">Nuevo Personal</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="accion" id="accion" value="guardar">
                <input type="hidden" name="id" id="id">

                <div class="mb-3">
                    <label for="nombre" class="form-label">Nombre *</label>
                    <input type="text" class="form-control" name="nombre" id="nombre" required>
                </div>
                <div class="mb-3">
                    <label for="apellido" class="form-label">Apellido</label>
                    <input type="text" class="form-control" name="apellido" id="apellido">
                </div>
                <div class="mb-3">
                    <label for="ci" class="form-label">CI</label>
                    <input type="text" class="form-control" name="ci" id="ci">
                </div>
                <div class="mb-3">
                    <label for="correo" class="form-label">Correo</label>
                    <input type="email" class="form-control" name="correo" id="correo">
                </div>
                <div class="mb-3">
                    <label for="telefono" class="form-label">Teléfono</label>
                    <input type="text" class="form-control" name="telefono" id="telefono">
                </div>
                <div class="mb-3">
                    <label for="cargo" class="form-label">Cargo</label>
                    <input type="text" class="form-control" name="cargo" id="cargo">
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

<script>
    // Variable global para almacenar todos los personales
    let todosPersonales = "";
    let searchTimeout = null;

    function listarPersonales() {
        $('#loadingMessage').show();
        $.post("personalcontrolador.jsp", { accion: "listar" }, function(data) {
            // Guardar los personales originales
            todosPersonales = data;
            $("#tablaPersonal").html(data);
            $('#loadingMessage').hide();
            actualizarContadorPersonal();
        }).fail(function() {
            $('#loadingMessage').hide();
            mostrarMensaje('Error al cargar el personal', 'danger');
        });
    }

    function mostrarMensaje(texto, tipo = "success") {
        $("#mensaje").removeClass("alert-success alert-danger alert-warning")
                     .addClass("alert-" + tipo)
                     .find("#mensajeTexto").text(texto);
        $("#mensaje").fadeIn();
        setTimeout(() => { $("#mensaje").fadeOut(); }, 5000);
    }

    function editarPersonal(id, nombre, apellido, ci, correo, telefono, cargo) {
        $("#accion").val("editar");
        $("#id").val(id);
        $("#nombre").val(nombre);
        $("#apellido").val(apellido);
        $("#ci").val(ci);
        $("#correo").val(correo);
        $("#telefono").val(telefono);
        $("#cargo").val(cargo || "");
        $("#modalPersonalLabel").text("Editar Personal");
        new bootstrap.Modal(document.getElementById('modalPersonal')).show();
    }

    function eliminarPersonal(id) {
        if (confirm("¿Está seguro que desea eliminar este personal?")) {
            $.post("personalcontrolador.jsp", { accion: "eliminar", id: id }, function(respuesta) {
                if (respuesta.includes("correctamente")) {
                    listarPersonales();
                    mostrarMensaje("Personal eliminado correctamente.");
                    limpiarBusqueda(); // Limpiar búsqueda después de eliminar
                } else {
                    mostrarMensaje("Error al eliminar: " + respuesta, "danger");
                }
            });
        }
    }

    // Función para imprimir personal individual
    function imprimirPersonal(id) {
        window.open('ReportePersonalPDF?id=' + id, '_blank');
    }

    // Función para filtrar personal con debounce
    function filtrarPersonal() {
        clearTimeout(searchTimeout);
        
        // Mostrar loader mientras busca
        $('#resultCounter').html('<i class="fas fa-spinner fa-spin"></i>');
        
        searchTimeout = setTimeout(function() {
            const busqueda = $('#buscadorPersonal').val().toLowerCase().trim();
            
            // Mostrar/ocultar botón de limpiar
            if (busqueda !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
            
            if (busqueda === '') {
                $('#tablaPersonal').html(todosPersonales);
                actualizarContadorPersonal();
                return;
            }
            
            // Filtrar localmente
            const tempDiv = $('<div>').html(todosPersonales);
            const rows = tempDiv.find('tr');
            let resultados = '';
            let contador = 0;
            
            rows.each(function() {
                const textoFila = $(this).text().toLowerCase();
                if (textoFila.includes(busqueda)) {
                    resultados += $(this)[0].outerHTML;
                    contador++;
                }
            });
            
            if (contador === 0) {
                resultados = '<tr class="no-results">' +
                            '<td colspan="8" class="text-center py-4">' +
                            '<i class="fas fa-search fa-2x mb-3 text-muted"></i>' +
                            '<div class="h5 text-muted">No se encontraron personales</div>' +
                            '<small class="text-muted">Intenta con otro término de búsqueda</small>' +
                            '</td></tr>';
            }
            
            $('#tablaPersonal').html(resultados);
            actualizarContadorPersonal(contador, busqueda);
        }, 300); // Debounce de 300ms
    }

    // Función para limpiar la búsqueda
    function limpiarBusqueda() {
        $('#buscadorPersonal').val('');
        $('#tablaPersonal').html(todosPersonales);
        actualizarContadorPersonal();
        $('.search-clear').css('display', 'none');
        $('#buscadorPersonal').focus();
        
        // Animación sutil
        $('.search-input').addClass('search-cleared');
        setTimeout(function() {
            $('.search-input').removeClass('search-cleared');
        }, 300);
    }

    // Función para actualizar el contador de personal
    function actualizarContadorPersonal(filtrados = null, busqueda = '') {
        let total = 0;
        let contador = 0;
        
        // Contar filas reales (excluyendo mensajes de error)
        const filasReales = $('#tablaPersonal tr').filter(function() {
            return !$(this).hasClass('no-results');
        }).length;
        
        // Obtener el total de personales originales
        const tempDiv = $('<div>').html(todosPersonales);
        total = tempDiv.find('tr').filter(function() {
            return !$(this).hasClass('no-results');
        }).length;
        
        if (filtrados !== null && busqueda !== '') {
            contador = filtrados;
        } else {
            contador = filasReales;
        }
        
        let texto = '';
        if (filtrados !== null && busqueda !== '') {
            if (contador === 0) {
                texto = 'No se encontraron resultados';
            } else if (contador === 1) {
                texto = '1 personal encontrado';
            } else {
                texto = contador + ' de ' + total + ' personales';
            }
        } else {
            if (total === 1) {
                texto = '1 personal en total';
            } else if (total === 0) {
                texto = 'No hay personal registrado';
            } else {
                texto = total + ' personales en total';
            }
        }
        
        // Actualizar el contador con animación
        $('#resultCounter').fadeOut(100, function() {
            $(this).text(texto).fadeIn(200);
        });
    }

    $(document).ready(function() {
        listarPersonales();

        // Botón para reporte general
        $("#btnReporte").click(function() {
            window.open("ReportePersonalPDF", "_blank");
        });

        $("#btnNuevo").click(function() {
            $("#formPersonal")[0].reset();
            $("#accion").val("guardar");
            $("#modalPersonalLabel").text("Nuevo Personal");
        });

        $("#formPersonal").submit(function(e) {
            e.preventDefault();
            $('#btnGuardar').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-1"></i> Guardando...');
            
            $.post("personalcontrolador.jsp", $(this).serialize(), function(respuesta) {
                $('#btnGuardar').prop('disabled', false).html('<i class="fas fa-save me-1"></i> Guardar');
                
                if (respuesta.includes("correctamente")) {
                    $("#modalPersonal").modal("hide");
                    listarPersonales();
                    mostrarMensaje("Personal guardado correctamente.");
                    limpiarBusqueda(); // Limpiar búsqueda después de guardar
                } else {
                    mostrarMensaje("Error: " + respuesta, "danger");
                }
            }).fail(function() {
                $('#btnGuardar').prop('disabled', false).html('<i class="fas fa-save me-1"></i> Guardar');
                mostrarMensaje("Error de red al guardar el personal", "danger");
            });
        });

        $('#modalPersonal').on('hidden.bs.modal', function() {
            $("#formPersonal")[0].reset();
        });

        // Validación de CI (solo números)
        $("#ci").on("input", function() {
            this.value = this.value.replace(/[^0-9]/g, '');
        });

        // Validación de teléfono
        $("#telefono").on("input", function() {
            this.value = this.value.replace(/[^0-9+\-() ]/g, '');
        });
        
        // Buscar al escribir
        $('#buscadorPersonal').on('keyup', function() {
            filtrarPersonal();
        });
        
        // Buscar al presionar Enter
        $('#buscadorPersonal').keypress(function(e) {
            if (e.which === 13) {
                filtrarPersonal();
                return false; // Prevenir submit
            }
        });
        
        // Mostrar/ocultar botón de limpiar según contenido
        $('#buscadorPersonal').on('input', function() {
            if ($(this).val() !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
        });
        
        // Auto-focus en el buscador después de cargar
        setTimeout(function() {
            $('#buscadorPersonal').focus();
            // Ocultar botón de limpiar inicialmente
            $('.search-clear').css('display', 'none');
        }, 500);
        
        // Efecto de hover en el contador
        $('#resultCounter').hover(
            function() {
                $(this).css('opacity', '1');
            },
            function() {
                $(this).css('opacity', '0.8');
            }
        );
    });
</script>

</body>
</html>