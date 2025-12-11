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
    
    // Procesar parámetros de edición
    String editarId = request.getParameter("editar");
    boolean modoEdicion = (editarId != null);
    
    // Variables del formulario
    String nombreProv = "", ruc = "", rubro = "", telefono = "", email = "", direccion = "";
    
    // Conexión a BD
    Connection conn = null;
    try {
        Context initContext = new InitialContext();
        Context envContext = (Context) initContext.lookup("java:/comp/env");
        DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
        conn = ds.getConnection();
        
        if (modoEdicion) {
            PreparedStatement psEdit = conn.prepareStatement("SELECT * FROM proveedores WHERE id = ?");
            psEdit.setInt(1, Integer.parseInt(editarId));
            ResultSet rsEdit = psEdit.executeQuery();
            if (rsEdit.next()) {
                nombreProv = rsEdit.getString("nombre");
                String rucRaw = rsEdit.getString("ruc");
                if (rucRaw != null && rucRaw.length() > 1) {
                    ruc = rucRaw.substring(0, rucRaw.length() - 1) + "-" + rucRaw.substring(rucRaw.length() - 1);
                } else {
                    ruc = rucRaw;
                }
                rubro = rsEdit.getString("rubro");
                telefono = rsEdit.getString("telefono");
                email = rsEdit.getString("email");
                direccion = rsEdit.getString("direccion");
            }
            rsEdit.close();
            psEdit.close();
        }
    } catch (Exception e) {
        // Fallback a conexión directa
        try {
            Class.forName("org.postgresql.Driver");
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            conn = DriverManager.getConnection(url, user, password);
            
            if (modoEdicion) {
                PreparedStatement psEdit = conn.prepareStatement("SELECT * FROM proveedores WHERE id = ?");
                psEdit.setInt(1, Integer.parseInt(editarId));
                ResultSet rsEdit = psEdit.executeQuery();
                if (rsEdit.next()) {
                    nombreProv = rsEdit.getString("nombre");
                    String rucRaw = rsEdit.getString("ruc");
                    if (rucRaw != null && rucRaw.length() > 1) {
                        ruc = rucRaw.substring(0, rucRaw.length() - 1) + "-" + rucRaw.substring(rucRaw.length() - 1);
                    } else {
                        ruc = rucRaw;
                    }
                    rubro = rsEdit.getString("rubro");
                    telefono = rsEdit.getString("telefono");
                    email = rsEdit.getString("email");
                    direccion = rsEdit.getString("direccion");
                }
                rsEdit.close();
                psEdit.close();
            }
        } catch (Exception fallbackException) {
            out.println("<div class='alert alert-danger'>Error de conexión: " + fallbackException.getMessage() + "</div>");
        }
    }
    
    // Capturar mensajes y errores
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
    
    // Filtro de búsqueda
    String filtroNombre = request.getParameter("buscar");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Gestión de Proveedores - SYSLED</title>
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
          <li class="nav-item"><a href="proveedores.jsp" class="nav-link active"><i class="fas fa-truck"></i> <span>Proveedores</span></a></li>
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
          <div class="opacity-75">Gestión de Proveedores</div>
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

    <!-- Mostrar mensajes del servidor -->
    <%
    if (msg != null) {
        String textoMsg = "";
        String tipoAlerta = "success";
        switch (msg) {
            case "agregado":
                textoMsg = "Proveedor agregado correctamente.";
                break;
            case "modificado":
                textoMsg = "Proveedor modificado correctamente.";
                break;
            case "eliminado":
                textoMsg = "Proveedor eliminado correctamente.";
                break;
            default:
                textoMsg = "";
        }
        if (!textoMsg.isEmpty()) {
    %>
        <div class="alert alert-<%= tipoAlerta %> alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle me-2"></i><%= textoMsg %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
        </div>
    <%
        }
    }

    if (error != null && !error.trim().isEmpty()) {
    %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-triangle me-2"></i><%= error %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
        </div>
    <%
    }
    %>

    <!-- Formulario de Proveedores - DISEÑO MEJORADO -->
