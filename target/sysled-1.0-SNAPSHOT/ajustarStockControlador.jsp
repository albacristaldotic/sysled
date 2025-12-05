<%@page import="javax.naming.Context"%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String productoId = request.getParameter("productoId");
    String tipoAjuste = request.getParameter("tipoAjuste");
    String cantidadStr = request.getParameter("cantidad");
    String motivo = request.getParameter("motivo");

    if (productoId == null || tipoAjuste == null || cantidadStr == null) {
        out.print("Parámetros incompletos");
        return;
    }

    
    PreparedStatement ps = null;
    
    try {
        conn = ((Connection) application.getAttribute("conn"));
        if (conn == null || conn.isClosed()) {
            // Re-conectar si es necesario
            Context initContext = new InitialContext();
            Context envContext = (Context) initContext.lookup("java:/comp/env");
            DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
            conn = ds.getConnection();
        }
        
        conn.setAutoCommit(false); // Iniciar transacción
        
        int cantidad = Integer.parseInt(cantidadStr);
        int nuevoStock = 0;
        
        // 1. Obtener stock actual del producto
        String sqlStock = "SELECT cantidad FROM productos WHERE id = ?";
        ps = conn.prepareStatement(sqlStock);
        ps.setInt(1, Integer.parseInt(productoId));
        ResultSet rs = ps.executeQuery();
        
        if (rs.next()) {
            int stockActual = rs.getInt("cantidad");
            
            // Calcular nuevo stock según el tipo de ajuste
            if ("entrada".equals(tipoAjuste)) {
                nuevoStock = stockActual + cantidad;
            } else if ("salida".equals(tipoAjuste)) {
                nuevoStock = stockActual - cantidad;
            } else if ("ajuste".equals(tipoAjuste)) {
                nuevoStock = cantidad;
            }
        }
        rs.close();
        ps.close();
        
        // 2. Actualizar tabla productos
        String sqlUpdateProducto = "UPDATE productos SET cantidad = ? WHERE id = ?";
        ps = conn.prepareStatement(sqlUpdateProducto);
        ps.setInt(1, nuevoStock);
        ps.setInt(2, Integer.parseInt(productoId));
        ps.executeUpdate();
        ps.close();
        
        // 3. Actualizar o insertar en tabla inventario
        String sqlCheckInventario = "SELECT id_inventario FROM inventario WHERE id_producto = ?";
        ps = conn.prepareStatement(sqlCheckInventario);
        ps.setInt(1, Integer.parseInt(productoId));
        rs = ps.executeQuery();
        
        if (rs.next()) {
            // Actualizar inventario existente
            String sqlUpdateInventario = "UPDATE inventario SET stock_actual = ?, " +
                                       "fecha_ultima_" + ("entrada".equals(tipoAjuste) ? "entrada" : "salida") + " = NOW() " +
                                       "WHERE id_producto = ?";
            ps = conn.prepareStatement(sqlUpdateInventario);
            ps.setInt(1, nuevoStock);
            ps.setInt(2, Integer.parseInt(productoId));
            ps.executeUpdate();
        } else {
            // Insertar nuevo registro en inventario
            String sqlInsertInventario = "INSERT INTO inventario (id_producto, almacen, stock_actual, stock_reservado, ubicacion, fecha_ultima_entrada) " +
                                       "VALUES (?, 'Principal', ?, 0, 'Estante Principal', NOW())";
            ps = conn.prepareStatement(sqlInsertInventario);
            ps.setInt(1, Integer.parseInt(productoId));
            ps.setInt(2, nuevoStock);
            ps.executeUpdate();
        }
        rs.close();
        ps.close();
        
        // 4. Registrar movimiento
        String usuario = (String) session.getAttribute("user_name");
        if (usuario == null) usuario = "Sistema";
        
        String sqlMovimiento = "INSERT INTO movimientos_inventario (producto_id, tipo, cantidad, motivo, fecha, usuario) " +
                             "VALUES (?, ?, ?, ?, NOW(), ?)";
        ps = conn.prepareStatement(sqlMovimiento);
        ps.setInt(1, Integer.parseInt(productoId));
        ps.setString(2, tipoAjuste);
        ps.setInt(3, cantidad);
        ps.setString(4, motivo != null ? motivo : "Ajuste manual");
        ps.setString(5, usuario);
        ps.executeUpdate();
        ps.close();
        
        conn.commit(); // Confirmar transacción
        out.print("ok");
        
    } catch (Exception e) {
        if (conn != null) {
            try { conn.rollback(); } catch (SQLException ex) {}
        }
        out.print("Error: " + e.getMessage());
        e.printStackTrace();
    } finally {
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.setAutoCommit(true); } catch (SQLException e) {}
    }
%>