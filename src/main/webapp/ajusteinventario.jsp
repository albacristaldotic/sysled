<%@ page import="java.sql.*, java.net.URLEncoder, java.text.SimpleDateFormat, java.util.*, java.util.Date" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
            String codigoProducto = "";
            
            // Obtener stock actual y nombre del producto
            String sqlSelect = "SELECT cantidad, nombre, codigo FROM productos WHERE id = ?";
            PreparedStatement pstmtSelect = conn.prepareStatement(sqlSelect);
            pstmtSelect.setInt(1, Integer.parseInt(productId));
            ResultSet rs = pstmtSelect.executeQuery();
            
            if (rs.next()) {
                stockActual = rs.getInt("cantidad");
                nombreProducto = rs.getString("nombre");
                codigoProducto = rs.getString("codigo");
                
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
                
                // Registrar en ajustes_inventario
                String sqlAjuste = "INSERT INTO ajustes_inventario (producto_id, codigo_producto, nombre_producto, tipo_ajuste, cantidad, stock_anterior, stock_nuevo, motivo, usuario_nombre, fecha_ajuste, estado) VALUES (?, ?, ?, UPPER(?), ?, ?, ?, ?, ?, NOW(), 'ACTIVO')";
                PreparedStatement pstmtAjuste = conn.prepareStatement(sqlAjuste);
                pstmtAjuste.setInt(1, Integer.parseInt(productId));
                pstmtAjuste.setString(2, codigoProducto);
                pstmtAjuste.setString(3, nombreProducto);
                pstmtAjuste.setString(4, tipoAjuste);
                pstmtAjuste.setInt(5, cantidad);
                pstmtAjuste.setInt(6, stockActual);
                pstmtAjuste.setInt(7, nuevaCantidad);
                pstmtAjuste.setString(8, motivo != null ? motivo : "Ajuste de stock");
                pstmtAjuste.setString(9, nombre);
                pstmtAjuste.executeUpdate();
                pstmtAjuste.close();
                
                // Confirmar transacción
                conn.commit();
                
                String mensajeExito = "Stock ajustado correctamente. " +
                    "Producto: " + nombreProducto + " (" + codigoProducto + "). " +
                    "Stock anterior: " + stockActual + ". " +
                    "Cantidad ajustada: " + cantidad + ". " +
                    "Stock nuevo: " + nuevaCantidad + ".";
                
                response.sendRedirect("ajusteinventario.jsp?mensaje=" + URLEncoder.encode(mensajeExito, "UTF-8") + "&tipo=success");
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
            response.sendRedirect("ajusteinventario.jsp?mensaje=" + URLEncoder.encode(mensajeError, "UTF-8") + "&tipo=danger");
            return;
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    }

    // Obtener productos para el select
    Connection conn = null;
    List<Map<String, String>> productos = new ArrayList<>();
    try {
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        String sql = "SELECT id, nombre, cantidad, codigo FROM productos ORDER BY nombre";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, String> producto = new HashMap<>();
            producto.put("id", rs.getString("id"));
            producto.put("nombre", rs.getString("nombre"));
            producto.put("cantidad", rs.getString("cantidad"));
            producto.put("codigo", rs.getString("codigo"));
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
    
    // Obtener estadísticas
    int totalMovimientos = 0;
    int entradas = 0;
    int salidas = 0;
    int ajustes = 0;
    int stockBajo = 0;
    
    try {
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        // Estadísticas de movimientos
        String sqlStats = "SELECT COUNT(*) as total FROM ajustes_inventario";
        PreparedStatement pstmt = conn.prepareStatement(sqlStats);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) totalMovimientos = rs.getInt("total");
        rs.close();
        pstmt.close();
        
        sqlStats = "SELECT COUNT(*) as entradas FROM ajustes_inventario WHERE tipo_ajuste = 'ENTRADA'";
        pstmt = conn.prepareStatement(sqlStats);
        rs = pstmt.executeQuery();
        if (rs.next()) entradas = rs.getInt("entradas");
        rs.close();
        pstmt.close();
        
        sqlStats = "SELECT COUNT(*) as salidas FROM ajustes_inventario WHERE tipo_ajuste = 'SALIDA'";
        pstmt = conn.prepareStatement(sqlStats);
        rs = pstmt.executeQuery();
        if (rs.next()) salidas = rs.getInt("salidas");
        rs.close();
        pstmt.close();
        
        sqlStats = "SELECT COUNT(*) as ajustes FROM ajustes_inventario WHERE tipo_ajuste = 'AJUSTE'";
        pstmt = conn.prepareStatement(sqlStats);
        rs = pstmt.executeQuery();
        if (rs.next()) ajustes = rs.getInt("ajustes");
        rs.close();
        pstmt.close();
        
        // Productos con stock bajo (menos de 10 unidades)
        sqlStats = "SELECT COUNT(*) as bajo FROM productos WHERE cantidad < 10";
        pstmt = conn.prepareStatement(sqlStats);
        rs = pstmt.executeQuery();
        if (rs.next()) stockBajo = rs.getInt("bajo");
        rs.close();
        pstmt.close();
        
    } catch (Exception e) {
        e.printStackTrace();
    }
    
    // Obtener movimientos para la tabla
    List<Map<String, String>> movimientos = new ArrayList<>();
    String filtroProducto = request.getParameter("filtroProducto");
    String filtroTipo = request.getParameter("filtroTipo");
    String filtroFecha = request.getParameter("filtroFecha");
    
    try {
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        StringBuilder sql = new StringBuilder(
            "SELECT * FROM ajustes_inventario WHERE 1=1"
        );
        
        List<Object> params = new ArrayList<>();
        
        if (filtroProducto != null && !filtroProducto.isEmpty()) {
            sql.append(" AND (nombre_producto ILIKE ? OR codigo_producto ILIKE ?)");
            params.add("%" + filtroProducto + "%");
            params.add("%" + filtroProducto + "%");
        }
        
        if (filtroTipo != null && !filtroTipo.isEmpty()) {
            sql.append(" AND tipo_ajuste = ?");
            params.add(filtroTipo);
        }
        
        if (filtroFecha != null && !filtroFecha.isEmpty()) {
            sql.append(" AND DATE(fecha_ajuste) = ?");
            params.add(filtroFecha);
        }
        
        sql.append(" ORDER BY fecha_ajuste DESC LIMIT 100");
        
        PreparedStatement pstmt = conn.prepareStatement(sql.toString());
        for (int i = 0; i < params.size(); i++) {
            pstmt.setObject(i + 1, params.get(i));
        }
        
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, String> movimiento = new HashMap<>();
            movimiento.put("id", rs.getString("id"));
            movimiento.put("fecha", rs.getString("fecha_ajuste"));
            movimiento.put("producto_id", rs.getString("producto_id"));
            movimiento.put("codigo_producto", rs.getString("codigo_producto"));
            movimiento.put("nombre_producto", rs.getString("nombre_producto"));
            movimiento.put("tipo_ajuste", rs.getString("tipo_ajuste"));
            movimiento.put("cantidad", rs.getString("cantidad"));
            movimiento.put("stock_anterior", rs.getString("stock_anterior"));
            movimiento.put("stock_nuevo", rs.getString("stock_nuevo"));
            movimiento.put("diferencia", rs.getString("diferencia"));
            movimiento.put("motivo", rs.getString("motivo"));
            movimiento.put("usuario", rs.getString("usuario_nombre"));
            movimiento.put("referencia", rs.getString("referencia"));
            movimiento.put("estado", rs.getString("estado"));
            movimiento.put("observaciones", rs.getString("observaciones"));
            
            movimientos.add(movimiento);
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
    <title>Ajustes de Inventario - SYSLED</title>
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

        .form-label {
            font-weight: 600;
            color: #343a40;
        }

        .stock-info {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 15px;
            margin-top: 10px;
            border-left: 4px solid #134A8B;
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
        
        .movimiento-entrada {
            border-left: 4px solid #28a745;
        }
        
        .movimiento-salida {
            border-left: 4px solid #dc3545;
        }
        
        .movimiento-ajuste {
            border-left: 4px solid #ffc107;
        }
        
        .badge-entrada { 
            background-color: #28a745;
            font-size: 0.8rem;
            padding: 5px 10px;
        }
        
        .badge-salida { 
            background-color: #dc3545;
            font-size: 0.8rem;
            padding: 5px 10px;
        }
        
        .badge-ajuste { 
            background-color: #ffc107;
            font-size: 0.8rem;
            padding: 5px 10px;
        }
        
        .stats-card {
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transition: transform 0.3s;
            height: 100%;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
        }
        
        .stats-icon {
            font-size: 2rem;
            opacity: 0.8;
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

        /* Estilos para el formulario de ajuste */
        .filter-card {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 20px;
        }

        .filtros-row {
            display: flex;
            gap: 10px;
            margin-bottom: 15px;
            flex-wrap: wrap;
        }

        .filter-group {
            flex: 1;
            min-width: 200px;
        }

        .product-select-item {
            display: flex;
            align-items: center;
            padding: 5px 0;
        }

        .product-select-item .stock-badge {
            margin-left: auto;
            font-size: 0.8rem;
            padding: 2px 8px;
            border-radius: 10px;
        }

        .stock-bajo {
            background-color: #ffc107;
            color: #212529;
        }

        .stock-normal {
            background-color: #28a745;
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

        .text-success-bold {
            color: #28a745 !important;
            font-weight: 600;
        }
        
        .text-danger-bold {
            color: #dc3545 !important;
            font-weight: 600;
        }
        
        .text-warning-bold {
            color: #ffc107 !important;
            font-weight: 600;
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
          <li class="nav-item"><a href="ajusteinventario.jsp" class="nav-link active"><i class="fas fa-exchange-alt"></i> <span>Ajustes de Inventario</span></a></li>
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
          <li class="nav-item"><a href="reporteAjustes.jsp" class="nav-link"><i class="fas fa-history"></i> <span>Reporte Ajustes</span></a></li>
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
          <div class="opacity-75">Gestión de Ajustes de Inventario</div>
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

    <!-- Formulario para nuevo ajuste -->
    <div class="card">
        <div class="card-header">
            <span><i class="fas fa-exchange-alt me-2"></i>Registrar Nuevo Ajuste</span>
        </div>
        
        <div class="card-body">
            <form method="POST" id="formAjusteStock">
                <div class="row">
                    <div class="col-md-4 mb-3">
                        <label for="producto_id" class="form-label">Producto *</label>
                        <select class="form-select" name="producto_id" id="producto_id" required>
                            <option value="">Seleccionar producto...</option>
                            <% for (Map<String, String> producto : productos) { 
                                int stock = Integer.parseInt(producto.get("cantidad"));
                                String stockClass = stock < 10 ? "stock-bajo" : "stock-normal";
                                String stockText = stock < 10 ? "Stock bajo" : "Stock normal";
                            %>
                            <option value="<%= producto.get("id") %>" 
                                    data-stock="<%= producto.get("cantidad") %>" 
                                    data-codigo="<%= producto.get("codigo") %>"
                                    data-nombre="<%= producto.get("nombre") %>">
                                <%= producto.get("codigo") %> - <%= producto.get("nombre") %> 
                                <span class="stock-badge <%= stockClass %>"><%= stock %></span>
                            </option>
                            <% } %>
                        </select>
                        <div class="form-text">Stock actual se mostrará al seleccionar</div>
                    </div>
                    
                    <div class="col-md-2 mb-3">
                        <label for="tipo_ajuste" class="form-label">Tipo *</label>
                        <select class="form-select" name="tipo_ajuste" id="tipo_ajuste" required>
                            <option value="">Seleccionar...</option>
                            <option value="entrada">Entrada</option>
                            <option value="salida">Salida</option>
                            <option value="ajuste">Ajuste</option>
                        </select>
                    </div>
                    
                    <div class="col-md-2 mb-3">
                        <label for="cantidad" class="form-label">Cantidad *</label>
                        <input type="number" class="form-control" name="cantidad" id="cantidad" 
                               min="1" required placeholder="Ej: 10">
                    </div>
                    
                    <div class="col-md-4 mb-3">
                        <label for="motivo" class="form-label">Motivo *</label>
                        <input type="text" class="form-control" name="motivo" id="motivo" 
                               placeholder="Motivo del ajuste (requerido)" required>
                    </div>
                </div>
                
                <!-- Información del stock actual -->
                <div id="stockInfo" class="stock-info" style="display: none;">
                    <div class="row align-items-center">
                        <div class="col-md-3">
                            <h6 class="mb-2"><i class="fas fa-calculator me-2"></i>Resumen del Ajuste</h6>
                        </div>
                        <div class="col-md-9">
                            <div class="row">
                                <div class="col-md-4">
                                    <small class="text-muted">Actual</small>
                                    <div class="fw-bold" id="stockActual">0</div>
                                </div>
                                <div class="col-md-4">
                                    <small class="text-muted">Nuevo</small>
                                    <div class="fw-bold" id="nuevoStock">0</div>
                                </div>
                                <div class="col-md-4">
                                    <small class="text-muted">Diferencia</small>
                                    <div class="fw-bold" id="diferencia">0</div>
                                </div>
                            </div>
                            <div class="mt-2 small" id="tipoAjusteInfo"></div>
                        </div>
                    </div>
                </div>

                <div class="mt-3">
                    <button type="submit" class="btn btn-success">
                        <i class="fas fa-save me-1"></i> Registrar Ajuste
                    </button>
                    <button type="reset" class="btn btn-outline-secondary" id="btnLimpiar">
                        <i class="fas fa-undo me-1"></i> Limpiar Formulario
                    </button>
                </div>
            </form>
        </div>
    </div>
    
    <!-- Historial de Ajustes con filtros -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span><i class="fas fa-history me-2"></i>Historial de Ajustes</span>
            <div class="d-flex align-items-center gap-3">
                <div class="search-container tooltip-container">
                    <i class="fas fa-search search-icon"></i>
                    <input type="text" 
                           class="form-control search-input" 
                           id="buscadorAjustes" 
                           placeholder="Buscar ajustes..."
                           autocomplete="off">
                    <button class="search-clear" onclick="limpiarBusquedaAjustes()" title="Limpiar búsqueda">
                        <i class="fas fa-times"></i>
                    </button>
                    <div id="resultCounter" class="result-counter"></div>
                    <div class="tooltip-text">
                        <strong>Consejos de búsqueda:</strong><br>
                        • Busca por producto, código o usuario<br>
                        • Presiona Enter para buscar<br>
                        • Haz clic en la X para limpiar
                    </div>
                </div>
                <button class="btn btn-light btn-sm" onclick="exportarExcel()" title="Exportar a Excel">
                    <i class="fas fa-file-excel"></i>
                </button>
                <button class="btn btn-danger btn-sm" onclick="imprimirReporte()" title="Generar reporte PDF">
                    <i class="fas fa-file-pdf"></i>
                </button>
            </div>
        </div>
        
        <div class="card-body">
            <!-- Filtros -->
            <div class="filter-card">
                <h6 class="mb-3">
                    <i class="fas fa-filter me-2"></i>Filtrar Historial
                </h6>
                <form method="GET" id="formFiltros" class="filtros-row">
                    <div class="filter-group">
                        <input type="text" name="filtroProducto" class="form-control" 
                               placeholder="Producto o código" value="<%= filtroProducto != null ? filtroProducto : "" %>">
                    </div>
                    <div class="filter-group">
                        <select name="filtroTipo" class="form-select">
                            <option value="">Todos los tipos</option>
                            <option value="ENTRADA" <%= "ENTRADA".equals(filtroTipo) ? "selected" : "" %>>Entrada</option>
                            <option value="SALIDA" <%= "SALIDA".equals(filtroTipo) ? "selected" : "" %>>Salida</option>
                            <option value="AJUSTE" <%= "AJUSTE".equals(filtroTipo) ? "selected" : "" %>>Ajuste</option>
                        </select>
                    </div>
                    <div class="filter-group">
                        <input type="date" name="filtroFecha" class="form-control" 
                               value="<%= filtroFecha != null ? filtroFecha : "" %>">
                    </div>
                    <div class="filter-group" style="flex: 0.5;">
                        <div class="d-grid gap-2 d-md-flex">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-filter me-1"></i> Filtrar
                            </button>
                            <a href="ajusteinventario.jsp" class="btn btn-outline-secondary">
                                <i class="fas fa-times"></i>
                            </a>
                        </div>
                    </div>
                </form>
            </div>
            
            <!-- Tabla de ajustes -->
            <div class="table-responsive">
                <table class="table table-hover table-striped table-custom" id="tablaAjustes">
                    <thead>
                        <tr>
                            <th width="120">Fecha</th>
                            <th>Producto</th>
                            <th width="100">Tipo</th>
                            <th width="80" class="text-center">Cantidad</th>
                            <th width="80" class="text-center">Stock Ant.</th>
                            <th width="80" class="text-center">Stock Nuevo</th>
                            <th width="100" class="text-center">Diferencia</th>
                            <th width="120">Usuario</th>
                            <th width="80" class="text-center">Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (movimientos.isEmpty()) { %>
                            <tr class="no-results">
                                <td colspan="9" class="text-center py-4">
                                    <i class="fas fa-inbox fa-2x mb-3 text-muted"></i>
                                    <div class="h5 text-muted">No hay ajustes registrados</div>
                                    <small class="text-muted">Comienza registrando tu primer ajuste</small>
                                </td>
                            </tr>
                        <% } else { 
                            for (Map<String, String> movimiento : movimientos) { 
                                String tipoMovimiento = movimiento.get("tipo_ajuste");
                                String rowClass = "";
                                String badgeClass = "";
                                String iconClass = "";
                                
                                if ("ENTRADA".equals(tipoMovimiento)) {
                                    rowClass = "movimiento-entrada";
                                    badgeClass = "badge-entrada";
                                    iconClass = "fa-plus-circle";
                                } else if ("SALIDA".equals(tipoMovimiento)) {
                                    rowClass = "movimiento-salida";
                                    badgeClass = "badge-salida";
                                    iconClass = "fa-minus-circle";
                                } else {
                                    rowClass = "movimiento-ajuste";
                                    badgeClass = "badge-ajuste";
                                    iconClass = "fa-exchange-alt";
                                }
                                
                                int diferencia = movimiento.get("diferencia") != null ? Integer.parseInt(movimiento.get("diferencia")) : 0;
                                String diferenciaTexto = diferencia > 0 ? "+" + diferencia : String.valueOf(diferencia);
                                
                                // Parsear la fecha
                                String fechaStr = movimiento.get("fecha");
                                String fechaFormateada = "";
                                String horaFormateada = "";
                                
                                try {
                                    if (fechaStr != null && !fechaStr.isEmpty()) {
                                        if (fechaStr.contains(".")) {
                                            fechaStr = fechaStr.substring(0, fechaStr.indexOf('.'));
                                        }
                                        SimpleDateFormat formatoOriginal = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                                        Date fecha = formatoOriginal.parse(fechaStr);
                                        
                                        SimpleDateFormat formatoFecha = new SimpleDateFormat("dd/MM/yyyy");
                                        SimpleDateFormat formatoHora = new SimpleDateFormat("HH:mm");
                                        
                                        fechaFormateada = formatoFecha.format(fecha);
                                        horaFormateada = formatoHora.format(fecha);
                                    }
                                } catch (Exception e) {
                                    fechaFormateada = fechaStr != null && fechaStr.length() >= 10 ? fechaStr.substring(0, 10) : "";
                                    horaFormateada = fechaStr != null && fechaStr.length() > 11 ? fechaStr.substring(11, 16) : "";
                                }
                        %>
                        <tr class="<%= rowClass %>">
                            <td>
                                <div class="small"><%= fechaFormateada %></div>
                                <div class="text-muted"><small><%= horaFormateada %></small></div>
                            </td>
                            <td>
                                <div class="fw-bold">
                                    <%= movimiento.get("codigo_producto") != null ? movimiento.get("codigo_producto") : "" %>
                                </div>
                                <div class="small text-muted text-truncate" style="max-width: 200px;">
                                    <%= movimiento.get("nombre_producto") != null ? movimiento.get("nombre_producto") : "" %>
                                </div>
                            </td>
                            <td class="text-center">
                                <span class="badge <%= badgeClass %>">
                                    <i class="fas <%= iconClass %> me-1"></i>
                                    <%= tipoMovimiento != null ? tipoMovimiento : "" %>
                                </span>
                            </td>
                            <td class="text-center fw-bold <%= 
                                "ENTRADA".equals(tipoMovimiento) ? "text-success-bold" : 
                                "SALIDA".equals(tipoMovimiento) ? "text-danger-bold" : "text-warning-bold" 
                            %>">
                                <%= movimiento.get("cantidad") != null ? movimiento.get("cantidad") : "0" %>
                            </td>
                            <td class="text-center">
                                <%= movimiento.get("stock_anterior") != null ? movimiento.get("stock_anterior") : "0" %>
                            </td>
                            <td class="text-center fw-bold">
                                <%= movimiento.get("stock_nuevo") != null ? movimiento.get("stock_nuevo") : "0" %>
                            </td>
                            <td class="text-center fw-bold <%= 
                                diferencia > 0 ? "text-success-bold" : 
                                diferencia < 0 ? "text-danger-bold" : "text-warning-bold" 
                            %>">
                                <%= diferenciaTexto %>
                            </td>
                            <td>
                                <small><%= movimiento.get("usuario") != null ? movimiento.get("usuario") : "Sistema" %></small>
                            </td>
                            <td class="text-center">
                                <div class="btn-group btn-group-sm">
                                    <button class="btn btn-outline-primary ver-detalle" 
                                            data-id="<%= movimiento.get("id") %>"
                                            title="Ver Detalles">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <button class="btn btn-outline-danger imprimir-detalle"
                                            data-id="<%= movimiento.get("id") %>"
                                            title="Imprimir">
                                        <i class="fas fa-print"></i>
                                    </button>
                                </div>
                            </td>
                        </tr>
                        <% } } %>
                    </tbody>
                </table>
            </div>
            
            <% if (!movimientos.isEmpty()) { %>
                <div class="d-flex justify-content-between align-items-center mt-3">
                    <div class="text-muted small">
                        <i class="fas fa-info-circle me-1"></i>
                        Mostrando <%= movimientos.size() %> ajustes
                    </div>
                    <div class="small">
                        <span class="badge bg-success me-2">Entrada</span>
                        <span class="badge bg-danger me-2">Salida</span>
                        <span class="badge bg-warning">Ajuste</span>
                    </div>
                </div>
            <% } %>
        </div>
    </div>
</div>

<!-- Modal para Ver Detalles -->
<div class="modal fade" id="modalDetalle" tabindex="-1" aria-labelledby="modalDetalleLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title">
                    <i class="fas fa-file-alt me-2"></i>Detalles del Ajuste
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="row">
                    <div class="col-md-6">
                        <table class="table table-sm">
                            <tr>
                                <th class="text-muted" style="width: 150px;">ID Ajuste:</th>
                                <td id="detalle-id"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Fecha:</th>
                                <td id="detalle-fecha"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Producto:</th>
                                <td id="detalle-producto"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Código:</th>
                                <td id="detalle-codigo"></td>
                            </tr>
                        </table>
                    </div>
                    <div class="col-md-6">
                        <table class="table table-sm">
                            <tr>
                                <th class="text-muted">Tipo:</th>
                                <td id="detalle-tipo"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Cantidad:</th>
                                <td id="detalle-cantidad"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Stock Anterior:</th>
                                <td id="detalle-stock-anterior"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Stock Nuevo:</th>
                                <td id="detalle-stock-nuevo"></td>
                            </tr>
                        </table>
                    </div>
                </div>
                <div class="row mt-3">
                    <div class="col-md-12">
                        <h6 class="border-bottom pb-2">
                            <i class="fas fa-comment me-2"></i>Información Adicional
                        </h6>
                        <table class="table table-sm">
                            <tr>
                                <th class="text-muted" style="width: 120px;">Motivo:</th>
                                <td id="detalle-motivo"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Usuario:</th>
                                <td id="detalle-usuario"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Referencia:</th>
                                <td id="detalle-referencia"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Diferencia:</th>
                                <td id="detalle-diferencia"></td>
                            </tr>
                            <tr>
                                <th class="text-muted">Estado:</th>
                                <td id="detalle-estado"></td>
                            </tr>
                        </table>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>Cerrar
                </button>
                <button type="button" class="btn btn-primary" onclick="imprimirDetalle()">
                    <i class="fas fa-print me-1"></i>Imprimir
                </button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.5/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>

<script>
    $(document).ready(function() {
        // Inicializar DataTable
        $('#tablaAjustes').DataTable({
            language: {
                url: '//cdn.datatables.net/plug-ins/1.13.5/i18n/es-ES.json'
            },
            pageLength: 25,
            order: [[0, 'desc']],
            responsive: true,
            dom: '<"row"<"col-sm-12 col-md-6"l><"col-sm-12 col-md-6"f>>rt<"row"<"col-sm-12 col-md-6"i><"col-sm-12 col-md-6"p>>',
            columnDefs: [
                { orderable: false, targets: 8 } // Columna de acciones
            ]
        });
        
        // Variables para búsqueda
        let todosAjustes = "";
        let searchTimeout = null;
        
        // Guardar todos los ajustes
        setTimeout(function() {
            todosAjustes = $('#tablaAjustes').DataTable().data().toArray();
            actualizarContadorAjustes();
            $('.search-clear').css('display', 'none');
            $('#buscadorAjustes').focus();
        }, 500);
        
        // Calcular nuevo stock cuando cambien los valores
        function calcularNuevoStock() {
            const productoSelect = $('#producto_id');
            const tipoAjuste = $('#tipo_ajuste').val();
            const cantidad = parseInt($('#cantidad').val()) || 0;
            const stockActual = parseInt(productoSelect.find('option:selected').data('stock')) || 0;
            
            let nuevoStock = stockActual;
            let diferencia = 0;
            let tipoInfo = "";
            
            if (productoSelect.val() && tipoAjuste && cantidad > 0) {
                switch(tipoAjuste) {
                    case 'entrada':
                        nuevoStock = stockActual + cantidad;
                        diferencia = cantidad;
                        tipoInfo = `<span class="badge bg-success">Entrada</span> Se añadirán ${cantidad} unidades al stock actual.`;
                        break;
                    case 'salida':
                        if (cantidad > stockActual) {
                            nuevoStock = stockActual - cantidad;
                            diferencia = -cantidad;
                            tipoInfo = `<span class="badge bg-danger">¡Advertencia!</span> La salida excede el stock actual.`;
                        } else {
                            nuevoStock = stockActual - cantidad;
                            diferencia = -cantidad;
                            tipoInfo = `<span class="badge bg-danger">Salida</span> Se restarán ${cantidad} unidades del stock actual.`;
                        }
                        break;
                    case 'ajuste':
                        nuevoStock = cantidad;
                        diferencia = cantidad - stockActual;
                        tipoInfo = `<span class="badge bg-warning">Ajuste</span> Se establecerá el stock en ${cantidad} unidades.`;
                        break;
                }
                
                // Actualizar la información
                $('#stockActual').text(stockActual);
                $('#nuevoStock').text(nuevoStock);
                $('#diferencia').text(diferencia > 0 ? '+' + diferencia : diferencia);
                $('#tipoAjusteInfo').html(tipoInfo);
                
                // Colores para la diferencia
                const diferenciaSpan = $('#diferencia');
                diferenciaSpan.removeClass('text-success text-danger text-warning');
                if (diferencia > 0) {
                    diferenciaSpan.addClass('text-success');
                } else if (diferencia < 0) {
                    diferenciaSpan.addClass('text-danger');
                } else {
                    diferenciaSpan.addClass('text-warning');
                }
                
                // Mostrar información
                $('#stockInfo').show();
            } else {
                $('#stockInfo').hide();
            }
        }
        
        // Event listeners para el formulario
        $('#producto_id, #tipo_ajuste, #cantidad').on('change input', calcularNuevoStock);
        
        // Limpiar formulario
        $('#btnLimpiar').on('click', function() {
            $('#producto_id').val('');
            $('#tipo_ajuste').val('');
            $('#cantidad').val('');
            $('#motivo').val('');
            $('#stockInfo').hide();
        });
        
        // Validación del formulario
        $('#formAjusteStock').on('submit', function(e) {
            const producto = $('#producto_id').val();
            const tipoAjuste = $('#tipo_ajuste').val();
            const cantidad = $('#cantidad').val();
            const motivo = $('#motivo').val();
            
            if (!producto || !tipoAjuste || !cantidad || !motivo.trim()) {
                e.preventDefault();
                mostrarMensaje('Por favor, complete todos los campos obligatorios.', 'warning');
                return false;
            }
            
            if (parseInt(cantidad) <= 0) {
                e.preventDefault();
                mostrarMensaje('La cantidad debe ser mayor a 0.', 'warning');
                return false;
            }
            
            // Validación especial para salidas
            if (tipoAjuste === 'salida') {
                const stockActual = parseInt($('#producto_id').find('option:selected').data('stock'));
                if (parseInt(cantidad) > stockActual) {
                    e.preventDefault();
                    mostrarMensaje(`La cantidad de salida (${cantidad}) no puede exceder el stock actual (${stockActual}).`, 'danger');
                    return false;
                }
            }
            
            // Confirmación antes de enviar
            const confirmacion = confirm('¿Está seguro de registrar este ajuste de inventario?');
            if (!confirmacion) {
                e.preventDefault();
                return false;
            }
            
            return true;
        });
        
        // Auto-completar motivo común
        $('#tipo_ajuste').on('change', function() {
            const tipo = $(this).val();
            const motivoField = $('#motivo');
            
            if (motivoField.val() === '') {
                switch(tipo) {
                    case 'entrada':
                        motivoField.val('Entrada por ajuste de inventario');
                        break;
                    case 'salida':
                        motivoField.val('Salida por ajuste de inventario');
                        break;
                    case 'ajuste':
                        motivoField.val('Ajuste por conteo físico');
                        break;
                }
            }
        });
        
        // Ver detalles del ajuste
        $(document).on("click", ".ver-detalle", function(){
            let id = $(this).data("id");
            cargarDetalleAjuste(id);
        });
        
        // Imprimir detalle individual
        $(document).on("click", ".imprimir-detalle", function(){
            let id = $(this).data("id");
            window.open('reporteAjusteIndividual.jsp?id=' + id, '_blank');
        });
        
        // Función para filtrar ajustes
        function filtrarAjustes() {
            clearTimeout(searchTimeout);
            
            $('#resultCounter').html('<i class="fas fa-spinner fa-spin"></i>');
            
            searchTimeout = setTimeout(function() {
                const busqueda = $('#buscadorAjustes').val().toLowerCase().trim();
                
                // Mostrar/ocultar botón de limpiar
                if (busqueda !== '') {
                    $('.search-clear').css('display', 'flex');
                } else {
                    $('.search-clear').css('display', 'none');
                }
                
                if (busqueda === '') {
                    $('#tablaAjustes').DataTable().search('').draw();
                    actualizarContadorAjustes();
                    return;
                }
                
                // Aplicar búsqueda a DataTable
                $('#tablaAjustes').DataTable().search(busqueda).draw();
                
                // Contar resultados
                const resultados = $('#tablaAjustes').DataTable().rows({ search: 'applied' }).count();
                actualizarContadorAjustes(resultados, busqueda);
            }, 300);
        }
        
        // Función para limpiar la búsqueda
        function limpiarBusquedaAjustes() {
            $('#buscadorAjustes').val('');
            $('#tablaAjustes').DataTable().search('').draw();
            actualizarContadorAjustes();
            $('.search-clear').css('display', 'none');
            $('#buscadorAjustes').focus();
        }
        
        // Función para actualizar el contador
        function actualizarContadorAjustes(filtrados = null, busqueda = '') {
            let total = $('#tablaAjustes').DataTable().rows().count();
            let contador = filtrados !== null ? filtrados : total;
            
            let texto = '';
            if (filtrados !== null && busqueda !== '') {
                if (contador === 0) {
                    texto = 'No se encontraron resultados';
                } else if (contador === 1) {
                    texto = '1 ajuste encontrado';
                } else {
                    texto = contador + ' de ' + total + ' ajustes';
                }
            } else {
                if (total === 1) {
                    texto = '1 ajuste en total';
                } else if (total === 0) {
                    texto = 'No hay ajustes registrados';
                } else {
                    texto = total + ' ajustes en total';
                }
            }
            
            $('#resultCounter').fadeOut(100, function() {
                $(this).text(texto).fadeIn(200);
            });
        }
        
        // Buscar al escribir
        $('#buscadorAjustes').on('keyup', function() {
            filtrarAjustes();
        });
        
        // Buscar al presionar Enter
        $('#buscadorAjustes').keypress(function(e) {
            if (e.which === 13) {
                filtrarAjustes();
                return false;
            }
        });
        
        // Mostrar/ocultar botón de limpiar según contenido
        $('#buscadorAjustes').on('input', function() {
            if ($(this).val() !== '') {
                $('.search-clear').css('display', 'flex');
            } else {
                $('.search-clear').css('display', 'none');
            }
        });
        
        // Efecto de hover en el contador
        $('#resultCounter').hover(
            function() {
                $(this).css('opacity', '1');
            },
            function() {
                $(this).css('opacity', '0.8');
            }
        );
    });
    
    // Función para mostrar mensajes
    function mostrarMensaje(texto, tipo = "info") {
        const alertDiv = $(`
            <div class="alert alert-${tipo} alert-dismissible fade show" role="alert" 
                 style="position: fixed; top: 20px; right: 20px; z-index: 1050; min-width: 300px;">
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                ${texto}
            </div>
        `);
        
        $('body').append(alertDiv);
        
        setTimeout(() => {
            alertDiv.alert('close');
        }, 5000);
    }
    
    // Función para cargar detalles de un ajuste
    function cargarDetalleAjuste(idAjuste) {
        $.ajax({
            url: 'ajax/detalleAjuste.jsp?id=' + idAjuste,
            type: 'GET',
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    mostrarMensaje('Error al cargar los detalles: ' + data.error, 'danger');
                    return;
                }
                
                // Formatear fecha
                let fechaFormateada = data.fecha || '';
                if (fechaFormateada && fechaFormateada.includes(' ')) {
                    let fechaParts = fechaFormateada.split(' ');
                    fechaFormateada = fechaParts[0] + ' ' + fechaParts[1].substring(0, 8);
                }
                
                // Determinar clases para el tipo de ajuste
                let tipoClass = 'bg-warning';
                let tipoText = data.tipo_ajuste;
                if (data.tipo_ajuste === 'ENTRADA') {
                    tipoClass = 'bg-success';
                    tipoText = 'Entrada (+)';
                } else if (data.tipo_ajuste === 'SALIDA') {
                    tipoClass = 'bg-danger';
                    tipoText = 'Salida (-)';
                } else {
                    tipoText = 'Ajuste (=)';
                }
                
                // Determinar clases para el estado
                let estadoClass = data.estado === 'ACTIVO' ? 'bg-success' : 'bg-secondary';
                
                // Llenar la información del ajuste
                $("#detalle-id").text(data.id);
                $("#detalle-fecha").text(fechaFormateada);
                $("#detalle-producto").text(data.nombre_producto);
                $("#detalle-codigo").text(data.codigo_producto);
                $("#detalle-tipo").html('<span class="badge ' + tipoClass + '">' + tipoText + '</span>');
                $("#detalle-cantidad").text(data.cantidad);
                $("#detalle-stock-anterior").text(data.stock_anterior);
                $("#detalle-stock-nuevo").text(data.stock_nuevo);
                
                // Formatear diferencia con color
                let difText = data.diferencia > 0 ? '+' + data.diferencia : data.diferencia;
                let difClass = data.diferencia > 0 ? 'text-success fw-bold' : data.diferencia < 0 ? 'text-danger fw-bold' : 'text-warning fw-bold';
                $("#detalle-diferencia").html('<span class="' + difClass + '">' + difText + '</span>');
                
                $("#detalle-motivo").text(data.motivo || 'No especificado');
                $("#detalle-usuario").text(data.usuario || 'Sistema');
                $("#detalle-referencia").text(data.referencia || 'No disponible');
                $("#detalle-estado").html('<span class="badge ' + estadoClass + '">' + (data.estado || 'ACTIVO') + '</span>');
                
                // Mostrar el modal
                var modal = new bootstrap.Modal(document.getElementById('modalDetalle'));
                modal.show();
            },
            error: function(xhr, status, error) {
                mostrarMensaje('Error al cargar los detalles del ajuste: ' + error, 'danger');
            }
        });
    }
    
    // Función para exportar a Excel
    function exportarExcel() {
        const table = document.getElementById('tablaAjustes');
        const ws = XLSX.utils.table_to_sheet(table);
        const wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, ws, "Ajustes");
        
        const fecha = new Date().toISOString().slice(0,10);
        XLSX.writeFile(wb, `ajustes_inventario_${fecha}.xlsx`);
        
        mostrarMensaje('Archivo Excel generado exitosamente', 'success');
    }
    
    // Función para imprimir reporte
    function imprimirReporte() {
        window.open('reporteAjustes.jsp', '_blank');
    }
    
    // Función para imprimir detalle individual
    function imprimirDetalle() {
        const id = $('#detalle-id').text();
        if (id) {
            window.open('reporteAjusteIndividual.jsp?id=' + id, '_blank');
        }
    }
</script>

</body>
</html>