<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
    <title>Sistema de Ventas - SYSLED</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        :root {
            --primary-color: #134A8B;
            --secondary-color: #3498db;
            --accent-color: #0d6efd;
            --light-color: #f8f9fa;
            --dark-color: #343a40;
            --success-color: #198754;
            --danger-color: #dc3545;
            --warning-color: #ffc107;
        }
        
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
            background: linear-gradient(180deg, var(--accent-color) 0%, #0b5ed7 100%);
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
            background: linear-gradient(120deg, var(--primary-color), var(--secondary-color));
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
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-radius: 12px 12px 0 0;
            padding: 20px;
            font-weight: 600;
            font-size: 1.2rem;
        }

        .table-container {
            overflow-x: auto;
            border-radius: 0 0 12px 12px;
        }

        .table {
            margin-bottom: 0;
        }

        .table th {
            background-color: var(--primary-color);
            color: white;
            font-weight: 600;
            border: none;
            padding: 12px 15px;
        }

        .table td {
            padding: 12px 15px;
            vertical-align: middle;
        }

        .table-hover tbody tr:hover {
            background-color: rgba(19, 74, 139, 0.05);
            transform: translateY(-1px);
            transition: all 0.3s ease;
        }

        .btn-action {
            margin: 2px;
            padding: 6px 12px;
            font-size: 0.85rem;
            border-radius: 6px;
            transition: all 0.2s;
        }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }

        .btn-edit {
            background-color: var(--warning-color);
            border-color: var(--warning-color);
            color: var(--dark-color);
        }

        .btn-delete {
            background-color: var(--danger-color);
            border-color: var(--danger-color);
            color: white;
        }

        .btn-print {
            background-color: var(--secondary-color);
            border-color: var(--secondary-color);
            color: white;
        }

        .btn-view {
            background-color: var(--primary-color);
            border-color: var(--primary-color);
            color: white;
        }

        .btn-view:hover {
            background-color: #0d3a6e;
            border-color: #0d3a6e;
            color: white;
        }

        /* Modal styles */
        .modal-header {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-radius: 12px 12px 0 0;
        }

        .modal-title {
            font-weight: 600;
        }

        .form-label {
            font-weight: 600;
            color: var(--dark-color);
        }

        /* Mensaje de alerta */
        #mensaje-alerta {
            position: fixed; 
            top: 70px; 
            right: 20px; 
            z-index: 2000; 
            min-width: 250px;
        }

        .btn-imprimir {
            background-color: var(--primary-color);
            border-color: var(--primary-color);
            color: white;
        }

        .btn-imprimir:hover {
            background-color: #0d3a6e;
            border-color: #0d3a6e;
            color: white;
        }

        .stock-disponible {
            font-size: 0.85rem;
            color: var(--success-color);
            font-weight: 600;
        }

        .stock-bajo {
            color: var(--warning-color);
        }

        .stock-critico {
            color: var(--danger-color);
        }

        .moneda-guaranies {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            font-weight: 600;
            color: var(--primary-color);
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
                padding: 15px;
            }
            
            .user-info {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }
            
            .user-details {
                flex-direction: column;
                gap: 10px;
            }
            
            .table-responsive {
                font-size: 0.85rem;
            }
            
            .btn-action {
                padding: 4px 8px;
                font-size: 0.75rem;
            }
        }
    </style>
