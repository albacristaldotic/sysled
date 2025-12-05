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
    <title>Inventario - SYSLED</title>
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

        .table-hover tbody tr:hover {
            background-color: rgba(19, 74, 139, 0.05);
            transform: translateY(-1px);
            transition: all 0.3s ease;
        }

        .btn-action {
            margin: 2px;
            padding: 6px 12px;
            font-size: 0.85rem;
        }

        .stock-bajo { background-color: #ffe6e6 !important; }
        .stock-critico { background-color: #ffcccc !important; }
        
        .stats-card {
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transition: transform 0.3s;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
        }

        /* Mensaje de alerta */
        #mensaje-alerta {
            position: fixed; 
            top: 70px; 
            right: 20px; 
            z-index: 2000; 
            min-width: 250px;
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
           <li class="nav-item"><a href="inventario.jsp" class="nav-link active"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
          <li class="nav-item"><a href="ajustarStock.jsp" class="nav-link"><i class="fas fa-exchange-alt"></i> <span>Ajustar Stock</span></a></li>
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
          <li class="nav-item"><a href="movimientosInventario.jsp" class="nav-link"><i class="fas fa-history"></i> <span>Movimientos</span></a></li>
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
          <div class="opacity-75">Gestión de Inventario</div>
        </div>
        <span class="rol-badge <%= "admin".equalsIgnoreCase(rol) ? "admin-badge" : "user-badge" %>">
          <i class="fas fa-shield-alt me-1"></i>
          <%= "admin".equalsIgnoreCase(rol) ? "Administrador" : "Usuario" %>
        </span>
      </div>
      <a href="logout.jsp" class="btn btn-light btn-sm">
        <i class="fas fa-sign-out-alt me-1"></i> Cerrar sesión
      </a>
    </div>

    <!-- Mensaje de alerta -->
    <div id="mensaje-alerta" class="alert alert-dismissible fade" role="alert">
        <span id="mensaje-texto"></span>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>

    <!-- Resumen de Stock -->
    <div class="row mb-4">
        <%
            Connection conn = null;
            int totalProductos = 0, stockBajo = 0, sinStock = 0, stockOptimo = 0;
            
            try {
                // Conexión directa
                Class.forName("org.postgresql.Driver");
                String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                String user = "postgres";
                String password = "123";
                conn = DriverManager.getConnection(url, user, password);
                
                String sqlTotal = "SELECT COUNT(*) as total FROM productos";
                String sqlBajo = "SELECT COUNT(*) as bajos FROM productos WHERE cantidad <= 5 AND cantidad > 0";
                String sqlSin = "SELECT COUNT(*) as sinstock FROM productos WHERE cantidad = 0";
                String sqlOptimo = "SELECT COUNT(*) as optimo FROM productos WHERE cantidad > 5";
                
                try (Statement stmt = conn.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlTotal)) {
                    if (rs.next()) totalProductos = rs.getInt("total");
                }
                
                try (Statement stmt = conn.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlBajo)) {
                    if (rs.next()) stockBajo = rs.getInt("bajos");
                }
                
                try (Statement stmt = conn.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlSin)) {
                    if (rs.next()) sinStock = rs.getInt("sinstock");
                }
                
                try (Statement stmt = conn.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlOptimo)) {
                    if (rs.next()) stockOptimo = rs.getInt("optimo");
                }
            } catch (Exception e) {
                out.println("<div class='alert alert-danger'>Error de conexión: " + e.getMessage() + "</div>");
            } finally {
                if (conn != null) {
                    try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
                }
            }
        %>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-primary stats-card">
                <div class="card-body">
                    <h5 class="card-title text-primary"><i class="fas fa-boxes me-2"></i>Total Productos</h5>
                    <h3 class="text-primary"><%= totalProductos %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-warning stats-card">
                <div class="card-body">
                    <h5 class="card-title text-warning"><i class="fas fa-exclamation-triangle me-2"></i>Stock Bajo</h5>
                    <h3 class="text-warning"><%= stockBajo %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-danger stats-card">
                <div class="card-body">
                    <h5 class="card-title text-danger"><i class="fas fa-times-circle me-2"></i>Sin Stock</h5>
                    <h3 class="text-danger"><%= sinStock %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-success stats-card">
                <div class="card-body">
                    <h5 class="card-title text-success"><i class="fas fa-check-circle me-2"></i>Stock Óptimo</h5>
                    <h3 class="text-success"><%= stockOptimo %></h3>
                </div>
            </div>
        </div>
    </div>

    <div class="card">
    <div class="card-header d-flex justify-content-between align-items-center">
        <span><i class="fas fa-boxes me-2"></i>Inventario de Productos</span>
        <div>
            <a href="ajustarInventario.jsp" class="btn btn-primary btn-sm">
                <i class="fas fa-exchange-alt me-1"></i> Ajustes de Inventario
            </a>
        </div>
    </div>
