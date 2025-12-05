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
    <title>Reporte de Compras - Casa LED</title>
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
      <h4><i class="fas fa-lightbulb me-2"></i>CASA LED</h4>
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
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personal</span></a></li>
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
          <li class="nav-item"><a href="reporteCompras.jsp" class="nav-link active"><i class="fas fa-file-invoice-dollar"></i> <span>Reporte Compras</span></a></li>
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
          <div class="opacity-75">Reporte de Compras</div>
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
            <span><i class="fas fa-file-invoice-dollar me-2"></i>Reporte de Compras - Casa LED</span>
        </div>
        <div class="card-body">
            <!-- Filtros -->
            <form id="formFiltros" class="row g-3 mb-4">
                <div class="col-md-3">
                    <label class="form-label">Desde</label>
                    <input type="date" class="form-control" id="desde" name="desde">
                </div>
                <div class="col-md-3">
                    <label class="form-label">Hasta</label>
                    <input type="date" class="form-control" id="hasta" name="hasta">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Proveedor</label>
                    <select class="form-control" id="proveedor" name="proveedor">
                        <option value="">Todos los proveedores</option>
                        <%
                            Statement st = conn.createStatement();
                            ResultSet rs = st.executeQuery("SELECT id, nombre FROM proveedores ORDER BY nombre");
                            while (rs.next()) {
                        %>
                        <option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
                        <%
                            }
                            rs.close();
                            st.close();
                        %>
                    </select>
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="button" id="btnFiltrar" class="btn btn-primary w-100">
                        <i class="fas fa-filter"></i> Filtrar
                    </button>
                </div>
            </form>

            <!-- Resultados -->
            <div class="table-container">
                <table class="table table-hover" id="tablaCompras">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Proveedor</th>
                            <th>Fecha</th>
                            <th>Estado</th>
                            <th>Total</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody id="tablaComprasBody">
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

<!-- Modal Detalle Compra -->
<div class="modal fade" id="modalDetalleCompra" tabindex="-1">
    <div class="modal-dialog modal-xl">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">
                    <i class="fas fa-eye me-2"></i>Detalle de Compra
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body" id="detalleCompraModalBody">
                Cargando...
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                <button type="button" class="btn btn-primary" id="btnImprimirDetalleCompra">
                    <i class="fas fa-print me-1"></i>Imprimir
                </button>
            </div>
        </div>
    </div>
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

// Función para cargar compras con filtros
function cargarCompras() {
    const desde = $("#desde").val();
    const hasta = $("#hasta").val();
    const proveedor = $("#proveedor").val();

    $.ajax({
        url: "reporteComprasAjax.jsp",
        type: "GET",
        data: {
            desde: desde,
            hasta: hasta,
            proveedor: proveedor
        },
        success: function(data) {
            $("#tablaComprasBody").html(data);
        },
        error: function(xhr, status, error) {
            console.error("Error cargando compras:", error);
            mostrarMensaje("Error al cargar las compras: " + error, "danger");
        }
    });
}

// Función para mostrar detalle de compra
function mostrarDetalleCompra(id) {
    $.ajax({
        url: "comprascontrolador.jsp?accion=obtenerDetalle&id=" + id,
        type: "GET",
        dataType: "json",
        success: function(resp){
            console.log("✅ Detalle de compra recibido:", resp);
            if(resp.success) {
                let compra = resp.compra;
                let detalles = resp.detalles;
                
                // Crear contenido del modal
                let contenido = 
                    '<div class="row">' +
                        '<div class="col-md-6">' +
                            '<p><strong>ID Compra:</strong> ' + compra.id + '</p>' +
                            '<p><strong>Proveedor:</strong> ' + compra.proveedor + '</p>' +
                        '</div>' +
                        '<div class="col-md-6">' +
                            '<p><strong>Fecha:</strong> ' + compra.fecha + '</p>' +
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
                        '<td class="moneda-guaranies">' + formatearGuaranies(detalle.precio) + '</td>' +
                        '<td>' + parseFloat(detalle.iva_porcentaje).toFixed(2) + '%</td>' +
                        '<td class="moneda-guaranies">' + formatearGuaranies(detalle.iva_monto) + '</td>' +
                        '<td class="moneda-guaranies">' + formatearGuaranies(detalle.subtotal) + '</td>' +
                        '</tr>';
                });
                
                // Agregar totales
                contenido += 
                            '</tbody>' +
                            '<tfoot>' +
                                '<tr class="table-active">' +
                                    '<td colspan="4" class="text-end fw-bold">Subtotal:</td>' +
                                    '<td colspan="2" class="fw-bold moneda-guaranies">' + formatearGuaranies(compra.subtotal) + '</td>' +
                                '</tr>' +
                                '<tr class="table-active">' +
                                    '<td colspan="4" class="text-end fw-bold">IVA Total:</td>' +
                                    '<td colspan="2" class="fw-bold moneda-guaranies">' + formatearGuaranies(compra.iva) + '</td>' +
                                '</tr>' +
                                '<tr class="table-active">' +
                                    '<td colspan="4" class="text-end fw-bold">Total:</td>' +
                                    '<td colspan="2" class="fw-bold moneda-guaranies">' + formatearGuaranies(compra.total_sin_iva) + '</td>' +
                                '</tr>' +
                            '</tfoot>' +
                        '</table>' +
                    '</div>';
                
                $("#detalleCompraModalBody").html(contenido);
                
                // Configurar botón de impresión
                $("#btnImprimirDetalleCompra").off('click').on('click', function() {
                    imprimirDetalleCompra(id);
                });
                
                $("#modalDetalleCompra").modal('show');
            } else {
                mostrarMensaje(resp.mensaje, "danger");
            }
        },
        error: function(xhr, status, error) {
            console.error("❌ Error obteniendo detalle:", error);
            mostrarMensaje("Error al obtener el detalle de la compra: " + error, "danger");
        }
    });
}

// Función para imprimir compra
function imprimirDetalleCompra(idCompra) {
    console.log("🖨️ Imprimiendo compra ID:", idCompra);
    window.open("comprapdf.jsp?id=" + idCompra, "_blank");
}

// Función para anular compra
function anularCompra(id) {
    if (confirm("¿Seguro que desea anular esta compra?")) {
        $.ajax({
            url: "reporteComprasControlador.jsp",
            type: "POST",
            data: { 
                accion: "anular", 
                id: id 
            },
            success: function(response) {
                mostrarMensaje(response, "success");
                cargarCompras();  // refresca la tabla para mostrar cambios
            },
            error: function(xhr, status, error) {
                mostrarMensaje("Error al anular la compra: " + error, "danger");
            }
        });
    }
}

$(document).ready(function () {
    // Cargar compras al iniciar
    cargarCompras();

    // Filtrar compras
    $("#btnFiltrar").click(function () {
        cargarCompras();
    });

    // Ver detalle compra
    $(document).on("click", ".ver-detalle", function () {
        const id = $(this).data("id");
        mostrarDetalleCompra(id);
    });

    // Anular compra
    $(document).on("click", ".anular-compra", function () {
        const id = $(this).data("id");
        anularCompra(id);
    });

    // Imprimir compra (botón directo en la tabla)
    $(document).on("click", ".imprimir-compra", function(){
        let id = $(this).data("id");
        imprimirDetalleCompra(id);
    });
});
</script>

</body>
</html>