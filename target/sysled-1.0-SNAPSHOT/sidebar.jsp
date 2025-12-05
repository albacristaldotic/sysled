<style>
  /* Fondo azul oscuro para el sidebar */
  #sidebar {
    background-color: #0d6efd !important; /* azul bootstrap primary */
  }

  /* Links normales */
  #sidebar .nav-link {
    color: #ffffff;
  }

  /* Link activo */
  #sidebar .nav-link.active {
    background-color: #0b5ed7; /* azul un poco más oscuro */
    font-weight: 600;
  }

  /* Link hover */
  #sidebar .nav-link:hover {
    background-color: #0a58ca;
    color: #fff;
  }

  /* Botones de submenu */
  .btn-toggle {
    background: none;
    border: none;
    color: white;
    width: 100%;
    text-align: left;
    padding: 10px;
    font-weight: 600;
    cursor: pointer;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }

  .btn-toggle .icon {
    transition: transform 0.3s ease;
  }

  .btn-toggle.collapsed .icon {
    transform: rotate(-90deg);
  }

  .submenu {
    list-style: none;
    padding-left: 1.5rem;
    margin: 0;
  }

  /* animación suave */
  .collapse {
    transition: height 0.3s ease;
  }
</style>

<div id="sidebar" class="d-flex flex-column flex-shrink-0 p-3 text-white" 
     style="width: 220px; height: 100vh; position: fixed; top: 0; left: 0; overflow-y: auto; z-index: 1000;">
  
  <a href="dashboard.jsp" class="d-flex align-items-center mb-3 mb-md-0 me-md-auto text-white text-decoration-none">
    <i class="fas fa-lightbulb fs-4 me-2"></i>
    <span class="fs-5 fw-semibold text-white">CASA LED</span>
  </a>
  <hr class="text-white">

  <!-- Referenciales -->
  <div class="nav-item">
    <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuReferenciales" aria-expanded="false">
      <span><i class="fas fa-folder-open me-2"></i> Referenciales</span>
      <i class="fas fa-chevron-down icon"></i>
    </button>
    <ul class="submenu collapse" id="submenuReferenciales">
      <li><a href="categorias.jsp" class="nav-link <%= request.getRequestURI().endsWith("categorias.jsp") ? "active" : "text-white" %>"><i class="fas fa-tags me-2"></i> Categorías</a></li>
      <li><a href="productos.jsp" class="nav-link <%= request.getRequestURI().endsWith("productos.jsp") ? "active" : "text-white" %>"><i class="fas fa-box-open me-2"></i> Productos</a></li>
      <li><a href="clientes.jsp" class="nav-link <%= request.getRequestURI().endsWith("clientes.jsp") ? "active" : "text-white" %>"><i class="fas fa-users me-2"></i> Clientes</a></li>
      <li><a href="personales.jsp" class="nav-link <%= request.getRequestURI().endsWith("personales.jsp") ? "active" : "text-white" %>"><i class="fas fa-id-badge me-2"></i> Personal</a></li>
      <li><a href="proveedores.jsp" class="nav-link <%= request.getRequestURI().endsWith("proveedores.jsp") ? "active" : "text-white" %>"><i class="fas fa-truck me-2"></i> Proveedores</a></li>
      <li><a href="usuarios.jsp" class="nav-link <%= request.getRequestURI().endsWith("usuarios.jsp") ? "active" : "text-white" %>"><i class="fas fa-user-cog me-2"></i> Usuarios</a></li>
      <li><a href="inventario.jsp" class="nav-link <%= request.getRequestURI().endsWith("inventario.jsp") ? "active" : "text-white" %>"><i class="fas fa-boxes me-2"></i> Inventario</a></li>
    </ul>
  </div>

  <!-- Procesos -->
  <div class="nav-item">
    <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuProcesos" aria-expanded="false">
      <span><i class="fas fa-cogs me-2"></i> Procesos</span>
      <i class="fas fa-chevron-down icon"></i>
    </button>
    <ul class="submenu collapse" id="submenuProcesos">
      <li><a href="compras.jsp" class="nav-link <%= request.getRequestURI().endsWith("compras.jsp") ? "active" : "text-white" %>"><i class="fas fa-shopping-cart me-2"></i> Compras</a></li>
      <li><a href="ventas.jsp" class="nav-link <%= request.getRequestURI().endsWith("ventas.jsp") ? "active" : "text-white" %>"><i class="fas fa-cash-register me-2"></i> Ventas</a></li>
      <li><a href="caja.jsp" class="nav-link <%= request.getRequestURI().endsWith("caja.jsp") ? "active" : "text-white" %>"><i class="fas fa-wallet me-2"></i> Caja</a></li>
      <li><a href="ajustarStock.jsp" class="nav-link <%= request.getRequestURI().endsWith("ajustarStock.jsp") ? "active" : "text-white" %>"><i class="fas fa-exchange-alt me-2"></i> Ajustar Stock</a></li>
    </ul>
  </div>

  <!-- Reportes -->
  <div class="nav-item">
    <button class="btn-toggle collapsed" data-bs-toggle="collapse" data-bs-target="#submenuReportes" aria-expanded="false">
      <span><i class="fas fa-chart-bar me-2"></i> Reportes</span>
      <i class="fas fa-chevron-down icon"></i>
    </button>
    <ul class="submenu collapse" id="submenuReportes">
      <li><a href="reporteCompras.jsp" class="nav-link <%= request.getRequestURI().endsWith("reporteCompras.jsp") ? "active" : "text-white" %>"><i class="fas fa-file-invoice-dollar me-2"></i> Reporte Compras</a></li>
      <li><a href="reporteVentas.jsp" class="nav-link <%= request.getRequestURI().endsWith("reporteVentas.jsp") ? "active" : "text-white" %>"><i class="fas fa-chart-line me-2"></i> Reporte Ventas</a></li>
      <li><a href="movimientosInventario.jsp" class="nav-link <%= request.getRequestURI().endsWith("movimientosInventario.jsp") ? "active" : "text-white" %>"><i class="fas fa-history me-2"></i> Movimientos</a></li>
    </ul>
  </div>
</div>