</head>
<body>

  <!-- Sidebar integrado directamente -->
  <div id="sidebar">
    <div class="sidebar-header">
      <h4><i class="fas fa-lightbulb me-2"></i> SYSLED</h4>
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
        <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuReferenciales" aria-expanded="false" aria-controls="submenuReferenciales">
          <div>
            <i class="fas fa-folder-open me-2"></i>
            <span>Referenciales</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse" id="submenuReferenciales">
          <li class="nav-item"><a href="categorias.jsp" class="nav-link"><i class="fas fa-tags"></i> <span>Categorías</span></a></li>
          <li class="nav-item"><a href="productos.jsp" class="nav-link"><i class="fas fa-box-open"></i> <span>Productos</span></a></li>
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales
                  </span></a></li>
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
          <li class="nav-item"><a href="usuarios.jsp" class="nav-link"><i class="fas fa-user-cog"></i> <span>Usuarios</span></a></li>
        </ul>
      </div>

      <!-- Procesos -->
      <div class="nav-item">
        <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuProcesos" aria-expanded="true" aria-controls="submenuProcesos">
          <div>
            <i class="fas fa-cogs me-2"></i>
            <span>Procesos</span>
          </div>
          <i class="fas fa-chevron-down icon"></i>
        </button>
        <ul class="submenu collapse show" id="submenuProcesos">
          <li class="nav-item"><a href="compras.jsp" class="nav-link"><i class="fas fa-shopping-cart"></i> <span>Compras</span></a></li>
          <li class="nav-item"><a href="ventas.jsp" class="nav-link active"><i class="fas fa-cash-register"></i> <span>Ventas</span></a></li>
          <li class="nav-item"><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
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
          <div class="opacity-75">Sistema de Ventas</div>
        </div>
     
      </div>
      <a href="logout.jsp" class="btn btn-light btn-sm">
        <i class="fas fa-sign-out-alt me-1"></i> Cerrar sesión
      </a>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-cash-register me-2"></i>Registrar Nueva Venta - Casa LED</span>
            <button type="button" class="btn btn-light btn-sm" data-bs-toggle="collapse" data-bs-target="#formVentaContainer">
                <i class="fas fa-chevron-down"></i>
            </button>
        </div>
        <div class="card-body collapse show" id="formVentaContainer">
            <form id="formVenta">
                <div class="row">
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="cliente" class="form-label">Cliente *</label>
                            <div class="input-group">
                                <select id="cliente" name="cliente_id" class="form-select" required>
                                    <option value="">Seleccionar cliente</option>
                                </select>
                                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#modalNuevoCliente">
                                    <i class="fas fa-plus"></i> Nuevo
                                </button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="fecha" class="form-label">Fecha *</label>
                            <input type="datetime-local" id="fecha" name="fecha" class="form-control" required readonly>
                        </div>
                    </div>
                </div>
                
                <div class="card mt-3">
                    <div class="card-header bg-light">Agregar Productos</div>
                    <div class="card-body">
                        <div class="row mb-3">
                            <div class="col-md-5">
                                <label for="producto" class="form-label">Producto *</label>
                                <select id="producto" class="form-select">
                                    <option value="">Seleccionar producto</option>
                                </select>
                                <div id="stock-info" class="stock-disponible mt-1"></div>
                            </div>
                            <div class="col-md-2">
                                <label for="cantidad" class="form-label">Cantidad *</label>
                                <input type="number" id="cantidad" class="form-control" min="1" value="1">
                            </div>
                            <div class="col-md-3">
                                <label for="precio" class="form-label">Precio Unitario (Guaraníes) *</label>
                                <input type="number" id="precio" class="form-control" min="1" step="1" placeholder="0" readonly>
                                <small class="text-muted">En guaraníes</small>
                            </div>
                            <div class="col-md-2 d-flex align-items-end">
                                <button type="button" id="btnAgregarProducto" class="btn btn-success w-100">
                                    <i class="fas fa-plus"></i> Agregar
                                </button>
                            </div>
                        </div>
                        
                        <div class="table-responsive">
                            <table class="table table-hover" id="tablaProductos">
                                <thead>
                                    <tr>
                                        <th>Producto</th>
                                        <th>Cantidad</th>
                                        <th>Precio Unitario</th>
                                        <th>Subtotal</th>
                                        <th>Acciones</th>
                                    </tr>
                                </thead>
                                <tbody></tbody>
                                <tfoot>
                                    <tr class="table-active">
                                        <td colspan="3" class="text-end fw-bold">Total:</td>
                                        <td id="totalVenta" class="fw-bold moneda-guaranies">Gs. 0</td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
                
                <div class="d-flex justify-content-end mt-3">
                    <button type="submit" class="btn btn-success me-2">
                        <i class="fas fa-check"></i> Registrar Venta
                    </button>
                    <button type="button" id="btnCancelar" class="btn btn-secondary">
                        <i class="fas fa-times"></i> Cancelar
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="card mt-4">
        <div class="card-header"><i class="fas fa-history me-2"></i>Historial de Ventas - Casa LED</div>
        <div class="card-body p-0">
            <div class="table-container">
                <table class="table table-hover" id="tablaVentas">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombres y Apellidos</th>
                            <th>Fecha</th>
                            <th>Estado</th>
                            <th>Total</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal para Ver Detalles de Venta -->
