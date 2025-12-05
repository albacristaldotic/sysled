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
    <title>Movimientos de Inventario - SYSLED</title>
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
            border-radius: 6px;
            transition: all 0.2s;
        }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }

        .btn-print {
            background-color: #3498db;
            border-color: #3498db;
            color: white;
        }

        .btn-print:hover {
            background-color: #2980b9;
            border-color: #2980b9;
            color: white;
        }

        .btn-view {
            background-color: #134A8B;
            border-color: #134A8B;
            color: white;
        }

        .btn-view:hover {
            background-color: #0d3a6e;
            border-color: #0d3a6e;
            color: white;
        }

        .stats-card {
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transition: transform 0.3s;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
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
        
        /* Estilos específicos para movimientos */
        .movimiento-entrada {
            border-left: 4px solid #28a745;
        }
        
        .movimiento-salida {
            border-left: 4px solid #dc3545;
        }
        
        .movimiento-ajuste {
            border-left: 4px solid #ffc107;
        }
        
        .badge-entrada { background-color: #28a745; }
        .badge-salida { background-color: #dc3545; }
        .badge-ajuste { background-color: #ffc107; }
        
        .filtros-movimientos {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 20px;
        }

        /* Mensaje de alerta */
        #mensaje-alerta {
            position: fixed; 
            top: 70px; 
            right: 20px; 
            z-index: 2000; 
            min-width: 250px;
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
         
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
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
           <li class="nav-item"><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> <span>Inventario</span></a></li>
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
          <li class="nav-item"><a href="movimientosInventario.jsp" class="nav-link active"><i class="fas fa-history"></i> <span>Movimientos</span></a></li>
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
          <div class="opacity-75">Movimientos de Inventario</div>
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

    <!-- Estadísticas de movimientos -->
    <div class="row mb-4">
        <%
            Connection connStats = null;
            int totalMovimientos = 0, entradas = 0, salidas = 0, ajustes = 0;
            
            try {
                Context initContext = new InitialContext();
                Context envContext = (Context) initContext.lookup("java:/comp/env");
                DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
                connStats = ds.getConnection();
                
                String sqlTotal = "SELECT COUNT(*) as total FROM movimientos_inventario";
                String sqlEntradas = "SELECT COUNT(*) as entradas FROM movimientos_inventario WHERE tipo = 'entrada'";
                String sqlSalidas = "SELECT COUNT(*) as salidas FROM movimientos_inventario WHERE tipo = 'salida'";
                String sqlAjustes = "SELECT COUNT(*) as ajustes FROM movimientos_inventario WHERE tipo = 'ajuste'";
                
                try (Statement stmt = connStats.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlTotal)) {
                    if (rs.next()) totalMovimientos = rs.getInt("total");
                }
                
                try (Statement stmt = connStats.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlEntradas)) {
                    if (rs.next()) entradas = rs.getInt("entradas");
                }
                
                try (Statement stmt = connStats.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlSalidas)) {
                    if (rs.next()) salidas = rs.getInt("salidas");
                }
                
                try (Statement stmt = connStats.createStatement(); 
                     ResultSet rs = stmt.executeQuery(sqlAjustes)) {
                    if (rs.next()) ajustes = rs.getInt("ajustes");
                }
            } catch (Exception e) {
                // Fallback a conexión directa
                try {
                    Class.forName("org.postgresql.Driver");
                    String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                    String user = "postgres";
                    String password = "123";
                    connStats = DriverManager.getConnection(url, user, password);
                    
                    // Ejecutar las mismas consultas
                    String sqlTotal = "SELECT COUNT(*) as total FROM movimientos_inventario";
                    String sqlEntradas = "SELECT COUNT(*) as entradas FROM movimientos_inventario WHERE tipo = 'entrada'";
                    String sqlSalidas = "SELECT COUNT(*) as salidas FROM movimientos_inventario WHERE tipo = 'salida'";
                    String sqlAjustes = "SELECT COUNT(*) as ajustes FROM movimientos_inventario WHERE tipo = 'ajuste'";
                    
                    try (Statement stmt = connStats.createStatement(); 
                         ResultSet rs = stmt.executeQuery(sqlTotal)) {
                        if (rs.next()) totalMovimientos = rs.getInt("total");
                    }
                    
                    try (Statement stmt = connStats.createStatement(); 
                         ResultSet rs = stmt.executeQuery(sqlEntradas)) {
                        if (rs.next()) entradas = rs.getInt("entradas");
                    }
                    
                    try (Statement stmt = connStats.createStatement(); 
                         ResultSet rs = stmt.executeQuery(sqlSalidas)) {
                        if (rs.next()) salidas = rs.getInt("salidas");
                    }
                    
                    try (Statement stmt = connStats.createStatement(); 
                         ResultSet rs = stmt.executeQuery(sqlAjustes)) {
                        if (rs.next()) ajustes = rs.getInt("ajustes");
                    }
                } catch (Exception fallbackException) {
                    out.println("<div class='alert alert-danger'>Error de conexión: " + fallbackException.getMessage() + "</div>");
                }
            } finally {
                if (connStats != null) {
                    try { connStats.close(); } catch (SQLException e) { e.printStackTrace(); }
                }
            }
        %>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-primary stats-card">
                <div class="card-body">
                    <h5 class="card-title text-primary"><i class="fas fa-history me-2"></i>Total Movimientos</h5>
                    <h3 class="text-primary"><%= totalMovimientos %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-success stats-card">
                <div class="card-body">
                    <h5 class="card-title text-success"><i class="fas fa-plus-circle me-2"></i>Entradas</h5>
                    <h3 class="text-success"><%= entradas %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-danger stats-card">
                <div class="card-body">
                    <h5 class="card-title text-danger"><i class="fas fa-minus-circle me-2"></i>Salidas</h5>
                    <h3 class="text-danger"><%= salidas %></h3>
                </div>
            </div>
        </div>
        
        <div class="col-md-3 mb-3">
            <div class="card text-center border-warning stats-card">
                <div class="card-body">
                    <h5 class="card-title text-warning"><i class="fas fa-exchange-alt me-2"></i>Ajustes</h5>
                    <h3 class="text-warning"><%= ajustes %></h3>
                </div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-history me-2"></i>Historial de Movimientos de Inventario</span>
            <div>
                <form action="GenerarReporteMovimientos" method="get" target="_blank" style="display:inline;">
                    <input type="hidden" name="tipo" value="general">
                    <button type="submit" class="btn btn-print btn-sm me-2">
                        <i class="fas fa-print me-1"></i> Imprimir Reporte General
                    </button>
                </form>
                <a href="inventario.jsp" class="btn btn-primary btn-sm me-2">
                    <i class="fas fa-arrow-left me-1"></i> Volver al Inventario
                </a>
                <a href="ajustarStock.jsp" class="btn btn-success btn-sm">
                    <i class="fas fa-exchange-alt me-1"></i> Nuevo Ajuste
                </a>
            </div>
        </div>
        
        <div class="card-body">
            <!-- Filtros -->
            <div class="filtros-movimientos mb-4">
                <div class="row">
                    <div class="col-md-4">
                        <div class="input-group">
                            <span class="input-group-text"><i class="fas fa-search"></i></span>
                            <input type="text" id="filtroBusqueda" class="form-control" placeholder="Buscar productos...">
                        </div>
                    </div>
                    <div class="col-md-3">
                        <select id="filtroTipo" class="form-select">
                            <option value="">Todos los tipos</option>
                            <option value="entrada">Entrada</option>
                            <option value="salida">Salida</option>
                            <option value="ajuste">Ajuste</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <input type="date" id="filtroFecha" class="form-control" placeholder="Filtrar por fecha">
                    </div>
                    <div class="col-md-2">
                        <button id="btnLimpiarFiltros" class="btn btn-outline-secondary w-100">
                            <i class="fas fa-times me-1"></i> Limpiar
                        </button>
                    </div>
                </div>
            </div>
            
            <div class="table-responsive">
                <table id="tablaMovimientos" class="table table-hover">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Fecha</th>
                            <th>Producto</th>
                            <th>Tipo</th>
                            <th>Cantidad</th>
                            <th>Motivo</th>
                            <th>Usuario</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection conn = null;
                            try {
                                // Usar DataSource en lugar de conexión de aplicación
                                Context initContext = new InitialContext();
                                Context envContext = (Context) initContext.lookup("java:/comp/env");
                                DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
                                conn = ds.getConnection();
                                
                                String sql = "SELECT m.*, p.codigo, p.nombre " +
                                           "FROM movimientos_inventario m " +
                                           "LEFT JOIN productos p ON m.producto_id = p.id " +
                                           "ORDER BY m.fecha DESC LIMIT 100";
                                try (Statement stmt = conn.createStatement(); 
                                     ResultSet rs = stmt.executeQuery(sql)) {
                                    
                                    while (rs.next()) {
                                        String tipo = rs.getString("tipo");
                                        String rowClass = "";
                                        String badgeClass = "";
                                        
                                        if ("entrada".equals(tipo)) {
                                            rowClass = "movimiento-entrada";
                                            badgeClass = "badge-entrada";
                                        } else if ("salida".equals(tipo)) {
                                            rowClass = "movimiento-salida";
                                            badgeClass = "badge-salida";
                                        } else {
                                            rowClass = "movimiento-ajuste";
                                            badgeClass = "badge-ajuste";
                                        }
                        %>
                        <tr class="<%= rowClass %>">
                            <td><%= rs.getInt("id") %></td>
                            <td><%= rs.getTimestamp("fecha") %></td>
                            <td>
                                <div class="fw-bold"><%= rs.getString("codigo") %></div>
                                <div class="small text-muted"><%= rs.getString("nombre") %></div>
                            </td>
                            <td>
                                <span class="badge <%= badgeClass %>">
                                    <i class="fas <%= 
                                        "entrada".equals(tipo) ? "fa-plus-circle" : 
                                        "salida".equals(tipo) ? "fa-minus-circle" : "fa-exchange-alt" 
                                    %> me-1"></i>
                                    <%= tipo.toUpperCase() %>
                                </span>
                            </td>
                            <td class="fw-bold <%= 
                                "entrada".equals(tipo) ? "text-success" : 
                                "salida".equals(tipo) ? "text-danger" : "text-warning" 
                            %>">
                                <%= rs.getInt("cantidad") %>
                            </td>
                            <td><%= rs.getString("motivo") != null ? rs.getString("motivo") : "N/A" %></td>
                            <td><%= rs.getString("usuario") != null ? rs.getString("usuario") : "N/A" %></td>
                            <td>
                                <div class="btn-group">
                                    <button class="btn btn-sm btn-view btn-action ver-movimiento" data-id="<%= rs.getInt("id") %>" title="Ver Detalles">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <form action="GenerarReporteMovimientos" method="get" target="_blank" style="display:inline;">
                                        <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                        <input type="hidden" name="tipo" value="individual">
                                        <button type="submit" class="btn btn-sm btn-print btn-action" title="Imprimir Movimiento">
                                            <i class="fas fa-print"></i>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                                // Fallback a conexión directa
                                try {
                                    Class.forName("org.postgresql.Driver");
                                    String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                                    String user = "postgres";
                                    String password = "123";
                                    conn = DriverManager.getConnection(url, user, password);
                                    
                                    String sql = "SELECT m.*, p.codigo, p.nombre " +
                                               "FROM movimientos_inventario m " +
                                               "LEFT JOIN productos p ON m.producto_id = p.id " +
                                               "ORDER BY m.fecha DESC LIMIT 100";
                                    try (Statement stmt = conn.createStatement(); 
                                         ResultSet rs = stmt.executeQuery(sql)) {
                                        
                                        while (rs.next()) {
                                            String tipo = rs.getString("tipo");
                                            String rowClass = "";
                                            String badgeClass = "";
                                            
                                            if ("entrada".equals(tipo)) {
                                                rowClass = "movimiento-entrada";
                                                badgeClass = "badge-entrada";
                                            } else if ("salida".equals(tipo)) {
                                                rowClass = "movimiento-salida";
                                                badgeClass = "badge-salida";
                                            } else {
                                                rowClass = "movimiento-ajuste";
                                                badgeClass = "badge-ajuste";
                                            }
                        %>
                        <tr class="<%= rowClass %>">
                            <td><%= rs.getInt("id") %></td>
                            <td><%= rs.getTimestamp("fecha") %></td>
                            <td>
                                <div class="fw-bold"><%= rs.getString("codigo") %></div>
                                <div class="small text-muted"><%= rs.getString("nombre") %></div>
                            </td>
                            <td>
                                <span class="badge <%= badgeClass %>">
                                    <i class="fas <%= 
                                        "entrada".equals(tipo) ? "fa-plus-circle" : 
                                        "salida".equals(tipo) ? "fa-minus-circle" : "fa-exchange-alt" 
                                    %> me-1"></i>
                                    <%= tipo.toUpperCase() %>
                                </span>
                            </td>
                            <td class="fw-bold <%= 
                                "entrada".equals(tipo) ? "text-success" : 
                                "salida".equals(tipo) ? "text-danger" : "text-warning" 
                            %>">
                                <%= rs.getInt("cantidad") %>
                            </td>
                            <td><%= rs.getString("motivo") != null ? rs.getString("motivo") : "N/A" %></td>
                            <td><%= rs.getString("usuario") != null ? rs.getString("usuario") : "N/A" %></td>
                            <td>
                                <div class="btn-group">
                                    <button class="btn btn-sm btn-view btn-action ver-movimiento" data-id="<%= rs.getInt("id") %>" title="Ver Detalles">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <form action="GenerarReporteMovimientos" method="get" target="_blank" style="display:inline;">
                                        <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                        <input type="hidden" name="tipo" value="individual">
                                        <button type="submit" class="btn btn-sm btn-print btn-action" title="Imprimir Movimiento">
                                            <i class="fas fa-print"></i>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%
                                        }
                                    }
                                } catch (Exception fallbackException) {
                                    out.println("<tr><td colspan='8' class='text-danger'>Error: " + fallbackException.getMessage() + "</td></tr>");
                                }
                            } finally {
                                if (conn != null) {
                                    try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
                                }
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Modal para Ver Detalles de Movimiento -->
<div class="modal fade" id="modalVerMovimiento" tabindex="-1" aria-labelledby="modalVerMovimientoLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="modalVerMovimientoLabel">
                    <i class="fas fa-eye me-2"></i>Detalles del Movimiento
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="row mb-3">
                    <div class="col-md-6">
                        <strong>ID Movimiento:</strong> <span id="detalle-id"></span>
                    </div>
                    <div class="col-md-6">
                        <strong>Fecha:</strong> <span id="detalle-fecha"></span>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-md-6">
                        <strong>Producto:</strong> <span id="detalle-producto"></span>
                    </div>
                    <div class="col-md-6">
                        <strong>Tipo:</strong> <span id="detalle-tipo"></span>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-md-6">
                        <strong>Cantidad:</strong> <span id="detalle-cantidad"></span>
                    </div>
                    <div class="col-md-6">
                        <strong>Motivo:</strong> <span id="detalle-motivo"></span>
                    </div>
                </div>
                <div class="row mb-3">
                    <div class="col-md-12">
                        <strong>Usuario:</strong> <span id="detalle-usuario"></span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cerrar
                </button>
                <form action="GenerarReporteMovimientos" method="get" target="_blank" style="display:inline;">
                    <input type="hidden" name="id" id="idMovimientoImprimir">
                    <input type="hidden" name="tipo" value="individual">
                    <button type="submit" class="btn btn-print">
                        <i class="fas fa-print me-1"></i>Imprimir
                    </button>
                </form>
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
        // Inicializar DataTable
        dataTable = $('#tablaMovimientos').DataTable({
            language: {
                url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
            },
            pageLength: 25,
            order: [[1, 'desc']],
            dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>'
        });
        
        // Filtro de búsqueda
        $('#filtroBusqueda').on('keyup', function() {
            dataTable.search(this.value).draw();
        });
        
        // Filtro por tipo
        $('#filtroTipo').on('change', function() {
            let valor = this.value;
            if (valor === '') {
                dataTable.columns(3).search('').draw();
            } else {
                dataTable.columns(3).search(valor, true, false).draw();
            }
        });
        
        // Filtro por fecha
        $('#filtroFecha').on('change', function() {
            let fecha = this.value;
            if (fecha) {
                dataTable.columns(1).search(fecha).draw();
            } else {
                dataTable.columns(1).search('').draw();
            }
        });
        
        // Limpiar filtros
        $('#btnLimpiarFiltros').on('click', function() {
            $('#filtroBusqueda').val('');
            $('#filtroTipo').val('');
            $('#filtroFecha').val('');
            dataTable.search('').columns().search('').draw();
        });
        
        // Ver detalles del movimiento
        $(document).on("click", ".ver-movimiento", function(){
            let id = $(this).data("id");
            cargarDetalleMovimiento(id);
        });
    });
    
    // Función para cargar detalles de un movimiento
    function cargarDetalleMovimiento(idMovimiento) {
        $.ajax({
            url: "movimientoscontrolador.jsp?accion=verDetalle&id=" + idMovimiento,
            type: "GET",
            dataType: "json",
            success: function(data) {
                if (data.error) {
                    mostrarMensaje("Error al cargar los detalles: " + data.error, "danger");
                    return;
                }
                
                // Llenar la información del movimiento
                $("#detalle-id").text(data.id);
                $("#detalle-fecha").text(data.fecha);
                $("#detalle-producto").text(data.producto);
                $("#detalle-tipo").text(data.tipo);
                $("#detalle-cantidad").text(data.cantidad);
                $("#detalle-motivo").text(data.motivo || "N/A");
                $("#detalle-usuario").text(data.usuario || "N/A");
                
                // Guardar el ID de movimiento para el botón de imprimir
                $("#idMovimientoImprimir").val(idMovimiento);
                
                // Mostrar el modal
                var modal = new bootstrap.Modal(document.getElementById('modalVerMovimiento'));
                modal.show();
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al cargar los detalles del movimiento: " + error, "danger");
                console.error("Error cargando detalles:", error);
            }
        });
    }
    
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
</script>

</body>
</html>