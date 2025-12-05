<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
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
    <title>Reporte de Inventario - SYSLED</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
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

        .stock-bajo { background-color: #fff3cd; color: #856404; }
        .stock-critico { background-color: #f8d7da; color: #721c24; }
        .stock-normal { background-color: #d1edff; color: #0c5460; }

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
          <li class="nav-item"><a href="clientes.jsp" class="nav-link"><i class="fas fa-users"></i> <span>Clientes</span></a></li>
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personales</span></a></li>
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
          <li class="nav-item"><a href="reporteInventario.jsp" class="nav-link active"><i class="fas fa-boxes"></i> <span>Reporte Inventario</span></a></li>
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
          <div class="opacity-75">Reporte de Inventario</div>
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

    <div class="card">
        <div class="card-header">
            <span><i class="fas fa-boxes me-2"></i>Reporte de Inventario - Casa LED</span>
            <button type="button" id="btnImprimirReporte" class="btn btn-success btn-sm float-end">
                <i class="fas fa-print me-1"></i> Imprimir Reporte
            </button>
        </div>
        <div class="card-body">
            <!-- Resultados -->
            <div class="table-container">
                <table class="table table-hover" id="tablaInventario">
                    <thead>
                        <tr>
                            <th>Código</th>
                            <th>Producto</th>
                            <th>Categoría</th>
                            <th>Stock</th>
                            <th>Precio Venta</th>
                            <th>Precio Costo</th>
                            <th>Última Entrada</th>
                            <th>Última Salida</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaInventarioBody">
                        <!-- Los datos se cargarán aquí via AJAX -->
                    </tbody>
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

<script>
// Función para formatear números en guaraníes
function formatearGuaranies(monto) {
    return 'Gs. ' + parseInt(monto).toLocaleString('es-PY');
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

// Función para cargar inventario
function cargarInventario() {
    $.ajax({
        url: "reporteInventarioAjax.jsp",
        type: "GET",
        success: function(data) {
            $("#tablaInventarioBody").html(data);
        },
        error: function(xhr, status, error) {
            console.error("Error cargando inventario:", error);
            mostrarMensaje("Error al cargar el inventario: " + error, "danger");
        }
    });
}

// Función para ver detalle del producto
function verDetalleProducto(id) {
    // Aquí puedes implementar la lógica para ver el detalle del producto
    alert("Ver detalle del producto ID: " + id);
}

// Función para imprimir reporte general
function imprimirReporteGeneral() {
    window.open("ReporteInventarioPDF", "_blank");
}

// Función para imprimir reporte individual
function imprimirProductoIndividual(id) {
    window.open("ReporteInventarioPDF?id=" + id, "_blank");
}

$(document).ready(function () {
    // Cargar inventario al iniciar
    cargarInventario();

    // Imprimir reporte general
    $("#btnImprimirReporte").click(function() {
        imprimirReporteGeneral();
    });

    // Ver detalle producto
    $(document).on("click", ".ver-detalle", function () {
        const id = $(this).data("id");
        verDetalleProducto(id);
    });

    // Imprimir producto individual
    $(document).on("click", ".imprimir-producto", function(){
        const id = $(this).data("id");
        imprimirProductoIndividual(id);
    });
});
</script>

</body>
</html>