<div class="modal fade" id="modalVerVenta" tabindex="-1" aria-labelledby="modalVerVentaLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalVerVentaLabel">
                    <i class="fas fa-eye me-2"></i>Detalles de Venta
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="row mb-3">
                    <div class="col-md-6">
                        <strong>ID Venta:</strong> <span id="detalle-id"></span>
                    </div>
                    <div class="col-md-6">
                        <strong>Fecha:</strong> <span id="detalle-fecha"></span>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-md-6">
                        <strong>Nombres y Apellidos:</strong> <span id="detalle-cliente"></span>
                    </div>
                    <div class="col-md-6">
                        <strong>Estado:</strong> <span id="detalle-estado"></span>
                    </div>
                </div>
                
                <div class="table-responsive mt-3">
                    <table class="table table-hover" id="tablaDetalleVenta">
                        <thead>
                            <tr>
                                <th>Producto</th>
                                <th>Cantidad</th>
                                <th>Precio Unitario</th>
                                <th>Subtotal</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                        <tfoot>
                            <tr class="table-active">
                                <td colspan="3" class="text-end fw-bold">Total:</td>
                                <td id="detalle-total" class="fw-bold moneda-guaranies">Gs. 0</td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cerrar
                </button>
                <form action="ImprimirReporteServlet" method="get" target="_blank" style="display:inline;">
                    <input type="hidden" name="idVenta" id="idVentaImprimir">
                    <button type="submit" class="btn btn-imprimir">
                        <i class="fas fa-print me-1"></i>Imprimir
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Modal para Nuevo Cliente -->
<div class="modal fade" id="modalNuevoCliente" tabindex="-1" aria-labelledby="modalNuevoClienteLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalNuevoClienteLabel">
                    <i class="fas fa-user-plus me-2"></i>Agregar Nuevo Cliente
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="formNuevoCliente">
                    <div class="mb-3">
                        <label for="nuevo_nombre" class="form-label">Nombres y Apellidos *</label>
                        <input type="text" id="nuevo_nombre" class="form-control" placeholder="Ej: Juan Carlos Pérez González" required>
                    </div>
                    
                    <div class="mb-3">
                        <label for="nuevo_documento" class="form-label">Documento (RUC/CI)</label>
                        <input type="text" id="nuevo_documento" class="form-control" placeholder="">
                    </div>
                    
                    <div class="mb-3">
                        <label for="nuevo_telefono" class="form-label">Teléfono</label>
                        <input type="text" id="nuevo_telefono" class="form-control" placeholder="">
                    </div>
                    
                    <div class="mb-3">
                        <label for="nuevo_direccion" class="form-label">Dirección</label>
                        <textarea id="nuevo_direccion" class="form-control" rows="2" placeholder=""></textarea>
                    </div>
                    
                    <div class="mb-3">
                        <label for="nuevo_email" class="form-label">Email</label>
                        <input type="email" id="nuevo_email" class="form-control" placeholder="Opcional">
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cancelar
                </button>
                <button type="button" class="btn btn-success" id="btnGuardarCliente">
                    <i class="fas fa-save me-1"></i>Guardar Cliente
                </button>
            </div>
        </div>
    </div>
</div>

<div id="mensaje-alerta" class="alert alert-dismissible fade" role="alert">
    <span id="mensaje-texto"></span>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
