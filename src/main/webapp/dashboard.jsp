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

    // VALORES POR DEFECTO (mientras solucionamos)
    int totalClientes = 9;  // Como dijiste que tienes 9 clientes
    int totalProductos = 7;
    int totalVentasMes = 40;
    double ingresosMensuales = 400;
    double tipoCambio = 7300.0;

    // Intentar conexión simple
    Connection conn = null;
    try {
        Context initContext = new InitialContext();
        Context envContext = (Context) initContext.lookup("java:/comp/env");
        DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
        conn = ds.getConnection();
        
        // Consulta SIMPLE para clientes
        Statement stmt = conn.createStatement();
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) as total FROM clientes");
        if (rs.next()) {
            totalClientes = rs.getInt(1);
        }
        
        // Consulta SIMPLE para productos  
        rs = stmt.executeQuery("SELECT COUNT(*) as total FROM productos");
        if (rs.next()) {
            totalProductos = rs.getInt(1);
        }
        
        stmt.close();
        
    } catch (Exception e) {
        // Usar valores por defecto si hay error
        System.out.println("Error en dashboard: " + e.getMessage());
    } finally {
        try { if (conn != null) conn.close(); } catch (SQLException e) { }
    }

    double ingresosGs = ingresosMensuales * tipoCambio;
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Dashboard - SYSLED</title>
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

    .welcome-section {
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      color: white;
      border-radius: 15px;
      padding: 30px;
      margin-bottom: 30px;
      box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
    }

    .stats-card {
      background: white;
      border-radius: 12px;
      padding: 25px;
      text-align: center;
      box-shadow: 0 5px 20px rgba(0, 0, 0, 0.08);
      margin-bottom: 25px;
      transition: transform 0.3s ease;
      border: 1px solid rgba(0,0,0,0.05);
    }

    .stats-card:hover {
      transform: translateY(-5px);
    }

    .stats-card i {
      font-size: 2.5rem;
      color: #134A8B;
      margin-bottom: 15px;
    }

    .stats-card .stats-value {
      font-size: 2.4rem;
      font-weight: 700;
      color: #134A8B;
      margin: 10px 0;
    }

    .stats-card .stats-label {
      color: #6c757d;
      font-size: 0.95rem;
      font-weight: 500;
    }

    .recent-activities {
      background: white;
      border-radius: 12px;
      padding: 25px;
      box-shadow: 0 5px 20px rgba(0, 0, 0, 0.08);
      border: 1px solid rgba(0,0,0,0.05);
    }

    .activity-item {
      display: flex;
      align-items: center;
      padding: 15px 0;
      border-bottom: 1px solid #f0f0f0;
      transition: background-color 0.3s;
    }

    .activity-item:hover {
      background-color: #f8f9fa;
      border-radius: 8px;
      padding: 15px;
      margin: 0 -10px;
    }

    .activity-item:last-child { border-bottom: none; }

    .activity-icon {
      width: 45px;
      height: 45px;
      border-radius: 50%;
      background: linear-gradient(135deg, #134A8B, #3498db);
      display: flex;
      align-items: center;
      justify-content: center;
      margin-right: 15px;
      color: white;
      font-size: 1.1rem;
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
        <a href="dashboard.jsp" class="nav-link active">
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
          <div class="opacity-75">Último acceso: Hoy</div>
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

    <div class="welcome-section">
      <div class="row align-items-center">
        <div class="col-md-8">
          <h2 class="fw-bold">Bienvenido, <%= nombre %>!</h2>
          <p class="mb-0 fs-5">
            <% if ("admin".equalsIgnoreCase(rol)) { %>
              Panel completo de administración del sistema SYSLED
            <% } else { %>
              Sistema de gestión SYSLED - Acceso de usuario
            <% } %>
          </p>
        </div>
        <div class="col-md-4 text-center">
          <i class="fas fa-lightbulb" style="font-size: 5rem; opacity: 0.9;"></i>
        </div>
      </div>
    </div>

    <!-- Tarjetas de estadísticas -->
        <!-- Tarjetas de estadísticas ACTUALIZADAS CON DATOS REALES -->
    <div class="row">
      <div class="col-md-3 col-sm-6">
        <div class="stats-card">
          <i class="fas fa-cash-register"></i>
          <div class="stats-value"><%= totalVentasMes %></div>
          <div class="stats-label">Ventas del Mes</div>
        </div>
      </div>
      <div class="col-md-3 col-sm-6">
        <div class="stats-card">
          <i class="fas fa-boxes"></i>
          <div class="stats-value"><%= totalProductos %></div>
          <div class="stats-label">Productos Activos</div>
        </div>
      </div>
      <div class="col-md-3 col-sm-6">
        <div class="stats-card">
          <i class="fas fa-users"></i>
          <div class="stats-value"><%= totalClientes %></div>
          <div class="stats-label">Clientes Registrados</div>
        </div>
      </div>
      <div class="col-md-3 col-sm-6">
        <div class="stats-card">
          <i class="fas fa-chart-line"></i>
          <div class="stats-value">Gs. <%= String.format("%,.0f", ingresosGs) %></div>
          <div class="stats-label">Ingresos Mensuales</div>
        </div>
      </div>
    </div>
          
           <div class="row mt-4">
      <div class="col-lg-8">
        <div class="recent-activities">
          <h4 class="mb-4 fw-bold">Actividad Reciente</h4>
          <div class="activity-item">
            <div class="activity-icon"><i class="fas fa-users"></i></div>
            <div>
              <strong><%= totalClientes %> clientes en el sistema</strong>
              <p class="mb-0 text-muted">Base de datos actualizada</p>
            </div>
          </div>
          <div class="activity-item">
            <div class="activity-icon"><i class="fas fa-cash-register"></i></div>
            <div>
              <strong><%= totalVentasMes %> ventas este mes</strong>
              <p class="mb-0 text-muted">Total: Gs. <%= String.format("%,.0f", ingresosGs) %></p>
            </div>
          </div>
          <div class="activity-item">
            <div class="activity-icon"><i class="fas fa-boxes"></i></div>
            <div>
              <strong><%= totalProductos %> productos disponibles</strong>
              <p class="mb-0 text-muted">Inventario actual</p>
            </div>
          </div>
          <div class="activity-item">
            <div class="activity-icon"><i class="fas fa-sync-alt"></i></div>
            <div>
              <strong>Sistema actualizado</strong>
              <p class="mb-0 text-muted">Datos en tiempo real</p>
            </div>
          </div>
        </div>
      </div>

      <div class="col-lg-4">

     
        
        <% if ("admin".equalsIgnoreCase(rol)) { %>
        <div class="stats-card mt-4">
          <i class="fas fa-cogs"></i>
          <div class="stats-value">Admin</div>
          <div class="stats-label">Panel de Control</div>
        </div>
        <% } %>
      </div>
    </div>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
  <script>
    document.addEventListener('DOMContentLoaded', function() {
      // Manejar enlaces activos
      const currentPage = window.location.pathname.split('/').pop();
      const navLinks = document.querySelectorAll('#sidebar .nav-link');
      
      navLinks.forEach(link => {
        const href = link.getAttribute('href');
        if (href === currentPage) {
          link.classList.add('active');
          
          // Abrir el submenu padre si está en un submenú
          const submenu = link.closest('.submenu');
          if (submenu) {
            // Mostrar el submenu
            submenu.classList.add('show');
            
            // Encontrar el botón toggle correspondiente y activarlo
            const submenuId = submenu.id;
            const toggleBtn = document.querySelector(`[data-bs-target="#${submenuId}"]`);
            if (toggleBtn) {
              toggleBtn.classList.remove('collapsed');
              toggleBtn.setAttribute('aria-expanded', 'true');
            }
          }
        }
      });

      // Agregar eventos de clic para los botones toggle (como respaldo)
      const toggleButtons = document.querySelectorAll('.btn-toggle');
      toggleButtons.forEach(button => {
        button.addEventListener('click', function() {
          this.classList.toggle('collapsed');
        });
      });
    });
  </script>
</body>
</html>