</div>
        
        <div class="card-body">
            <!-- Filtros -->
            <div class="row mb-3">
                <div class="col-md-4">
                    <div class="input-group">
                        <span class="input-group-text"><i class="fas fa-search"></i></span>
                        <input type="text" id="filtroBusqueda" class="form-control" placeholder="Buscar productos...">
                    </div>
                </div>
                <div class="col-md-3">
                    <select id="filtroEstado" class="form-select">
                        <option value="">Todos los estados</option>
                        <option value="optimo">Stock Óptimo</option>
                        <option value="bajo">Stock Bajo</option>
                        <option value="critico">Sin Stock</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <select id="filtroCategoria" class="form-select">
                        <option value="">Todas las categorías</option>
                        <%
                            Connection connCat = null;
                            try {
                                // Conexión directa para categorías
                                Class.forName("org.postgresql.Driver");
                                String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                                String user = "postgres";
                                String password = "123";
                                connCat = DriverManager.getConnection(url, user, password);
                                
                                String sqlCat = "SELECT id, nombre FROM categorias ORDER BY nombre";
                                try (Statement stmt = connCat.createStatement(); 
                                     ResultSet rs = stmt.executeQuery(sqlCat)) {
                                    
                                    while (rs.next()) {
                        %>
                        <option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                                // Error silencioso - simplemente no cargará categorías
                            } finally {
                                if (connCat != null) {
                                    try { connCat.close(); } catch (SQLException e) { e.printStackTrace(); }
                                }
                            }
                        %>
                    </select>
                </div>
                <div class="col-md-2">
                    <button id="btnLimpiarFiltros" class="btn btn-outline-secondary w-100">
                        <i class="fas fa-times me-1"></i> Limpiar
                    </button>
                </div>
            </div>
            
            <div class="table-responsive">
                <table id="tablaInventario" class="table table-hover table-striped">
                    <thead class="table-dark">
                        <tr>
                            <th>Código</th>
                            <th>Producto</th>
                            <th>Categoría</th>
                            <th>Precio</th>
                            <th>Stock</th>
                            <th>Estado</th>
                            <th width="120">Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection conn2 = null;
                            try {
                                // Conexión directa para la tabla principal
                                Class.forName("org.postgresql.Driver");
                                String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                                String user = "postgres";
                                String password = "123";
                                conn2 = DriverManager.getConnection(url, user, password);
                                
                                String sql = "SELECT p.*, c.nombre as categoria_nombre FROM productos p " +
                                           "LEFT JOIN categorias c ON p.categoria_id = c.id " +
                                           "ORDER BY p.nombre";
                                try (Statement stmt = conn2.createStatement(); 
                                     ResultSet rs = stmt.executeQuery(sql)) {
                                    
                                    while (rs.next()) {
                                        int cantidad = rs.getInt("cantidad");
                                        String rowClass = "";
                                        String estado = "";
                                        String badgeClass = "";
                                        
                                        if (cantidad == 0) {
                                            rowClass = "stock-critico";
                                            estado = "Sin Stock";
                                            badgeClass = "danger";
                                        } else if (cantidad <= 5) {
                                            rowClass = "stock-bajo";
                                            estado = "Stock Bajo";
                                            badgeClass = "warning";
                                        } else {
                                            estado = "OK";
                                            badgeClass = "success";
                                        }
                        %>
                        <tr class="<%= rowClass %>">
                            <td><strong><%= rs.getString("codigo") %></strong></td>
                            <td><%= rs.getString("nombre") %></td>
                            <td><%= rs.getString("categoria_nombre") != null ? rs.getString("categoria_nombre") : "N/A" %></td>
                            <td>Gs. <%= String.format("%,.0f", rs.getDouble("precio")) %></td>
                            <td class="fw-bold <%= cantidad == 0 ? "text-danger" : (cantidad <= 5 ? "text-warning" : "text-success") %>">
                                <%= cantidad %>
                            </td>
                            <td>
                                <span class="badge bg-<%= badgeClass %>"><%= estado %></span>
                            </td>
                            <td>
                                <div class="btn-group btn-group-sm">
                                    <button class="btn btn-outline-primary btn-action" title="Ver detalles" 
                                            onclick="verDetalleProducto(<%= rs.getInt("id") %>)">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button class="btn btn-outline-warning btn-action" title="Ajustar stock"
                                            onclick="ajustarStock(<%= rs.getInt("id") %>, '<%= rs.getString("nombre") %>')">
                                        <i class="fas fa-exchange-alt"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                                out.println("<tr><td colspan='7' class='text-danger'>Error: " + e.getMessage() + "</td></tr>");
                            } finally {
                                if (conn2 != null) {
                                    try { conn2.close(); } catch (SQLException e) { e.printStackTrace(); }
                                }
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal Detalle Producto -->
<div class="modal fade" id="modalDetalle" tabindex="-1" aria-labelledby="modalDetalleLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalDetalleLabel">
                    <i class="fas fa-box me-2"></i>Detalles del Producto
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body" id="detalleProducto">
                <!-- Contenido cargado dinámicamente -->
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cerrar
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Modal Ajustar Stock -->
<div class="modal fade" id="modalAjustarStock" tabindex="-1" aria-labelledby="modalAjustarStockLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalAjustarStockLabel">
                    <i class="fas fa-exchange-alt me-2"></i>Ajustar Stock
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="formAjustarStock">
                    <input type="hidden" id="productoId" name="productoId">
                    <div class="mb-3">
                        <label for="productoNombre" class="form-label">Producto</label>
                        <input type="text" class="form-control" id="productoNombre" readonly>
                    </div>
                    <div class="mb-3">
                        <label for="tipoAjuste" class="form-label">Tipo de Ajuste</label>
                        <select class="form-select" id="tipoAjuste" name="tipoAjuste" required>
                            <option value="entrada">Entrada de Stock</option>
                            <option value="salida">Salida de Stock</option>
                            <option value="ajuste">Ajuste Manual</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label for="cantidad" class="form-label">Cantidad</label>
                        <input type="number" class="form-control" id="cantidad" name="cantidad" min="1" required>
                    </div>
                    <div class="mb-3">
                        <label for="motivo" class="form-label">Motivo</label>
                        <textarea class="form-control" id="motivo" name="motivo" rows="3"></textarea>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cancelar
                </button>
                <button type="button" class="btn btn-primary" onclick="guardarAjusteStock()">
                    <i class="fas fa-save me-1"></i>Guardar Ajuste
                </button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>

<script>
    let dataTable;
    
    $(document).ready(function() {
        // Inicializar DataTable con configuración local en español
        dataTable = $('#tablaInventario').DataTable({
            language: {
                "decimal": "",
                "emptyTable": "No hay datos disponibles en la tabla",
                "info": "Mostrando _START_ a _END_ de _TOTAL_ registros",
                "infoEmpty": "Mostrando 0 a 0 de 0 registros",
                "infoFiltered": "(filtrado de _MAX_ registros totales)",
                "infoPostFix": "",
                "thousands": ",",
                "lengthMenu": "Mostrar _MENU_ registros",
                "loadingRecords": "Cargando...",
                "processing": "Procesando...",
                "search": "Buscar:",
                "zeroRecords": "No se encontraron registros coincidentes",
                "paginate": {
                    "first": "Primero",
                    "last": "Último",
                    "next": "Siguiente",
                    "previous": "Anterior"
                },
                "aria": {
                    "sortAscending": ": activar para ordenar ascendente",
                    "sortDescending": ": activar para ordenar descendente"
                }
            },
            pageLength: 25,
            order: [[1, 'asc']],
            dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>'
        });
        
        // Filtro de búsqueda
        $('#filtroBusqueda').on('keyup', function() {
            dataTable.search(this.value).draw();
        });
        
        // Filtro por estado
        $('#filtroEstado').on('change', function() {
            let valor = this.value;
            if (valor === '') {
                dataTable.columns(5).search('').draw();
            } else {
                dataTable.columns(5).search(valor, true, false).draw();
            }
        });
        
        // Filtro por categoría
        $('#filtroCategoria').on('change', function() {
            let valor = this.value;
            if (valor === '') {
                dataTable.columns(2).search('').draw();
            } else {
                dataTable.columns(2).search(valor, true, false).draw();
            }
        });
        
        // Limpiar filtros
        $('#btnLimpiarFiltros').on('click', function() {
            $('#filtroBusqueda').val('');
            $('#filtroEstado').val('');
            $('#filtroCategoria').val('');
            dataTable.search('').columns().search('').draw();
        });
    });
    
    // Función para mostrar mensajes
    function mostrarMensaje(texto, tipo = "success") {
        let $alerta = $("#mensaje-alerta");
        $alerta.removeClass("alert-success alert-danger alert-warning alert-info show");
        $alerta.addClass("alert-" + tipo + " show");
        $("#mensaje-texto").text(texto);
        
        setTimeout(function() {
            $alerta.removeClass("show");
        }, 5000);
    }
    
    // Función para ver detalles del producto
    function verDetalleProducto(id) {
    // Mostrar loading
    $('#detalleProducto').html(`
        <div class="text-center py-4">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">Cargando...</span>
            </div>
            <p class="mt-2">Cargando detalles del producto...</p>
        </div>
    `);
    
    var modal = new bootstrap.Modal(document.getElementById('modalDetalle'));
    modal.show();
    
    $.ajax({
        url: 'detalleProducto.jsp',
        type: 'GET',
        data: { id: id },
        success: function(data) {
            $('#detalleProducto').html(data);
        },
        error: function(xhr, status, error) {
            $('#detalleProducto').html(`
                <div class="alert alert-danger text-center">
                    <i class="fas fa-exclamation-triangle"></i> 
                    Error al cargar los detalles del producto.<br>
                    <small>Error: ${error}</small>
                </div>
            `);
        }
    });
}
    
    function ajustarStock(id, nombre) {
        $('#productoId').val(id);
        $('#productoNombre').val(nombre);
        $('#formAjustarStock')[0].reset();
        new bootstrap.Modal(document.getElementById('modalAjustarStock')).show();
    }
    
    function guardarAjusteStock() {
        const formData = $('#formAjustarStock').serialize();
        
        $.post('ajustarStockControlador.jsp', formData, function(response) {
            if (response.trim() === 'ok') {
                $('#modalAjustarStock').modal('hide');
                mostrarMensaje('Stock ajustado correctamente');
                // Recargar la página para ver los cambios
                setTimeout(() => { location.reload(); }, 1000);
            } else {
                mostrarMensaje('Error: ' + response, 'danger');
            }
        }).fail(function() {
            mostrarMensaje('Error al procesar la solicitud', 'danger');
        });
    }
</script>

</body>
</html>