$(document).ready(function(){
    let productosVenta = [];
    // Obtener fecha y hora actual en formato compatible con datetime-local
    let now = new Date();
    now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
    let fechaActual = now.toISOString().slice(0, 16);
    $("#fecha").val(fechaActual);
    
    // Función para formatear números en guaraníes
    function formatearGuaranies(monto) {
        return 'Gs. ' + parseInt(monto).toLocaleString('es-PY');
    }
    
    // Cargar clientes
    function cargarClientes(){
        $.ajax({
            url: "ventascontrolador.jsp?accion=listarClientes",
            type: "GET",
            dataType: "json",
            success: function(data) {
                let clienteActual = $("#cliente").val(); // Guardar selección actual
                
                $("#cliente").empty();
                $("#cliente").append('<option value="">Seleccionar cliente</option>');
                $.each(data, function(index, c) {
                    $("#cliente").append('<option value="' + c.id + '">' + c.nombre + '</option>');
                });
                
                // Restaurar selección si existe
                if (clienteActual) {
                    $("#cliente").val(clienteActual);
                }
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar los clientes: " + error, "danger");
                console.error("Error cargando clientes:", error);
            }
        });
    }

    // Cargar productos
    function cargarProductos(){
        $.ajax({
            url: "ventascontrolador.jsp?accion=listarProductos",
            type: "GET",
            dataType: "json",
            success: function(data) {
                $("#producto").empty();
                $("#producto").append('<option value="">Seleccionar producto</option>');
                $.each(data, function(index, p) {
                    $("#producto").append('<option value="' + p.id + '" data-precio="' + p.precio + '" data-stock="' + p.cantidad + '">' + p.nombre + '</option>');
                });
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar los productos: " + error, "danger");
                console.error("Error cargando productos:", error);
            }
        });
    }

    // Cuando se selecciona un producto, cargar su precio y stock
    $("#producto").change(function(){
        let selectedOption = $(this).find("option:selected");
        let precio = selectedOption.data("precio");
        let stock = selectedOption.data("stock");
        
        if (precio) {
            $("#precio").val(precio);
        }
        
        if (stock !== undefined) {
            let stockInfo = $("#stock-info");
            stockInfo.text("Stock disponible: " + stock);
            if (stock < 10) {
                stockInfo.addClass("stock-critico").removeClass("stock-disponible stock-bajo");
            } else if (stock < 20) {
                stockInfo.addClass("stock-bajo").removeClass("stock-disponible stock-critico");
            } else {
                stockInfo.addClass("stock-disponible").removeClass("stock-bajo stock-critico");
            }
        } else {
            $("#stock-info").text("");
        }
    });

    // Agregar producto a la tabla
    $("#btnAgregarProducto").click(function(){
        let productoId = $("#producto").val();
        let productoTexto = $("#producto option:selected").text();
        let cantidad = parseInt($("#cantidad").val());
        let precio = parseInt($("#precio").val()); // Ya en guaraníes
        let stock = parseInt($("#producto option:selected").data("stock"));
        
        if (!productoId || !cantidad || !precio) {
            mostrarMensaje("Todos los campos son requeridos", "warning");
            return;
        }
        
        if (cantidad <= 0) {
            mostrarMensaje("La cantidad debe ser mayor a cero", "warning");
            return;
        }
        
        if (precio <= 0) {
            mostrarMensaje("El precio debe ser mayor a cero", "warning");
            return;
        }
        
        if (cantidad > stock) {
            mostrarMensaje("No hay suficiente stock. Stock disponible: " + stock, "warning");
            return;
        }
        
        // Verificar si el producto ya fue agregado
        let existe = false;
        for (let i = 0; i < productosVenta.length; i++) {
            if (productosVenta[i].id == productoId) {
                existe = true;
                break;
            }
        }
        
        if (existe) {
            mostrarMensaje("Este producto ya fue agregado a la venta", "warning");
            return;
        }
        
        let subtotal = cantidad * precio; // Ya en guaraníes
        
        // Agregar a la lista
        productosVenta.push({
            id: productoId,
            nombre: productoTexto,
            cantidad: cantidad,
            precio: precio,
            subtotal: subtotal
        });
        
        // Actualizar tabla
        actualizarTablaProductos();
        
        // Limpiar campos
        $("#producto").val("");
        $("#cantidad").val(1);
        $("#precio").val("");
        $("#stock-info").text("");
    });
    
    // Actualizar tabla de productos
    function actualizarTablaProductos() {
        let tbody = $("#tablaProductos tbody");
        tbody.empty();
        
        let total = 0;
        
        for (let i = 0; i < productosVenta.length; i++) {
            let p = productosVenta[i];
            tbody.append(
                '<tr>' +
                '<td>' + p.nombre + '</td>' +
                '<td>' + p.cantidad + '</td>' +
                '<td class="moneda-guaranies">' + formatearGuaranies(p.precio) + '</td>' +
                '<td class="moneda-guaranies">' + formatearGuaranies(p.subtotal) + '</td>' +
                '<td>' +
                '<button class="btn btn-sm btn-danger btn-action eliminar-producto" data-index="' + i + '">' +
                '<i class="fas fa-trash"></i>' +
                '</button>' +
                '</td>' +
                '</tr>'
            );
            total += p.subtotal;
        }
        
        $("#totalVenta").text(formatearGuaranies(total));
    }
    
    // Eliminar producto de la tabla
    $(document).on("click", ".eliminar-producto", function(){
        let index = $(this).data("index");
        productosVenta.splice(index, 1);
        actualizarTablaProductos();
    });
    
    // Cancelar venta
    $("#btnCancelar").click(function(){
        if(confirm("¿Está seguro de cancelar la venta? Se perderán todos los datos ingresados.")){
            productosVenta = [];
            actualizarTablaProductos();
            $("#formVenta")[0].reset();
            $("#fecha").val(fechaActual);
            $("#stock-info").text("");
        }
    });
    
    // Registrar venta
    $("#formVenta").submit(function(e){
        e.preventDefault();
        
        if (productosVenta.length === 0) {
            mostrarMensaje("Debe agregar al menos un producto a la venta", "warning");
            return;
        }
        
        let datos = {
            cliente_id: $("#cliente").val(),
            fecha: $("#fecha").val(),
            productos: productosVenta
        };
        
        $.ajax({
            url: "ventascontrolador.jsp?accion=insertar",
            method: "POST",
            contentType: "application/json",
            data: JSON.stringify(datos),
            success: function(resp){
                mostrarMensaje(resp.mensaje, "success");
                // Reiniciar formulario
                productosVenta = [];
                actualizarTablaProductos();
                $("#formVenta")[0].reset();
                $("#fecha").val(fechaActual);
                $("#stock-info").text("");
                cargarVentas();
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al registrar la venta: " + error, "danger");
                console.error("Error registrando venta:", error);
            }
        });
    });

    // Cargar ventas
    function cargarVentas(){
        $.ajax({
            url: "ventascontrolador.jsp?accion=listar",
            type: "GET",
            dataType: "json",
            success: function(data) {
                let tbody = $("#tablaVentas tbody");
                tbody.empty();
                
                if (data.length === 0) {
                    tbody.append('<tr><td colspan="6" class="text-center">No hay ventas registradas</td></tr>');
                    return;
                }
                
                for (let i = 0; i < data.length; i++) {
                    let v = data[i];
                    let badgeClass = '';
                    if (v.estado === 'Registrado') badgeClass = 'bg-success';
                    else if (v.estado === 'Pendiente') badgeClass = 'bg-warning';
                    else if (v.estado === 'Anulado' || v.estado === 'anulado') badgeClass = 'bg-danger';
                    else if (v.estado === 'abierta') badgeClass = 'bg-info';
                    else badgeClass = 'bg-secondary';
                    
                    tbody.append(
                        '<tr>' +
                        '<td>' + v.id + '</td>' +
                        '<td>' + v.cliente + '</td>' +
                        '<td>' + v.fecha + '</td>' +
                        '<td>' +
                        '<span class="badge ' + badgeClass + '">' + v.estado + '</span>' +
                        '</td>' +
                        '<td class="moneda-guaranies">' + formatearGuaranies(v.total) + '</td>' +
                        '<td>' +
                        '<button class="btn btn-sm btn-danger btn-action anular-venta" data-id="' + v.id + '" title="Anular venta">' +
                        '<i class="fas fa-ban"></i>' +
                        '</button>' +
                        '<button class="btn btn-sm btn-imprimir btn-action imprimir-venta" data-id="' + v.id + '" title="Imprimir Comprobante">' +
                        '<i class="fas fa-print"></i>' +
                        '</button>' +
                        '<button class="btn btn-sm btn-view btn-action ver-venta" data-id="' + v.id + '" title="Ver Detalles">' +
                        '<i class="fas fa-eye"></i>' +
                        '</button>' +
                        '</td>' +
                        '</tr>'
                    );
                }
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar las ventas: " + error, "danger");
                console.error("Error cargando ventas:", error);
            }
        });
    }

    // Anular venta
    $(document).on("click", ".anular-venta", function(){
        let id = $(this).data("id");
        if(confirm("¿Está seguro de anular esta venta? Esta acción no se puede deshacer.")){
            $.ajax({
                url: "ventascontrolador.jsp?accion=anular&id=" + id,
                type: "GET",
                dataType: "json",
                success: function(resp) {
                    mostrarMensaje(resp.mensaje, "success");
                    cargarVentas();
                },
                error: function(xhr, status, error) {
                    mostrarMensaje("Error al anular la venta: " + error, "danger");
                    console.error("Error anulando venta:", error);
                }
            });
        }
    });

    // Imprimir venta
    $(document).on("click", ".imprimir-venta", function(){
        let id = $(this).data("id");
        window.open("ventaspdf.jsp?id=" + id, "_blank");
    });

    // Función para cargar detalles de una venta
    function cargarDetalleVenta(idVenta) {
        $.ajax({
            url: "ventascontrolador.jsp?accion=verDetalle&id=" + idVenta,
            type: "GET",
            dataType: "json",
            success: function(data) {
                if (data.error) {
                    mostrarMensaje("Error al cargar los detalles: " + data.error, "danger");
                    return;
                }
                
                // Llenar la información básica
                $("#detalle-id").text(data.venta.id);
                $("#detalle-fecha").text(data.venta.fecha);
                $("#detalle-cliente").text(data.venta.cliente);
                $("#detalle-estado").text(data.venta.estado);
                
                // Llenar la tabla de detalles
                let tbody = $("#tablaDetalleVenta tbody");
                tbody.empty();
                
                let total = 0;
                data.detalles.forEach(function(detalle) {
                    tbody.append(
                        '<tr>' +
                        '<td>' + detalle.producto + '</td>' +
                        '<td>' + detalle.cantidad + '</td>' +
                        '<td class="moneda-guaranies">' + formatearGuaranies(detalle.precio_unitario) + '</td>' +
                        '<td class="moneda-guaranies">' + formatearGuaranies(detalle.subtotal) + '</td>' +
                        '</tr>'
                    );
                    total += detalle.subtotal;
                });
                
                $("#detalle-total").text(formatearGuaranies(total));
                
                // Guardar el ID de venta para el botón de imprimir
                $("#idVentaImprimir").val(idVenta);
                
                // Mostrar el modal
                var modal = new bootstrap.Modal(document.getElementById('modalVerVenta'));
                modal.show();
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar los detalles de la venta: " + error, "danger");
                console.error("Error cargando detalles:", error);
            }
        });
    }

    // Evento para el botón de ver venta
    $(document).on("click", ".ver-venta", function(){
        let id = $(this).data("id");
        cargarDetalleVenta(id);
    });

    // Guardar nuevo cliente
    $("#btnGuardarCliente").click(function(){
        let nombre = $("#nuevo_nombre").val();
        
        if (!nombre) {
            mostrarMensaje("Los nombres y apellidos son requeridos", "warning");
            return;
        }
        
        let datosCliente = {
            nombre: nombre,
            documento: $("#nuevo_documento").val(),
            telefono: $("#nuevo_telefono").val(),
            direccion: $("#nuevo_direccion").val(),
            email: $("#nuevo_email").val()
        };
        
        $.ajax({
            url: "ventascontrolador.jsp?accion=insertarCliente",
            method: "POST",
            contentType: "application/json",
            data: JSON.stringify(datosCliente),
            success: function(resp){
                if (resp.id) {
                    mostrarMensaje("Cliente agregado correctamente", "success");
                    
                    // Agregar el nuevo cliente al select
                    $("#cliente").append('<option value="' + resp.id + '" selected>' + datosCliente.nombre + '</option>');
                    $("#cliente").val(resp.id);
                    
                    // Cerrar el modal y limpiar el formulario
                    $("#formNuevoCliente")[0].reset();
                    var modal = bootstrap.Modal.getInstance(document.getElementById('modalNuevoCliente'));
                    modal.hide();
                    
                    // Recargar la lista completa de clientes
                    cargarClientes();
                } else {
                    mostrarMensaje(resp.mensaje || "Error al guardar el cliente", "danger");
                }
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al guardar el cliente: " + error, "danger");
                console.error("Error guardando cliente:", error);
            }
        });
    });

    // Limpiar formulario cuando se cierre el modal
    $('#modalNuevoCliente').on('hidden.bs.modal', function () {
        $("#formNuevoCliente")[0].reset();
    });
    
    // Función para mostrar mensajes
    function mostrarMensaje(texto, tipo) {
        let $alerta = $("#mensaje-alerta");
        $alerta.removeClass("alert-success alert-danger alert-warning alert-info show");
        $alerta.addClass("alert-" + tipo + " show");
        $("#mensaje-texto").text(texto);
        
        setTimeout(function() {
            $alerta.removeClass("show");
        }, 5000);
    }

    // Inicializar
    cargarClientes();
    cargarProductos();
    cargarVentas();
});
</script>
</body>
</html>