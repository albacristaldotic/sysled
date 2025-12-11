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
    <title>Gestión de Productos - SYSLED</title>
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

        .precio {
            font-weight: bold;
            color: #28a745;
        }

        .cantidad {
            font-weight: bold;
            color: #007bff;
        }

        .stock-bajo {
            background-color: #fff3cd !important;
            color: #856404;
        }

        .stock-critico {
            background-color: #f8d7da !important;
            color: #721c24;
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

        /* CONTADOR DE RESULTADOS - POSICIÓN CORREGIDA */
        .result-counter {
            position: absolute;
            top: calc(100% + 2px); /* Bajado ligeramente */
            left: 0;
            right: 0;
            text-align: center;
            font-size: 0.75rem; /* Tamaño reducido */
            color: #3498db;
            background-color: rgba(255, 255, 255, 0.9); /* Fondo blanco semi-transparente */
            padding: 2px 5px;
            border-radius: 10px;
            margin: 0 15px; /* Margen para no tocar los bordes */
            opacity: 0.9;
            font-weight: 500;
            z-index: 10;
            box-shadow: 0 1px 3px rgba(0,0,0,0.1); /* Sombra sutil */
            pointer-events: none; /* Para que no interfiera con clics */
            transition: all 0.2s ease;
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
            
            .result-counter {
                margin: 0 10px;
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
                <li class="nav-item"><a href="categorias.jsp" class="nav-link"><i class="fas fa-tags"></i> <span>Categorías</span></a></li>
                <li class="nav-item"><a href="productos.jsp" class="nav-link active"><i class="fas fa-box-open"></i> <span>Productos</span></a></li>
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
                <div class="opacity-75">Gestión de Productos</div>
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
            <span><i class="fas fa-box-open me-2"></i>Gestión de Productos</span>
            <div class="d-flex align-items-center gap-3">
                <div class="search-container tooltip-container">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" 
                           class="form-control search-input" 
                           id="buscadorProductos" 
                           placeholder="Buscar productos..."
                           autocomplete="off">
                    <button class="search-clear" onclick="limpiarBusqueda()" title="Limpiar búsqueda">
                        <i class="fas fa-times"></i>
                    </button>
                    <div id="resultCounter" class="result-counter"></div>
                    <div class="tooltip-text">
                        <strong>Consejos de búsqueda:</strong><br>
                        • Busca por nombre, código o categoría<br>
                        • Presiona Enter para buscar<br>
                        • Haz clic en la X para limpiar
                    </div>
                </div>
                <button class="btn btn-light btn-sm" onclick="mostrarFormulario('nuevo')" id="btnNuevo">
                    <i class="fas fa-plus me-1"></i> Nuevo
                </button>
                <button class="btn btn-danger btn-sm" onclick="generarReporteGeneral()" title="Generar reporte PDF">
                    <i class="fas fa-file-pdf"></i>
                </button>
            </div>
        </div>
        
        <div class="card-body">
            <div id="loadingMessage" class="loading">
                <i class="fas fa-spinner fa-spin me-2"></i>Cargando productos...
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
                            <th>Precio</th>
                            <th>Stock</th>
                            <th>Categoría</th>
                            <th width="180">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaProductos"></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalProducto" tabindex="-1" aria-labelledby="modalProductoLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalProductoLabel">Nuevo Producto</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="formProducto">
                    <input type="hidden" id="accion" name="accion" value="guardar">
                    <input type="hidden" id="id" name="id" value="">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="nombre" class="form-label">Nombre <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="nombre" name="nombre" required autocomplete="off" maxlength="100">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="codigo" class="form-label">Código <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="codigo" name="codigo" required autocomplete="off" maxlength="50">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="descripcion" class="form-label">Descripción</label>
                        <textarea class="form-control" id="descripcion" name="descripcion" rows="3" maxlength="255"></textarea>
                    </div>
                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label for="precio" class="form-label">Precio <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text">Gs.</span>
                                <input type="number" class="form-control" id="precio" name="precio" required min="0" step="100">
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label for="cantidad" class="form-label">Stock <span class="text-danger">*</span></label>
                            <input type="number" class="form-control" id="cantidad" name="cantidad" required min="0">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label for="categoria_id" class="form-label">Categoría <span class="text-danger">*</span></label>
                            <select class="form-control" id="categoria_id" name="categoria_id" required>
                                <option value="">Seleccione una categoría</option>
                            </select>
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-success" onclick="guardarProducto()">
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
    // Variable global para almacenar todos los productos
    let todosProductos = [];
    let searchTimeout = null;

    // Función para cargar las categorías en el select
    function cargarCategorias() {
        $.get('productocontrolador.jsp?accion=cargarCategorias&t=' + new Date().getTime(), function(data) {
            $('#categoria_id').html('<option value="">Seleccione una categoría</option>' + data);
        }).fail(function() {
            console.error('Error al cargar categorías');
            mostrarMensaje('Error al cargar las categorías', 'danger');
        });
    }

    // Función para listar todos los productos en la tabla
    function listarProductos() {
        $('#loadingMessage').show();
        var timestamp = new Date().getTime();
        
        $.get('productocontrolador.jsp?accion=listar&t=' + timestamp, function(data) {
            // Guardar los productos originales
            todosProductos = data;
            $('#tablaProductos').html(data);
            $('#loadingMessage').hide();
            aplicarEstilosStock();
            actualizarContadorProductos();
        }).fail(function(xhr, status, error) {
            $('#loadingMessage').hide();
            console.error('Error al listar productos:', error);
            mostrarMensaje('Error al cargar los productos: ' + error, 'danger');
            $('#tablaProductos').html('<tr><td colspan="8" class="text-center text-danger">Error al cargar los productos</td></tr>');
        });
    }

    // Función para filtrar productos con debounce
    function filtrarProductos() {
        clearTimeout(searchTimeout);
        
        // Mostrar loader mientras busca
        $('#resultCounter').html('<i class="fas fa-spinner fa-spin"></i>');
        
        searchTimeout = setTimeout(function() {
            const busqueda = $('#buscadorProductos').val().toLowerCase().trim();
            
            // Mostrar/ocultar botón de limpiar
            if (busqueda !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
            
            if (busqueda === '') {
                $('#tablaProductos').html(todosProductos);
                aplicarEstilosStock();
                actualizarContadorProductos();
                return;
            }
            
            // Filtrar localmente
            const tempDiv = $('<div>').html(todosProductos);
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
                            '<div class="h5 text-muted">No se encontraron productos</div>' +
                            '<small class="text-muted">Intenta con otro término de búsqueda</small>' +
                            '</td></tr>';
            }
            
            $('#tablaProductos').html(resultados);
            aplicarEstilosStock();
            actualizarContadorProductos(contador, busqueda);
        }, 300); // Debounce de 300ms
    }

    // Función para limpiar la búsqueda
    function limpiarBusqueda() {
        $('#buscadorProductos').val('');
        $('#tablaProductos').html(todosProductos);
        aplicarEstilosStock();
        actualizarContadorProductos();
        $('.search-clear').css('display', 'none');
        $('#buscadorProductos').focus();
        
        // Animación sutil
        $('.search-input').addClass('search-cleared');
        setTimeout(function() {
            $('.search-input').removeClass('search-cleared');
        }, 300);
    }

    // Función para actualizar el contador de productos
    function actualizarContadorProductos(filtrados = null, busqueda = '') {
        let total = 0;
        let contador = 0;
        
        // Contar filas reales (excluyendo mensajes de error)
        const filasReales = $('#tablaProductos tr').filter(function() {
            return !$(this).hasClass('no-results') && 
                   !$(this).find('td').text().includes('Error al cargar');
        }).length;
        
        // Obtener el total de productos originales
        const tempDiv = $('<div>').html(todosProductos);
        total = tempDiv.find('tr').filter(function() {
            return !$(this).find('td').text().includes('Error al cargar');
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
                texto = '1 producto encontrado';
            } else {
                texto = contador + ' de ' + total + ' productos';
            }
        } else {
            if (total === 1) {
                texto = '1 producto en total';
            } else {
                texto = total + ' productos en total';
            }
        }
        
        // Actualizar el contador con animación
        $('#resultCounter').fadeOut(100, function() {
            $(this).text(texto).fadeIn(200);
        });
    }

    // Función para aplicar estilos según el stock
    function aplicarEstilosStock() {
        $('tbody tr').each(function() {
            const cantidadText = $(this).find('td').eq(5).text();
            const cantidad = parseInt(cantidadText.replace(/[^\d]/g, ''));
            
            if (!isNaN(cantidad)) {
                $(this).removeClass('stock-bajo stock-critico');
                if (cantidad <= 5) {
                    $(this).addClass('stock-critico');
                } else if (cantidad <= 15) {
                    $(this).addClass('stock-bajo');
                }
            }
        });
    }

    // Función para mostrar el formulario de nuevo/editar
    function mostrarFormulario(tipo, id = null) {
        $('#formProducto')[0].reset();
        $('#accion').val(tipo === 'nuevo' ? 'guardar' : 'editar');
        
        if (tipo === 'nuevo') {
            $('#modalProductoLabel').text('Nuevo Producto');
            $('#id').val('');
            mostrarModal();
        } else {
            $('#modalProductoLabel').text('Editar Producto');
            cargarProducto(id);
        }
    }

    // Función para mostrar el modal
    function mostrarModal() {
        const modal = new bootstrap.Modal(document.getElementById('modalProducto'));
        modal.show();
    }

    // Función para cargar los datos de un producto para edición
    function cargarProducto(id) {
        $.post('productocontrolador.jsp', { 
            accion: 'obtener', 
            id: id,
            t: new Date().getTime() 
        }, function(data) {
            const datos = data.trim().split('|');
            if (datos.length >= 7 && datos[0] !== 'error') {
                $('#id').val(datos[0]);
                $('#nombre').val(datos[1]);
                $('#codigo').val(datos[2]);
                $('#descripcion').val(datos[3]);
                $('#precio').val(datos[4]);
                $('#cantidad').val(datos[5]);
                $('#categoria_id').val(datos[6]);
                mostrarModal();
            } else {
                mostrarMensaje('Error: Producto no encontrado o datos incompletos. ID: ' + id, 'danger');
            }
        }).fail(function() {
            mostrarMensaje('Error de red al cargar el producto.', 'danger');
        });
    }

    // Función para guardar (nuevo o editar) un producto
    function guardarProducto() {
        const cantidad = $('#cantidad').val();
        const precio = $('#precio').val();
        
        if (cantidad < 0) {
            mostrarMensaje('La cantidad no puede ser negativa', 'warning');
            return;
        }

        if (precio < 0) {
            mostrarMensaje('El precio no puede ser negativo', 'warning');
            return;
        }
        
        if (!$('#formProducto')[0].checkValidity()) {
            $('#formProducto')[0].reportValidity();
            return;
        }

        const formData = $('#formProducto').serialize();
        
        $.post('productocontrolador.jsp', formData, function(response) {
            const res = response.trim();
            if (res === 'ok') {
                const accion = $('#accion').val() === 'guardar' ? 'creado' : 'actualizado';
                mostrarMensaje('Producto ' + accion + ' correctamente');
                $('#modalProducto').modal('hide');
                listarProductos(); // Esto recargará todos los productos
                limpiarBusqueda(); // Limpiar búsqueda
            } else if (res === 'duplicado') {
                mostrarMensaje('Error: El código del producto ya existe.', 'warning');
            } else {
                mostrarMensaje('Error al guardar: ' + res, 'danger');
            }
        }).fail(function() {
            mostrarMensaje('Error de red al guardar el producto.', 'danger');
        });
    }

    // Función para verificar relaciones antes de eliminar
    function verificarRelaciones(id, nombre) {
        if (confirm('¿Está seguro de eliminar el producto "' + nombre + '"? Esta acción NO se puede deshacer.')) {
            window.location.href = 'verificarRelacionesSimple.jsp?id=' + id + '&nombre=' + encodeURIComponent(nombre);
        }
    }

    // Función para eliminar un producto (ejecución real)
    function eliminarProducto(id) {
         $.post('productocontrolador.jsp', { 
             accion: 'eliminar', 
             id: id 
         }, function(response) {
             const res = response.trim();
             if (res === 'ok') {
                 mostrarMensaje('Producto eliminado correctamente');
                 listarProductos(); // Recargar productos
                 limpiarBusqueda(); // Limpiar búsqueda
             } else if (res === 'foraneo') {
                 mostrarMensaje('No se puede eliminar el producto porque está relacionado con ventas, compras u otros registros históricos (Error de clave foránea).', 'warning');
             } else {
                 mostrarMensaje('Error al eliminar: ' + res, 'danger');
             }
         }).fail(function() {
             mostrarMensaje('Error de red al intentar eliminar el producto.', 'danger');
         });
    }

    // Función para generar reporte general
    function generarReporteGeneral() {
        window.open('ReporteProductoPDF', '_blank');
    }

    // ✅ Función para generar reporte individual (versión Jasper)
    function imprimirProducto(id) {
        if (id) {
            // Usa el servlet Jasper que genera el PDF individual
            window.open('ReporteProductoPDF?id=' + id, '_blank');
        } else {
            mostrarMensaje('ID de producto no válido', 'warning');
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
        listarProductos();
        cargarCategorias();
        
        // Cerrar modal con escape key
        $(document).keydown(function(e) {
            if (e.key === 'Escape') {
                $('#modalProducto').modal('hide');
            }
        });
        
        // Buscar al presionar Enter
        $('#buscadorProductos').keypress(function(e) {
            if (e.which === 13) {
                filtrarProductos();
                return false; // Prevenir submit
            }
        });
        
        // Mostrar/ocultar botón de limpiar según contenido
        $('#buscadorProductos').on('input', function() {
            if ($(this).val() !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
        });
        
        // Auto-focus en el buscador después de cargar
        setTimeout(function() {
            $('#buscadorProductos').focus();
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