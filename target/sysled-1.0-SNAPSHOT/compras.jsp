<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Sistema de Compras - SYSLED</title>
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
            background-color: #6c757d;
            border-color: #6c757d;
            color: white;
        }

        .btn-imprimir:hover {
            background-color: #5a6268;
            border-color: #545b62;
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
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
         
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
          <li class="nav-item"><a href="compras.jsp" class="nav-link active"><i class="fas fa-shopping-cart"></i> <span>Compras</span></a></li>
          <li class="nav-item"><a href="ventas.jsp" class="nav-link"><i class="fas fa-cash-register"></i> <span>Ventas</span></a></li>
          <li class="nav-item"><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
         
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
        <li class="nav-item"><a href="reporteInventario.jsp" class="nav-link active"><i class="fas fa-boxes"></i> <span>Reporte Inventario</span></a></li>
      </div>
    </nav>

    <!-- Información del usuario en el sidebar -->
    <div class="p-3 border-top border-light border-opacity-10">
      <div class="d-flex align-items-center">
        <div class="flex-grow-1">
          <small class="text-light opacity-75">Conectado como:</small>
          <div class="fw-bold"><%= session.getAttribute("nombre") != null ? session.getAttribute("nombre") : "Usuario" %></div>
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
          <div class="fw-bold fs-5"><%= session.getAttribute("nombre") != null ? session.getAttribute("nombre") : "Usuario" %></div>
          <div class="opacity-75">Sistema de Compras</div>
        </div>
       
      </div>
      <a href="logout.jsp" class="btn btn-light btn-sm">
        <i class="fas fa-sign-out-alt me-1"></i> Cerrar sesión
      </a>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-shopping-cart me-2"></i>Registrar Nueva Compra - Casa LED</span>
            <button type="button" class="btn btn-light btn-sm" data-bs-toggle="collapse" data-bs-target="#formCompraContainer">
                <i class="fas fa-chevron-down"></i>
            </button>
        </div>
        <div class="card-body collapse show" id="formCompraContainer">
            <form id="formCompra">
                <div class="row">
                    <div class="col-md-4">
                        <div class="mb-3">
                            <label for="proveedor" class="form-label">Proveedor *</label>
                            <div class="input-group">
                                <select id="proveedor" name="idproveedor" class="form-select" required>
                                    <option value="">Seleccionar proveedor</option>
                                </select>
                                <button type="button" class="btn btn-success" onclick="abrirModalProveedor()">
                                    <i class="fas fa-plus"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="mb-3">
                            <label for="fecha" class="form-label">Fecha *</label>
                            <input type="date" id="fecha" name="fecha" class="form-control" 
                                   value="<%=java.time.LocalDate.now()%>" required>
                        </div>
                    </div>
                    
                    <div class="col-md-4">
                        <div class="mb-3">
                            <label for="factura" class="form-label">N° Factura *</label>
                            <input type="text" id="factura" name="factura" class="form-control" 
                                   placeholder="N° de factura" required>
                        </div>
                    </div>
                </div>
                
                <div class="card mt-3">
                    <div class="card-header bg-light d-flex justify-content-between align-items-center">
                        <span>Agregar Productos</span>
                        <button type="button" class="btn btn-info btn-sm" onclick="abrirModalProducto()">
                            <i class="fas fa-plus"></i> Nuevo Producto
                        </button>
                    </div>
                    <div class="card-body">
                        <div class="row mb-3">
                            <div class="col-md-5">
                                <label for="producto" class="form-label">Producto *</label>
                                <select id="producto" class="form-select">
                                    <option value="">Seleccionar producto</option>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <label for="cantidad" class="form-label">Cantidad *</label>
                                <input type="number" id="cantidad" class="form-control" min="1" value="1">
                            </div>
                            <div class="col-md-3">
                                <label for="precio" class="form-label">Precio Unitario *</label>
                                <input type="number" id="precio" class="form-control" min="0.01" step="0.01" placeholder="0.00" readonly>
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
                                        <td colspan="3" class="text-end fw-bold">Subtotal:</td>
                                        <td id="subtotalCompra" class="fw-bold">0.00</td>
                                        <td></td>
                                    </tr>
                                    <tr class="table-active">
                                        <td colspan="3" class="text-end fw-bold">IVA (10%):</td>
                                        <td id="ivaCompra" class="fw-bold">0.00</td>
                                        <td></td>
                                    </tr>
                                    <tr class="table-active">
                                        <td colspan="3" class="text-end fw-bold">Total:</td>
                                        <td id="totalCompra" class="fw-bold">0.00</td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
                
                <div class="d-flex justify-content-end mt-3">
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save"></i> Registrar Compra
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="card mt-4">
        <div class="card-header"><i class="fas fa-history me-2"></i>Historial de Compras - Casa LED</div>
        <div class="card-body p-0">
            <div class="table-container">
                <table class="table table-hover" id="tablaCompras">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Proveedor</th>
                            <th>Fecha</th>
                            
                            <th>Factura</th>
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

<!-- Mensaje de alerta -->
<div id="mensaje-alerta" class="alert alert-dismissible fade" role="alert">
    <span id="mensaje-texto"></span>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>

<!-- Modal para Nuevo Proveedor -->
<div class="modal fade" id="modalProveedor" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title"><i class="fas fa-plus me-2"></i>Nuevo Proveedor</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form id="formProveedor">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="nombreProveedor" class="form-label">Nombre *</label>
                                <input type="text" class="form-control" id="nombreProveedor" name="nombre" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="rucProveedor" class="form-label">RUC *</label>
                                <input type="text" class="form-control" id="rucProveedor" name="ruc" required>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="emailProveedor" class="form-label">Email</label>
                                <input type="email" class="form-control" id="emailProveedor" name="email">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="telefonoProveedor" class="form-label">Teléfono</label>
                                <input type="text" class="form-control" id="telefonoProveedor" name="telefono">
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="direccionProveedor" class="form-label">Dirección</label>
                                <input type="text" class="form-control" id="direccionProveedor" name="direccion">
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="rubroProveedor" class="form-label">Rubro</label>
                                <input type="text" class="form-control" id="rubroProveedor" name="rubro">
                            </div>
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                <button type="submit" form="formProveedor" class="btn btn-primary">Guardar Proveedor</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal para Nuevo Producto -->
<div class="modal fade" id="modalProducto" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title"><i class="fas fa-plus me-2"></i>Nuevo Producto</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form id="formProducto">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="nombreProducto" class="form-label">Nombre *</label>
                                <input type="text" class="form-control" id="nombreProducto" name="nombre" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label for="codigoProducto" class="form-label">Código *</label>
                                <input type="text" class="form-control" id="codigoProducto" name="codigo" required>
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="descripcionProducto" class="form-label">Descripción</label>
                        <textarea class="form-control" id="descripcionProducto" name="descripcion" rows="2"></textarea>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label for="precioProducto" class="form-label">Precio de Compra *</label>
                                <input type="number" class="form-control" id="precioProducto" name="precio" step="0.01" min="0" required>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label for="categoriaProducto" class="form-label">Categoría *</label>
                                <div class="input-group">
                                    <select class="form-select" id="categoriaProducto" name="categoria_id" required>
                                        <option value="">Seleccionar categoría</option>
                                    </select>
                                    <button type="button" class="btn btn-success" onclick="abrirModalCategoria()" title="Agregar nueva categoría">
                                        <i class="fas fa-plus"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label for="ivaProducto" class="form-label">Tipo de IVA *</label>
                                <select class="form-select" id="ivaProducto" name="iva_id" required>
                                    <option value="">Seleccionar IVA</option>
                                    <option value="1">10%</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                <button type="submit" form="formProducto" class="btn btn-primary">Guardar Producto</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal para Nueva Categoría -->
<div class="modal fade" id="modalCategoria" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title"><i class="fas fa-plus me-2"></i>Nueva Categoría</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <form id="formCategoria">
                    <div class="mb-3">
                        <label for="nombreCategoria" class="form-label">Nombre de la Categoría *</label>
                        <input type="text" class="form-control" id="nombreCategoria" name="nombre" required 
                               placeholder="Ej: Iluminación LED, Herramientas, etc.">
                    </div>
                    <div class="mb-3">
                        <label for="descripcionCategoria" class="form-label">Descripción</label>
                        <textarea class="form-control" id="descripcionCategoria" name="descripcion" rows="3" 
                                  placeholder=""></textarea>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                <button type="submit" form="formCategoria" class="btn btn-primary">Guardar Categoría</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
// =============================================
// FUNCIONES GLOBALES - FUERA DEL DOCUMENT.READY
// =============================================

// Función para abrir modal de nuevo proveedor
function abrirModalProveedor() {
    console.log("🔧 Abriendo modal de proveedor");
    $('#modalProveedor').modal('show');
}

// Función para abrir modal de nuevo producto
function abrirModalProducto() {
    console.log("🔧 Abriendo modal de producto");
    cargarCategorias();
    $('#modalProducto').modal('show');
}

// Función para abrir modal de nueva categoría
function abrirModalCategoria() {
    console.log("🔧 Abriendo modal de categoría");
    $('#modalCategoria').modal('show');
}

// Cargar categorías para el select de productos
function cargarCategorias() {
    console.log("🔧 Cargando categorías...");
    $.ajax({
        url: "comprascontrolador.jsp?accion=listarCategorias",
        type: "GET",
        dataType: "json",
        success: function(data) {
            console.log("✅ Categorías cargadas:", data);
            $("#categoriaProducto").empty();
            $("#categoriaProducto").append('<option value="">Seleccionar categoría</option>');
            if(data && data.length > 0) {
                $.each(data, function(index, cat) {
                    $("#categoriaProducto").append('<option value="' + cat.id + '">' + cat.nombre + '</option>');
                });
            } else {
                console.warn("⚠️ No se encontraron categorías");
            }
        },
        error: function(xhr, status, error) {
            console.error("❌ Error cargando categorías:", error, xhr);
            mostrarMensaje("Error al cargar las categorías: " + error, "danger");
        }
    });
}

// Función global para imprimir compra
function imprimirDetalleCompra(idCompra) {
    console.log("🖨️ Imprimiendo compra ID:", idCompra);
    window.open("comprapdf.jsp?id=" + idCompra, "_blank");
}

// =============================================
// CÓDIGO PRINCIPAL - DENTRO DEL DOCUMENT.READY
// =============================================

$(document).ready(function(){
    let productosCompra = [];
    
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
    
    // Cargar proveedores
    function cargarProveedores(){
        console.log("🔍 Iniciando carga de proveedores...");
        $.ajax({
            url: "comprascontrolador.jsp?accion=listarProveedores",
            type: "GET",
            dataType: "json",
            success: function(data) {
                console.log("✅ Proveedores cargados:", data);
                $("#proveedor").empty();
                $("#proveedor").append('<option value="">Seleccionar proveedor</option>');
                if(data && data.length > 0) {
                    $.each(data, function(index, p) {
                        $("#proveedor").append('<option value="' + p.id + '">' + p.nombre + '</option>');
                    });
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error cargando proveedores:", error, xhr);
                mostrarMensaje("Error al cargar proveedores: " + error, "danger");
            }
        });
    }

    // Cargar productos
    function cargarProductos(){
        console.log("🔍 Iniciando carga de productos...");
        $.ajax({
            url: "comprascontrolador.jsp?accion=listarProductos",
            type: "GET",
            dataType: "json",
            success: function(data) {
                console.log("✅ Productos cargados:", data);
                $("#producto").empty();
                $("#producto").append('<option value="">Seleccionar producto</option>');
                
                if(data && data.length > 0) {
                    $.each(data, function(index, p) {
                        console.log("📦 Producto:", p.id, p.nombre, p.precio);
                        $("#producto").append(
                            '<option value="' + p.id + '" data-precio="' + (p.precio || 0) + '">' + 
                            p.nombre + ' - Gs. ' + (p.precio || 0).toLocaleString() + 
                            '</option>'
                        );
                    });
                } else {
                    console.warn("⚠️ No se encontraron productos o array vacío");
                    mostrarMensaje("No se encontraron productos activos", "warning");
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error cargando productos:", {
                    status: status,
                    error: error,
                    responseText: xhr.responseText
                });
                mostrarMensaje("Error al cargar productos. Ver consola para detalles.", "danger");
            }
        });
    }

    // Cuando se selecciona un producto, cargar su precio
    $("#producto").change(function(){
        let selectedOption = $(this).find("option:selected");
        let precio = selectedOption.data("precio");
        if (precio) {
            $("#precio").val(precio);
        } else {
            $("#precio").val("");
        }
    });

    // Agregar producto a la tabla
    $("#btnAgregarProducto").click(function(){
        let productoId = $("#producto").val();
        let productoTexto = $("#producto option:selected").text();
        let cantidad = parseInt($("#cantidad").val());
        let precio = parseFloat($("#precio").val());
        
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
        
        // Verificar si el producto ya fue agregado
        let existe = false;
        for (let i = 0; i < productosCompra.length; i++) {
            if (productosCompra[i].id == productoId) {
                existe = true;
                break;
            }
        }
        
        if (existe) {
            mostrarMensaje("Este producto ya fue agregado a la compra", "warning");
            return;
        }
        
        let subtotal = (cantidad * precio).toFixed(2);
        
        // Agregar a la lista
        productosCompra.push({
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
    });
    
    // Actualizar tabla de productos
    function actualizarTablaProductos() {
        let tbody = $("#tablaProductos tbody");
        tbody.empty();
        
        let subtotal = 0;
        
        for (let i = 0; i < productosCompra.length; i++) {
            let p = productosCompra[i];
            tbody.append(
                '<tr>' +
                '<td>' + p.nombre + '</td>' +
                '<td>' + p.cantidad + '</td>' +
                '<td>' + parseFloat(p.precio).toFixed(2) + '</td>' +
                '<td>' + p.subtotal + '</td>' +
                '<td>' +
                '<button class="btn btn-sm btn-danger eliminar-producto" data-index="' + i + '">' +
                '<i class="fas fa-trash"></i>' +
                '</button>' +
                '</td>' +
                '</tr>'
            );
            subtotal += parseFloat(p.subtotal);
        }
        
        let iva = subtotal * 0.10; // 10% de IVA
        let total = subtotal + iva;
        
        $("#subtotalCompra").text(subtotal.toFixed(2));
        $("#ivaCompra").text(iva.toFixed(2));
        $("#totalCompra").text(total.toFixed(2));
    }
    
    // Eliminar producto de la tabla
    $(document).on("click", ".eliminar-producto", function(){
        let index = $(this).data("index");
        productosCompra.splice(index, 1);
        actualizarTablaProductos();
    });
    
    // Registrar compra
    $("#formCompra").submit(function(e){
        e.preventDefault();
        
        if (productosCompra.length === 0) {
            mostrarMensaje("Debe agregar al menos un producto a la compra", "warning");
            return;
        }
        
        let datos = {
            idproveedor: $("#proveedor").val(),
            fecha: $("#fecha").val(),
            
            factura: $("#factura").val(),
            productos: productosCompra
        };
        
        $.ajax({
            url: "comprascontrolador.jsp?accion=insertar",
            method: "POST",
            contentType: "application/json",
            data: JSON.stringify(datos),
            success: function(resp){
                mostrarMensaje(resp.mensaje, "success");
                // Reiniciar formulario
                productosCompra = [];
                actualizarTablaProductos();
                $("#formCompra")[0].reset();
                $("#fecha").val('<%=java.time.LocalDate.now()%>'); // Restaurar fecha actual
                cargarCompras();
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al registrar la compra: " + error, "danger");
                console.error("Error registrando compra:", error);
            }
        });
    });

    // Cargar compras
    function cargarCompras(){
        $.ajax({
            url: "comprascontrolador.jsp?accion=listar",
            type: "GET",
            dataType: "json",
            success: function(data) {
                let tbody = $("#tablaCompras tbody");
                tbody.empty();
                
                if (data.length === 0) {
                    tbody.append('<tr><td colspan="8" class="text-center">No hay compras registradas</td></tr>');
                    return;
                }
                
                for (let i = 0; i < data.length; i++) {
                    let c = data[i];
                    let badgeClass = (c.estado === 'Registrado') ? 'bg-success' : 'bg-secondary';
                    
                    tbody.append(
                        '<tr>' +
                        '<td>' + c.id + '</td>' +
                        '<td>' + c.proveedor + '</td>' +
                        '<td>' + c.fecha + '</td>' +
                       
                        '<td>' + (c.factura || '') + '</td>' +
                        '<td>' +
                        '<span class="badge ' + badgeClass + '">' + c.estado + '</span>' +
                        '</td>' +
                        '<td>Gs. ' + parseFloat(c.total).toFixed(2) + '</td>' +
                        '<td>' +
                        '<button class="btn btn-sm btn-info btn-action ver-detalle" data-id="' + c.id + '" title="Ver detalle">' +
                        '<i class="fas fa-eye"></i>' +
                        '</button>' +
                        '<button class="btn btn-sm btn-danger btn-action eliminar" data-id="' + c.id + '" title="Eliminar">' +
                        '<i class="fas fa-trash"></i>' +
                        '</button>' +
                        '<button class="btn btn-sm btn-imprimir btn-action imprimir-compra" data-id="' + c.id + '" title="Imprimir Comprobante">' +
                        '<i class="fas fa-print"></i>' +
                        '</button>' +
                        '</td>' +
                        '</tr>'
                    );
                }
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar las compras: " + error, "danger");
                console.error("Error cargando compras:", error);
            }
        });
    }

    // Eliminar compra
    $(document).on("click",".eliminar", function(){
        let id = $(this).data("id");
        if(confirm("¿Está seguro de eliminar esta compra? Esta acción no se puede deshacer.")){
            $.ajax({
                url: "comprascontrolador.jsp?accion=eliminar&id=" + id,
                type: "GET",
                dataType: "json",
                success: function(resp) {
                    mostrarMensaje(resp.mensaje, "success");
                    cargarCompras();
                },
                error: function(xhr, status, error) {
                    mostrarMensaje("Error al eliminar la compra: " + error, "danger");
                    console.error("Error eliminando compra:", error);
                }
            });
        }
    });

    // Ver detalle de compra
    $(document).on("click", ".ver-detalle", function(){
        let id = $(this).data("id");
        console.log("🔍 Solicitando detalle de compra ID:", id);
        
        $.ajax({
            url: "comprascontrolador.jsp?accion=obtenerDetalle&id=" + id,
            type: "GET",
            dataType: "json",
            success: function(resp){
                console.log("✅ Detalle de compra recibido:", resp);
                if(resp.success) {
                    mostrarDetalleCompra(resp);
                } else {
                    mostrarMensaje(resp.mensaje, "danger");
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error obteniendo detalle:", error);
                mostrarMensaje("Error al obtener el detalle de la compra: " + error, "danger");
            }
        });
    });
    
    // Función para mostrar el detalle de la compra en un modal
    function mostrarDetalleCompra(datos) {
        let compra = datos.compra;
        let detalles = datos.detalles;
        
        // Crear contenido del modal
        let contenido = 
            '<div class="row">' +
                '<div class="col-md-4">' +
                    '<p><strong>ID Compra:</strong> ' + compra.id + '</p>' +
                    '<p><strong>Proveedor:</strong> ' + compra.proveedor + '</p>' +
                '</div>' +
                '<div class="col-md-4">' +
                    '<p><strong>Fecha:</strong> ' + compra.fecha + '</p>' +
                    '<p><strong>Factura:</strong> ' + compra.factura + '</p>' +
                '</div>' +
                '<div class="col-md-4">' +
                    
                    '<p><strong>Estado:</strong> <span class="badge bg-success">' + compra.estado + '</span></p>' +
                '</div>' +
            '</div>' +
            '<div class="table-responsive mt-3">' +
                '<table class="table table-hover">' +
                    '<thead>' +
                        '<tr>' +
                            '<th>Producto</th>' +
                            '<th>Cantidad</th>' +
                            '<th>Precio Unitario</th>' +
                            '<th>IVA %</th>' +
                            '<th>IVA Monto</th>' +
                            '<th>Subtotal</th>' +
                        '</tr>' +
                    '</thead>' +
                    '<tbody>';
        
        // Agregar filas de productos
        detalles.forEach(function(detalle) {
            contenido += 
                '<tr>' +
                '<td>' + detalle.producto + '</td>' +
                '<td>' + detalle.cantidad + '</td>' +
                '<td>Gs. ' + parseFloat(detalle.precio).toFixed(2) + '</td>' +
                '<td>' + parseFloat(detalle.iva_porcentaje).toFixed(2) + '%</td>' +
                '<td>Gs. ' + parseFloat(detalle.iva_monto).toFixed(2) + '</td>' +
                '<td>Gs. ' + parseFloat(detalle.subtotal).toFixed(2) + '</td>' +
                '</tr>';
        });
        
        // Agregar totales
        contenido += 
                    '</tbody>' +
                    '<tfoot>' +
                        '<tr class="table-active">' +
                            '<td colspan="4" class="text-end fw-bold">Subtotal:</td>' +
                            '<td colspan="2" class="fw-bold">Gs. ' + parseFloat(compra.subtotal).toFixed(2) + '</td>' +
                        '</tr>' +
                        '<tr class="table-active">' +
                            '<td colspan="4" class="text-end fw-bold">IVA Total:</td>' +
                            '<td colspan="2" class="fw-bold">Gs. ' + parseFloat(compra.iva).toFixed(2) + '</td>' +
                        '</tr>' +
                        '<tr class="table-active">' +
                            '<td colspan="4" class="text-end fw-bold">Total:</td>' +
                            '<td colspan="2" class="fw-bold">Gs. ' + parseFloat(compra.total_sin_iva).toFixed(2) + '</td>' +
                        '</tr>' +
                    '</tfoot>' +
                '</table>' +
            '</div>';
        
        // Crear y mostrar el modal
        if ($('#modalDetalleCompra').length) {
            $('#modalDetalleCompra').remove();
        }
        
        let modalHTML = 
            '<div class="modal fade" id="modalDetalleCompra" tabindex="-1">' +
                '<div class="modal-dialog modal-xl">' +
                    '<div class="modal-content">' +
                        '<div class="modal-header">' +
                            '<h5 class="modal-title">' +
                                '<i class="fas fa-eye me-2"></i>Detalle de Compra #' + compra.id +
                            '</h5>' +
                            '<button type="button" class="btn-close" data-bs-dismiss="modal"></button>' +
                        '</div>' +
                        '<div class="modal-body">' +
                            contenido +
                        '</div>' +
                        '<div class="modal-footer">' +
                            '<button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>' +
                            '<button type="button" class="btn btn-primary" onclick="imprimirDetalleCompra(' + compra.id + ')">' +
                                '<i class="fas fa-print me-1"></i>Imprimir' +
                            '</button>' +
                        '</div>' +
                    '</div>' +
                '</div>' +
            '</div>';
        
        $('body').append(modalHTML);
        $('#modalDetalleCompra').modal('show');
    }
    
    // Imprimir compra (botón directo de la tabla)
    $(document).on("click", ".imprimir-compra", function(){
        let id = $(this).data("id");
        console.log("🖨️ Imprimiendo compra ID:", id);
        window.open("comprapdf.jsp?id=" + id, "_blank");
    });

    // Guardar nuevo proveedor
    $("#formProveedor").submit(function(e){
        e.preventDefault();
        console.log("📤 Enviando formulario de proveedor...");
        
        let datos = $(this).serialize();
        console.log("📝 Datos del proveedor:", datos);
        
        $.ajax({
            url: "comprascontrolador.jsp?accion=insertarProveedor",
            type: "POST",
            data: datos,
            success: function(resp){
                console.log("📨 Respuesta proveedor:", resp);
                if(resp.success) {
                    mostrarMensaje(resp.mensaje, "success");
                    $('#modalProveedor').modal('hide');
                    $("#formProveedor")[0].reset();
                    cargarProveedores();
                } else {
                    mostrarMensaje(resp.mensaje, "danger");
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error guardando proveedor:", error, xhr);
                mostrarMensaje("Error al guardar el proveedor: " + error, "danger");
            }
        });
    });

    // Guardar nuevo producto
    $("#formProducto").submit(function(e){
        e.preventDefault();
        console.log("📤 Enviando formulario de producto...");
        
        let datos = $(this).serialize();
        console.log("📝 Datos del producto:", datos);
        
        $.ajax({
            url: "comprascontrolador.jsp?accion=insertarProducto",
            type: "POST",
            data: datos,
            success: function(resp){
                console.log("📨 Respuesta producto:", resp);
                if(resp.success) {
                    mostrarMensaje(resp.mensaje, "success");
                    $('#modalProducto').modal('hide');
                    $("#formProducto")[0].reset();
                    cargarProductos();
                } else {
                    mostrarMensaje(resp.mensaje, "danger");
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error guardando producto:", error, xhr);
                mostrarMensaje("Error al guardar el producto: " + error, "danger");
            }
        });
    });

    // Guardar nueva categoría
    $("#formCategoria").submit(function(e){
        e.preventDefault();
        console.log("📤 Enviando formulario de categoría...");
        
        let datos = $(this).serialize();
        console.log("📝 Datos de la categoría:", datos);
        
        $.ajax({
            url: "comprascontrolador.jsp?accion=insertarCategoria",
            type: "POST",
            data: datos,
            success: function(resp){
                console.log("📨 Respuesta categoría:", resp);
                if(resp.success) {
                    mostrarMensaje(resp.mensaje, "success");
                    $('#modalCategoria').modal('hide');
                    $("#formCategoria")[0].reset();
                    
                    // Recargar categorías y seleccionar la nueva
                    cargarCategorias();
                    
                    // Esperar un momento para que se carguen las categorías y luego seleccionar la nueva
                    setTimeout(function() {
                        if (resp.id) {
                            $("#categoriaProducto").val(resp.id);
                            console.log("✅ Categoría seleccionada automáticamente:", resp.id);
                        }
                    }, 500);
                    
                } else {
                    mostrarMensaje(resp.mensaje, "danger");
                }
            },
            error: function(xhr, status, error) {
                console.error("❌ Error guardando categoría:", error, xhr);
                mostrarMensaje("Error al guardar la categoría: " + error, "danger");
            }
        });
    });

    // Inicializar
    console.log("🚀 Inicializando sistema de compras...");
    cargarProveedores();
    cargarProductos();
    cargarCompras();
    console.log("✅ Sistema de compras inicializado");
});
</script>
</body>
</html>