<div class="card">
    <div class="card-header d-flex justify-content-between align-items-center">
        <span><i class="fas fa-truck me-2"></i><%= modoEdicion ? "Editar Proveedor" : "Nuevo Proveedor" %></span>
        <div>
            <% if (modoEdicion) { %>
                <a href="proveedores.jsp" class="btn btn-light btn-sm">
                    <i class="fas fa-plus me-1"></i> Nuevo Proveedor
                </a>
            <% } %>
            <a href="ReporteProveedoresPDF?accion=general" class="btn btn-danger btn-sm" target="_blank">
                <i class="fas fa-file-pdf me-1"></i> Reporte General
            </a>
        </div>
    </div>
    
    <div class="card-body">
        <form id="formProveedor" action="proveedorcontrolador.jsp?accion=<%= modoEdicion ? "actualizar" : "insertar" %>" method="post" class="needs-validation" novalidate>
            <% if (modoEdicion) { %>
                <input type="hidden" name="id" value="<%= editarId %>">
            <% } %>

            <div class="row g-3">
                <!-- Columna Izquierda -->
                <div class="col-md-6">
                    <div class="card mb-4 border">
                        <div class="card-header bg-light py-2">
                            <h6 class="mb-0"><i class="fas fa-id-card me-2"></i>Información Principal</h6>
                        </div>
                        <div class="card-body">
                            <div class="mb-3">
                                <label for="nombre" class="form-label fw-bold">Nombre <span class="text-danger">*</span></label>
                                <input type="text" id="nombre" name="nombre" class="form-control form-control-sm" 
                                       required value="<%= nombreProv %>" placeholder="Ej: Distribuidora LED S.A.">
                                <div class="invalid-feedback">
                                    Por favor ingrese el nombre del proveedor.
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="ruc" class="form-label fw-bold">RUC <span class="text-danger">*</span></label>
                                <div class="input-group input-group-sm">
                                    <input type="text" id="ruc" name="ruc" class="form-control" 
                                           required value="<%= ruc %>" placeholder="12345678-9" pattern="\d{1,8}-\d{1}">
                                    <span class="input-group-text"><i class="fas fa-hashtag"></i></span>
                                </div>
                                <div class="form-text">Formato: 8 dígitos - 1 dígito verificador</div>
                                <div class="invalid-feedback">
                                    Formato de RUC inválido. Use: 12345678-9
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="rubro" class="form-label fw-bold">Rubro</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text"><i class="fas fa-briefcase"></i></span>
                                    <input type="text" id="rubro" name="rubro" class="form-control" 
                                           value="<%= rubro %>" placeholder="Ej: Electricidad, Iluminación, Materiales...">
                                </div>
                                <div class="form-text">Ingrese el rubro principal del proveedor</div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Columna Derecha -->
                <div class="col-md-6">
                    <div class="card mb-4 border">
                        <div class="card-header bg-light py-2">
                            <h6 class="mb-0"><i class="fas fa-address-book me-2"></i>Información de Contacto</h6>
                        </div>
                        <div class="card-body">
                            <div class="mb-3">
                                <label for="telefono" class="form-label fw-bold">Teléfono</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text"><i class="fas fa-phone"></i></span>
                                    <input type="tel" id="telefono" name="telefono" class="form-control" 
                                           value="<%= telefono %>" placeholder="0981 123456">
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="email" class="form-label fw-bold">Email</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text"><i class="fas fa-envelope"></i></span>
                                    <input type="email" id="email" name="email" class="form-control" 
                                           value="<%= email %>" placeholder="proveedor@ejemplo.com">
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="direccion" class="form-label fw-bold">Dirección</label>
                                <div class="input-group input-group-sm">
                                    <span class="input-group-text"><i class="fas fa-map-marker-alt"></i></span>
                                    <input type="text" id="direccion" name="direccion" class="form-control" 
                                           value="<%= direccion %>" placeholder="Av. Principal 123, Ciudad">
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Botones de acción -->
            <div class="row mt-3">
                <div class="col-12">
                    <div class="d-flex justify-content-end gap-2">
                        <button type="submit" class="btn btn-<%= modoEdicion ? "warning" : "success" %> btn-sm">
                            <i class="fas fa-<%= modoEdicion ? "edit" : "save" %> me-1"></i>
                            <%= modoEdicion ? "Actualizar Proveedor" : "Guardar Proveedor" %>
                        </button>
                        <% if (modoEdicion) { %>
                            <a href="proveedores.jsp" class="btn btn-outline-secondary btn-sm">
                                <i class="fas fa-times me-1"></i> Cancelar
                            </a>
                        <% } else { %>
                            <button type="reset" class="btn btn-outline-secondary btn-sm">
                                <i class="fas fa-eraser me-1"></i> Limpiar
                            </button>
                        <% } %>
                    </div>
                </div>
            </div>
        </form>
    </div>
