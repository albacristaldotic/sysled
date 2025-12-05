<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.net.URLEncoder" %>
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

    // Procesar el formulario si se envió
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        Connection conn = null;
        try {
            // CONEXIÓN DIRECTA
            Class.forName("org.postgresql.Driver");
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            conn = DriverManager.getConnection(url, user, password);
            
            // Verificar si existe la columna usuario
            boolean tieneColumnaUsuario = false;
            try {
                DatabaseMetaData meta = conn.getMetaData();
                ResultSet columns = meta.getColumns(null, null, "movimientos_inventario", "usuario");
                tieneColumnaUsuario = columns.next();
                columns.close();
            } catch (Exception e) {
                // Si hay error al verificar, asumir que no existe
                tieneColumnaUsuario = false;
            }
            
            String productId = request.getParameter("producto_id");
            String tipoAjuste = request.getParameter("tipo_ajuste");
            String cantidadStr = request.getParameter("cantidad");
            String motivo = request.getParameter("motivo");
            
            // Validar parámetros
            if (productId == null || productId.trim().isEmpty()) {
                throw new Exception("Debe seleccionar un producto");
            }
            if (tipoAjuste == null || tipoAjuste.trim().isEmpty()) {
                throw new Exception("Debe seleccionar un tipo de ajuste");
            }
            if (cantidadStr == null || cantidadStr.trim().isEmpty()) {
                throw new Exception("Debe ingresar una cantidad");
            }
            
            int cantidad = Integer.parseInt(cantidadStr);
            if (cantidad <= 0) {
                throw new Exception("La cantidad debe ser mayor a 0");
            }
            
            int nuevaCantidad = 0;
            String nombreProducto = "";
            int stockActual = 0;
            
            // Obtener stock actual y nombre del producto
            String sqlSelect = "SELECT cantidad, nombre FROM productos WHERE id = ?";
            PreparedStatement pstmtSelect = conn.prepareStatement(sqlSelect);
            pstmtSelect.setInt(1, Integer.parseInt(productId));
            ResultSet rs = pstmtSelect.executeQuery();
            
            if (rs.next()) {
                stockActual = rs.getInt("cantidad");
                nombreProducto = rs.getString("nombre");
                
                if ("entrada".equals(tipoAjuste)) {
                    nuevaCantidad = stockActual + cantidad;
                } else if ("salida".equals(tipoAjuste)) {
                    nuevaCantidad = stockActual - cantidad;
                    if (nuevaCantidad < 0) nuevaCantidad = 0;
                } else if ("ajuste".equals(tipoAjuste)) {
                    nuevaCantidad = cantidad;
                }
            } else {
                throw new Exception("Producto no encontrado en la base de datos");
            }
            rs.close();
            pstmtSelect.close();
            
            // Iniciar transacción
            conn.setAutoCommit(false);
            
            try {
                // Actualizar stock
                String sqlUpdate = "UPDATE productos SET cantidad = ? WHERE id = ?";
                PreparedStatement pstmtUpdate = conn.prepareStatement(sqlUpdate);
                pstmtUpdate.setInt(1, nuevaCantidad);
                pstmtUpdate.setInt(2, Integer.parseInt(productId));
                pstmtUpdate.executeUpdate();
                pstmtUpdate.close();
                
                // Registrar movimiento (con o sin columna usuario)
                String sqlMovimiento;
                PreparedStatement pstmtMovimiento;
                
                if (tieneColumnaUsuario) {
                    sqlMovimiento = "INSERT INTO movimientos_inventario (producto_id, tipo, cantidad, motivo, fecha, usuario) VALUES (?, ?, ?, ?, NOW(), ?)";
                    pstmtMovimiento = conn.prepareStatement(sqlMovimiento);
                    pstmtMovimiento.setInt(1, Integer.parseInt(productId));
                    pstmtMovimiento.setString(2, tipoAjuste);
                    pstmtMovimiento.setInt(3, cantidad);
                    pstmtMovimiento.setString(4, motivo != null ? motivo : "Ajuste de stock");
                    pstmtMovimiento.setString(5, nombre);
                } else {
                    sqlMovimiento = "INSERT INTO movimientos_inventario (producto_id, tipo, cantidad, motivo, fecha) VALUES (?, ?, ?, ?, NOW())";
                    pstmtMovimiento = conn.prepareStatement(sqlMovimiento);
                    pstmtMovimiento.setInt(1, Integer.parseInt(productId));
                    pstmtMovimiento.setString(2, tipoAjuste);
                    pstmtMovimiento.setInt(3, cantidad);
                    pstmtMovimiento.setString(4, motivo != null ? motivo : "Ajuste de stock - Usuario: " + nombre);
                }
                
                pstmtMovimiento.executeUpdate();
                pstmtMovimiento.close();
                
                // Confirmar transacción
                conn.commit();
                
                String mensajeExito = "Stock actualizado correctamente. " +
                    "Producto: " + nombreProducto + ". " +
                    "Stock anterior: " + stockActual + ". " +
                    "Stock nuevo: " + nuevaCantidad + ".";
                
                response.sendRedirect("inventario.jsp?mensaje=" + URLEncoder.encode(mensajeExito, "UTF-8") + "&tipo=success");
                return;
                
            } catch (Exception e) {
                // Revertir transacción en caso de error
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            String mensajeError = "Error al ajustar stock: " + e.getMessage();
            response.sendRedirect("ajustarStock.jsp?mensaje=" + URLEncoder.encode(mensajeError, "UTF-8") + "&tipo=danger");
            return;
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    }

    // Obtener productos para el select
    Connection conn = null;
    java.util.List<String[]> productos = new java.util.ArrayList<>();
    try {
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        String sql = "SELECT id, nombre, cantidad FROM productos ORDER BY nombre";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            String[] producto = new String[3];
            producto[0] = rs.getString("id");
            producto[1] = rs.getString("nombre");
            producto[2] = rs.getString("cantidad");
            productos.add(producto);
        }
        rs.close();
        pstmt.close();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ajustar Stock - SYSLED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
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

        .form-label {
            font-weight: 600;
            color: var(--dark-color);
        }

        .stock-info {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 15px;
            margin-top: 10px;
            border-left: 4px solid var(--primary-color);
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
          <li class="nav-item"><a href="personales.jsp" class="nav-link"><i class="fas fa-id-badge"></i> <span>Personal</span></a></li>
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
          <li class="nav-item"><a href="ajustarStock.jsp" class="nav-link active"><i class="fas fa-exchange-alt"></i> <span>Ajustar Stock</span></a></li>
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
          <div class="opacity-75">Ajuste de Stock</div>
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

    <!-- Mensajes de alerta -->
    <%
        String mensaje = request.getParameter("mensaje");
        String tipo = request.getParameter("tipo");
        if (mensaje != null) {
    %>
    <div class="alert alert-<%= tipo != null ? tipo : "info" %> alert-dismissible fade show">
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        <%= mensaje %>
    </div>
    <% } %>

    <div class="card">
        <div class="card-header">
            <i class="fas fa-exchange-alt me-2"></i>Ajustar Stock de Productos
        </div>
        
        <div class="card-body">
            <form method="POST" id="formAjusteStock">
                <div class="row">
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="producto_id" class="form-label">Producto *</label>
                            <select class="form-select" name="producto_id" id="producto_id" required>
                                <option value="">Seleccionar producto...</option>
                                <% for (String[] producto : productos) { %>
                                <option value="<%= producto[0] %>" data-stock="<%= producto[2] %>">
                                    <%= producto[1] %> (Stock: <%= producto[2] %>)
                                </option>
                                <% } %>
                            </select>
                        </div>
                    </div>
                    
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="tipo_ajuste" class="form-label">Tipo de Ajuste *</label>
                            <select class="form-select" name="tipo_ajuste" id="tipo_ajuste" required>
                                <option value="">Seleccionar tipo...</option>
                                <option value="entrada">Entrada de Stock</option>
                                <option value="salida">Salida de Stock</option>
                                <option value="ajuste">Ajuste Manual</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="row">
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="cantidad" class="form-label">Cantidad *</label>
                            <input type="number" class="form-control" name="cantidad" id="cantidad" 
                                   min="1" required placeholder="Ingrese la cantidad">
                        </div>
                    </div>
                    
                    <div class="col-md-6">
                        <div class="mb-3">
                            <label for="motivo" class="form-label">Motivo del Ajuste</label>
                            <textarea class="form-control" name="motivo" id="motivo" rows="2" 
                                      placeholder="Descripción del motivo del ajuste"></textarea>
                        </div>
                    </div>
                </div>

                <!-- Información del stock actual -->
                <div id="stockInfo" class="stock-info" style="display: none;">
                    <h6 class="mb-2"><i class="fas fa-info-circle me-2"></i>Información del Producto</h6>
                    <div class="row">
                        <div class="col-md-4">
                            <strong>Stock Actual:</strong> <span id="stockActual">0</span>
                        </div>
                        <div class="col-md-4">
                            <strong>Nuevo Stock:</strong> <span id="nuevoStock">0</span>
                        </div>
                        <div class="col-md-4">
                            <strong>Diferencia:</strong> <span id="diferencia">0</span>
                        </div>
                    </div>
                </div>

                <div class="mt-4">
                    <button type="submit" class="btn btn-success">
                        <i class="fas fa-save me-1"></i> Aplicar Ajuste
                    </button>
                    <button type="reset" class="btn btn-secondary">
                        <i class="fas fa-undo me-1"></i> Limpiar
                    </button>
                    <a href="inventario.jsp" class="btn btn-outline-primary">
                        <i class="fas fa-arrow-left me-1"></i> Volver al Inventario
                    </a>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    $(document).ready(function() {
        // Calcular nuevo stock cuando cambien los valores
        function calcularNuevoStock() {
            const productoSelect = $('#producto_id');
            const tipoAjuste = $('#tipo_ajuste').val();
            const cantidad = parseInt($('#cantidad').val()) || 0;
            const stockActual = parseInt(productoSelect.find('option:selected').data('stock')) || 0;
            
            let nuevoStock = stockActual;
            let diferencia = 0;
            
            if (tipoAjuste && cantidad > 0) {
                switch(tipoAjuste) {
                    case 'entrada':
                        nuevoStock = stockActual + cantidad;
                        diferencia = cantidad;
                        break;
                    case 'salida':
                        nuevoStock = stockActual - cantidad;
                        if (nuevoStock < 0) nuevoStock = 0;
                        diferencia = -cantidad;
                        break;
                    case 'ajuste':
                        nuevoStock = cantidad;
                        diferencia = cantidad - stockActual;
                        break;
                }
            }
            
            // Actualizar la información
            $('#stockActual').text(stockActual);
            $('#nuevoStock').text(nuevoStock);
            $('#diferencia').text(diferencia);
            
            // Mostrar/ocultar información
            if (productoSelect.val() && tipoAjuste && cantidad > 0) {
                $('#stockInfo').show();
            } else {
                $('#stockInfo').hide();
            }
        }
        
        // Event listeners
        $('#producto_id, #tipo_ajuste, #cantidad').on('change input', calcularNuevoStock);
        
        // Validación del formulario
        $('#formAjusteStock').on('submit', function(e) {
            const producto = $('#producto_id').val();
            const tipoAjuste = $('#tipo_ajuste').val();
            const cantidad = $('#cantidad').val();
            
            if (!producto || !tipoAjuste || !cantidad) {
                e.preventDefault();
                alert('Por favor, complete todos los campos obligatorios.');
                return false;
            }
            
            if (parseInt(cantidad) <= 0) {
                e.preventDefault();
                alert('La cantidad debe ser mayor a 0.');
                return false;
            }
            
            return true;
        });
    });
</script>

</body>
</html>