</div>

    <!-- Listado de Proveedores -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-list me-2"></i>Listado de Proveedores</span>
            <div class="d-flex align-items-center gap-3">
                <div class="search-container tooltip-container">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" 
                           class="form-control search-input" 
                           id="buscadorProveedores" 
                           placeholder="Buscar proveedores..."
                           autocomplete="off">
                    <button class="search-clear" onclick="limpiarBusqueda()" title="Limpiar búsqueda">
                        <i class="fas fa-times"></i>
                    </button>
                    <div id="resultCounter" class="result-counter"></div>
                    <div class="tooltip-text">
                        <strong>Consejos de búsqueda:</strong><br>
                        • Busca por nombre, RUC o rubro<br>
                        • Presiona Enter para buscar<br>
                        • Haz clic en la X para limpiar
                    </div>
                </div>
                <% if (filtroNombre != null && !filtroNombre.trim().isEmpty()) { %>
                    <a href="proveedores.jsp" class="btn btn-secondary btn-sm">
                        <i class="fas fa-times me-1"></i> Limpiar
                    </a>
                <% } %>
            </div>
        </div>
        
        <div class="card-body">
            <div class="table-responsive">
                <!-- TABLA CON HEADER AZUL DEL PROYECTO -->
                <table id="tablaProveedores" class="table table-hover table-striped table-custom">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombre</th>
                            <th>RUC</th>
                            <th>Rubro</th>
                            <th>Teléfono</th>
                            <th>Email</th>
                            <th width="150">Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaProveedoresBody">
                        <%
                        String query = "SELECT * FROM proveedores";
                        if (filtroNombre != null && !filtroNombre.trim().isEmpty()) {
                            query += " WHERE LOWER(nombre) LIKE LOWER(?) OR LOWER(ruc) LIKE LOWER(?) OR LOWER(rubro) LIKE LOWER(?)";
                        }
                        query += " ORDER BY id DESC";

                        PreparedStatement ps = conn.prepareStatement(query);
                        if (filtroNombre != null && !filtroNombre.trim().isEmpty()) {
                            ps.setString(1, "%" + filtroNombre + "%");
                            ps.setString(2, "%" + filtroNombre + "%");
                            ps.setString(3, "%" + filtroNombre + "%");
                        }
                        ResultSet rs = ps.executeQuery();

                        int totalProveedores = 0;
                        while (rs.next()) {
                            totalProveedores++;
                            String rucRaw = rs.getString("ruc");
                            String rucFormateado = rucRaw != null && rucRaw.length() > 1
                                    ? rucRaw.substring(0, rucRaw.length() - 1) + "-" + rucRaw.substring(rucRaw.length() - 1)
                                    : rucRaw;
                        %>
                            <tr>
                                <td><strong><%= rs.getInt("id") %></strong></td>
                                <td><%= rs.getString("nombre") %></td>
                                <td><%= rucFormateado %></td>
                                <td><%= rs.getString("rubro") != null ? rs.getString("rubro") : "<span class='text-muted'>Sin rubro</span>" %></td>
                                <td>
                                    <% if (rs.getString("telefono") != null && !rs.getString("telefono").trim().isEmpty()) { %>
                                        <a href="tel:<%= rs.getString("telefono") %>" class="text-decoration-none">
                                            <i class="fas fa-phone me-1"></i><%= rs.getString("telefono") %>
                                        </a>
                                    <% } else { %>
                                        <span class="text-muted">N/A</span>
                                    <% } %>
                                </td>
                                <td>
                                    <% if (rs.getString("email") != null && !rs.getString("email").trim().isEmpty()) { %>
                                        <a href="mailto:<%= rs.getString("email") %>" class="text-decoration-none">
                                            <i class="fas fa-envelope me-1"></i><%= rs.getString("email") %>
                                        </a>
                                    <% } else { %>
                                        <span class="text-muted">N/A</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="btn-group btn-group-sm">
                                        <a href="proveedores.jsp?editar=<%= rs.getInt("id") %>" 
                                           class="btn btn-outline-warning btn-action" title="Editar">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <a href="proveedorcontrolador.jsp?accion=eliminar&id=<%= rs.getInt("id") %>" 
                                           class="btn btn-outline-danger btn-action" title="Eliminar"
                                           onclick="return confirm('¿Está seguro que desea eliminar este proveedor?');">
                                            <i class="fas fa-trash"></i>
                                        </a>
                                        <!-- Botón de reporte individual -->
                                        <a href="ReporteProveedoresPDF?accion=individual&id=<%= rs.getInt("id") %>" 
                                           class="btn btn-outline-info btn-action" title="Imprimir Ficha" target="_blank">
                                            <i class="fas fa-print"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        <%
                        }
                        rs.close();
                        ps.close();
                        
                        if (totalProveedores == 0) {
                        %>
                            <tr class="no-results">
                                <td colspan="7">
                                    <i class="fas fa-search"></i>
                                    <div class="h5">No se encontraron proveedores</div>
                                    <small><%= filtroNombre != null ? "Intenta con otro término de búsqueda" : "No hay proveedores registrados aún" %></small>
                                </td>
                            </tr>
                        <%
                        }
                        
                        // Cerrar conexión
                        if (conn != null) {
                            try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
                        }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>

<script>
    // Variable global para almacenar todos los proveedores
    let todosProveedores = "";
    let dataTable = null;
    let searchTimeout = null;

    $(document).ready(function() {
        // Guardar el HTML original de la tabla
        todosProveedores = $('#tablaProveedoresBody').html();
        
        // Inicializar DataTable
        dataTable = $('#tablaProveedores').DataTable({
            language: {
                url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
            },
            pageLength: 25,
            order: [[1, 'asc']],
            dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>',
            initComplete: function() {
                actualizarContadorProveedores();
            }
        });
        
        // Formatear RUC automáticamente
        $('#ruc').on('input', function() {
            let value = $(this).val().replace(/[^\d]/g, '');
            if (value.length > 1) {
                value = value.substring(0, value.length - 1) + '-' + value.substring(value.length - 1);
            }
            $(this).val(value);
        });
        
        // Validación del formulario
        $('#formProveedor').on('submit', function(e) {
            let ruc = $('#ruc').val();
            if (!validarRUC(ruc)) {
                e.preventDefault();
                mostrarMensaje('El formato del RUC no es válido. Debe tener el formato: 12345678-9', 'warning');
                $('#ruc').focus();
            }
        });
        
        // Buscar al escribir
        $('#buscadorProveedores').on('keyup', function() {
            filtrarProveedores();
        });
        
        // Buscar al presionar Enter
        $('#buscadorProveedores').keypress(function(e) {
            if (e.which === 13) {
                filtrarProveedores();
                return false; // Prevenir submit
            }
        });
        
        // Mostrar/ocultar botón de limpiar según contenido
        $('#buscadorProveedores').on('input', function() {
            if ($(this).val() !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
        });
        
        // Auto-focus en el buscador después de cargar
        setTimeout(function() {
            $('#buscadorProveedores').focus();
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
        
        // Mostrar contador inicial
        actualizarContadorProveedores();
    });
    
    // Función para filtrar proveedores con debounce
    function filtrarProveedores() {
        clearTimeout(searchTimeout);
        
        // Mostrar loader mientras busca
        $('#resultCounter').html('<i class="fas fa-spinner fa-spin"></i>');
        
        searchTimeout = setTimeout(function() {
            const busqueda = $('#buscadorProveedores').val().toLowerCase().trim();
            
            // Mostrar/ocultar botón de limpiar
            if (busqueda !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
            
            if (busqueda === '') {
                // Restaurar tabla original
                $('#tablaProveedoresBody').html(todosProveedores);
                dataTable.destroy();
                dataTable = $('#tablaProveedores').DataTable({
                    language: {
                        url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
                    },
                    pageLength: 25,
                    order: [[1, 'asc']],
                    dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>',
                    initComplete: function() {
                        actualizarContadorProveedores();
                    }
                });
                actualizarContadorProveedores();
                return;
            }
            
            // Filtrar localmente usando DataTables
            dataTable.search(busqueda).draw();
            
            // Obtener número de filas visibles después de filtrar
            const visibleRows = dataTable.rows({ search: 'applied' }).count();
            const totalRows = dataTable.rows().count();
            
            actualizarContadorProveedores(visibleRows, busqueda, totalRows);
        }, 300); // Debounce de 300ms
    }
    
    // Función para limpiar la búsqueda
    function limpiarBusqueda() {
        $('#buscadorProveedores').val('');
        $('.search-clear').css('display', 'none');
        
        // Restaurar tabla original
        $('#tablaProveedoresBody').html(todosProveedores);
        dataTable.destroy();
        dataTable = $('#tablaProveedores').DataTable({
            language: {
                url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
            },
            pageLength: 25,
            order: [[1, 'asc']],
            dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>',
            initComplete: function() {
                actualizarContadorProveedores();
            }
        });
        
        actualizarContadorProveedores();
        $('#buscadorProveedores').focus();
        
        // Animación sutil
        $('.search-input').addClass('search-cleared');
        setTimeout(function() {
            $('.search-input').removeClass('search-cleared');
        }, 300);
    }
    
    // Función para actualizar el contador de proveedores
    function actualizarContadorProveedores(filtrados = null, busqueda = '', total = 0) {
        let texto = '';
        
        if (filtrados !== null && busqueda !== '') {
            if (filtrados === 0) {
                texto = 'No se encontraron resultados';
            } else if (filtrados === 1) {
                texto = '1 proveedor encontrado';
            } else {
                texto = filtrados + ' de ' + total + ' proveedores';
            }
        } else {
            // Contar filas reales en la tabla
            const tempDiv = $('<div>').html(todosProveedores);
            const totalProveedores = tempDiv.find('tr').filter(function() {
                return !$(this).hasClass('no-results');
            }).length;
            
            if (totalProveedores === 1) {
                texto = '1 proveedor en total';
            } else if (totalProveedores === 0) {
                texto = 'No hay proveedores registrados';
            } else {
                texto = totalProveedores + ' proveedores en total';
            }
        }
        
        // Actualizar el contador con animación
        $('#resultCounter').fadeOut(100, function() {
            $(this).text(texto).fadeIn(200);
        });
    }
    
    function validarRUC(ruc) {
        // Validar formato básico de RUC paraguayo
        const regex = /^\d{1,8}-\d{1}$/;
        return regex.test(ruc);
    }
    
    function mostrarMensaje(texto, tipo = "success") {
        $("#mensaje").removeClass("alert-success alert-danger alert-warning")
                     .addClass("alert-" + tipo)
                     .find("#mensajeTexto").text(texto);
        $("#mensaje").fadeIn();
        setTimeout(() => { $("#mensaje").fadeOut(); }, 5000);
    }
</script>

</body>
</html>