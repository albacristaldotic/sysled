<%@ page import="java.sql.*, org.json.simple.*, org.json.simple.parser.*, java.time.format.DateTimeFormatter, java.time.LocalDateTime" %>
<%@include file="conexion.jsp" %>

<%
response.setContentType("application/json;charset=UTF-8");
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setHeader("Expires", "0");

String accion = request.getParameter("accion");
System.out.println("Acción solicitada en ventas: " + accion);

try {
    if ("listarClientes".equals(accion)) {
        JSONArray lista = new JSONArray();
        String sql = "SELECT id, nombre, documento, telefono, direccion, email FROM clientes ORDER BY nombre";
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery(sql);
        
        while(rs.next()) {
            JSONObject obj = new JSONObject();
            obj.put("id", rs.getInt("id"));
            obj.put("nombre", rs.getString("nombre"));
            obj.put("documento", rs.getString("documento"));
            obj.put("telefono", rs.getString("telefono"));
            obj.put("direccion", rs.getString("direccion"));
            obj.put("email", rs.getString("email"));
            lista.add(obj);
        }
        rs.close();
        st.close();
        out.print(lista);
        out.flush();

    } else if ("listarProductos".equals(accion)) {
        JSONArray lista = new JSONArray();
        String sql = "SELECT id, nombre, precio, cantidad FROM productos ORDER BY nombre";
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery(sql);
        
        while(rs.next()) {
            JSONObject obj = new JSONObject();
            obj.put("id", rs.getInt("id"));
            obj.put("nombre", rs.getString("nombre"));
            obj.put("precio", rs.getDouble("precio"));
            obj.put("cantidad", rs.getInt("cantidad"));
            lista.add(obj);
        }
        rs.close();
        st.close();
        out.print(lista);
        out.flush();

    } else if ("listar".equals(accion)) {
        JSONArray lista = new JSONArray();
        String sql = "SELECT v.id, c.nombre AS cliente, v.fecha, v.estado, v.total_con_iva as total " +
                     "FROM ventas v " +
                     "LEFT JOIN clientes c ON v.cliente_id = c.id ORDER BY v.id DESC";
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery(sql);
        
        while(rs.next()) {
            JSONObject obj = new JSONObject();
            obj.put("id", rs.getInt("id"));
            obj.put("cliente", rs.getString("cliente") != null ? rs.getString("cliente") : "Sin cliente");
            
            // Formatear la fecha para mostrarla mejor
            String fechaOriginal = rs.getString("fecha");
            String fechaFormateada = fechaOriginal;
            if (fechaOriginal != null && fechaOriginal.length() > 10) {
                fechaFormateada = fechaOriginal.substring(0, 16); // Mostrar solo fecha y hora sin segundos
            }
            
            obj.put("fecha", fechaFormateada);
            obj.put("estado", rs.getString("estado"));
            obj.put("total", rs.getDouble("total"));
            lista.add(obj);
        }
        rs.close();
        st.close();
        out.print(lista);
        out.flush();

    } else if ("insertar".equals(accion)) {
    StringBuilder jb = new StringBuilder();
    String line;
    while((line = request.getReader().readLine()) != null) {
        jb.append(line);
    }
    
    System.out.println("Datos recibidos para venta: " + jb.toString());
    
    JSONParser parser = new JSONParser();
    JSONObject data = (JSONObject) parser.parse(jb.toString());

    int cliente_id = Integer.parseInt(data.get("cliente_id").toString());
    String fechaStr = (String)data.get("fecha");
    JSONArray productos = (JSONArray)data.get("productos");
    
    // Calcular el total
    double total = 0;
    for (Object o : productos) {
        JSONObject producto = (JSONObject) o;
        double subtotal = Double.parseDouble(producto.get("subtotal").toString());
        total += subtotal;
    }
    
    // Formatear correctamente la fecha para PostgreSQL
    java.sql.Timestamp fecha = null;
    if (fechaStr != null && !fechaStr.isEmpty()) {
        try {
            // Si la fecha viene en formato yyyy-MM-ddTHH:mm (input datetime-local)
            if (fechaStr.contains("T")) {
                fechaStr = fechaStr.replace("T", " ") + ":00";
            }
            fecha = java.sql.Timestamp.valueOf(fechaStr);
        } catch (Exception e) {
            // Si hay error, usar la fecha actual
            fecha = new java.sql.Timestamp(System.currentTimeMillis());
            System.out.println("Error formateando fecha, usando fecha actual: " + e.getMessage());
        }
    } else {
        // Si no hay fecha, usar la actual
        fecha = new java.sql.Timestamp(System.currentTimeMillis());
    }
    
    // Iniciar transacción
    conn.setAutoCommit(false);
    
    try {
        // Insertar la venta - usar total_con_iva en lugar de total
        PreparedStatement ps = conn.prepareStatement(
            "INSERT INTO ventas (cliente_id, fecha, estado, total_con_iva, usuario_id) VALUES (?, ?, 'Registrado', ?, ?)",
            Statement.RETURN_GENERATED_KEYS);
        ps.setInt(1, cliente_id);
        ps.setTimestamp(2, fecha);
        ps.setDouble(3, total); // Este va a total_con_iva
        ps.setInt(4, 1); // Usuario por defecto
        ps.executeUpdate();
        
        // Obtener el ID de la venta insertada
        int idVenta = 0;
        ResultSet rs = ps.getGeneratedKeys();
        if (rs.next()) {
            idVenta = rs.getInt(1);
        }
        rs.close();
        
        // Insertar los detalles de la venta - usar las columnas correctas
        PreparedStatement psDetalle = conn.prepareStatement(
            "INSERT INTO detalle_ventas (venta_id, producto_id, cantidad, precio_unitario_con_iva, subtotal_con_iva, precio_unitario_sin_iva, iva_porcentaje, iva_monto, subtotal_sin_iva) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
        
        // Porcentaje de IVA (10% como ejemplo)
        double ivaPorcentaje = 10.0;
        
        for (Object o : productos) {
            JSONObject producto = (JSONObject) o;
            int idproducto = Integer.parseInt(producto.get("id").toString());
            int cantidad = Integer.parseInt(producto.get("cantidad").toString());
            double preciounitario = Double.parseDouble(producto.get("precio").toString());
            double subtotal = Double.parseDouble(producto.get("subtotal").toString());
            
            // Calcular valores sin IVA
            double precioUnitarioSinIva = preciounitario / (1 + (ivaPorcentaje / 100));
            double subtotalSinIva = subtotal / (1 + (ivaPorcentaje / 100));
            double ivaMonto = subtotal - subtotalSinIva;
            
            psDetalle.setInt(1, idVenta);
            psDetalle.setInt(2, idproducto);
            psDetalle.setInt(3, cantidad);
            psDetalle.setDouble(4, preciounitario); // precio_unitario_con_iva
            psDetalle.setDouble(5, subtotal); // subtotal_con_iva
            psDetalle.setDouble(6, precioUnitarioSinIva); // precio_unitario_sin_iva
            psDetalle.setDouble(7, ivaPorcentaje); // iva_porcentaje
            psDetalle.setDouble(8, ivaMonto); // iva_monto
            psDetalle.setDouble(9, subtotalSinIva); // subtotal_sin_iva
            psDetalle.executeUpdate();
            
            // Actualizar el stock del producto
            PreparedStatement psUpdateStock = conn.prepareStatement(
                "UPDATE productos SET cantidad = cantidad - ? WHERE id = ?");
            psUpdateStock.setInt(1, cantidad);
            psUpdateStock.setInt(2, idproducto);
            psUpdateStock.executeUpdate();
            psUpdateStock.close();
        }
        
        psDetalle.close();
        ps.close();
        
        // Confirmar la transacción
        conn.commit();
        
        JSONObject resp = new JSONObject();
        resp.put("mensaje", "Venta registrada correctamente.");
        out.print(resp);
        out.flush();
        
    } catch (Exception e) {
        // Revertir la transacción en caso de error
        conn.rollback();
        throw e;
    } finally {
        conn.setAutoCommit(true);
    }


    } else if ("anular".equals(accion)) {
        int id = Integer.parseInt(request.getParameter("id"));
        
        // Iniciar transacción
        conn.setAutoCommit(false);
        
        try {
            // Primero, obtener los detalles de la venta para revertir el stock
            PreparedStatement psSelect = conn.prepareStatement(
                "SELECT producto_id, cantidad FROM detalle_ventas WHERE venta_id = ?");
            psSelect.setInt(1, id);
            ResultSet rs = psSelect.executeQuery();
            
            // Revertir el stock de productos
            while (rs.next()) {
                int idproducto = rs.getInt("producto_id");
                int cantidad = rs.getInt("cantidad");
                
                PreparedStatement psUpdateStock = conn.prepareStatement(
                    "UPDATE productos SET cantidad = cantidad + ? WHERE id = ?");
                psUpdateStock.setInt(1, cantidad);
                psUpdateStock.setInt(2, idproducto);
                psUpdateStock.executeUpdate();
                psUpdateStock.close();
            }
            
            rs.close();
            psSelect.close();
            
            // Anular la venta
            PreparedStatement psAnular = conn.prepareStatement(
                "UPDATE ventas SET estado = 'Anulado' WHERE id = ?");
            psAnular.setInt(1, id);
            psAnular.executeUpdate();
            psAnular.close();
            
            // Confirmar la transacción
            conn.commit();
            
            JSONObject resp = new JSONObject();
            resp.put("mensaje", "Venta anulada correctamente.");
            out.print(resp);
            out.flush();
            
        } catch (Exception e) {
            // Revertir la transacción en caso de error
            conn.rollback();
            throw e;
        } finally {
            conn.setAutoCommit(true);
        }
        
   } else if ("verDetalle".equals(accion)) {
    int id = Integer.parseInt(request.getParameter("id"));
    
    JSONObject respuesta = new JSONObject();
    
    try {
        // Obtener información básica de la venta
        String sqlVenta = "SELECT v.id, c.nombre AS cliente, v.fecha, v.estado, v.total_con_iva as total " +
                         "FROM ventas v " +
                         "LEFT JOIN clientes c ON v.cliente_id = c.id " +
                         "WHERE v.id = ?";
        PreparedStatement psVenta = conn.prepareStatement(sqlVenta);
        psVenta.setInt(1, id);
        ResultSet rsVenta = psVenta.executeQuery();
        
        if (rsVenta.next()) {
            JSONObject venta = new JSONObject();
            venta.put("id", rsVenta.getInt("id"));
            venta.put("cliente", rsVenta.getString("cliente") != null ? rsVenta.getString("cliente") : "Sin cliente");
            
            // Formatear fecha
            String fechaOriginal = rsVenta.getString("fecha");
            String fechaFormateada = fechaOriginal;
            if (fechaOriginal != null && fechaOriginal.length() > 10) {
                fechaFormateada = fechaOriginal.substring(0, 16);
            }
            venta.put("fecha", fechaFormateada);
            venta.put("estado", rsVenta.getString("estado"));
            venta.put("total", rsVenta.getDouble("total"));
            
            respuesta.put("venta", venta);
            
            // Obtener detalles de la venta - usar precio_unitario_con_iva
            String sqlDetalles = "SELECT p.nombre AS producto, dv.cantidad, dv.precio_unitario_con_iva as precio_unitario, dv.subtotal_con_iva as subtotal " +
                                "FROM detalle_ventas dv " +
                                "LEFT JOIN productos p ON dv.producto_id = p.id " +
                                "WHERE dv.venta_id = ?";
            PreparedStatement psDetalles = conn.prepareStatement(sqlDetalles);
            psDetalles.setInt(1, id);
            ResultSet rsDetalles = psDetalles.executeQuery();
            
            JSONArray detalles = new JSONArray();
            while (rsDetalles.next()) {
                JSONObject detalle = new JSONObject();
                detalle.put("producto", rsDetalles.getString("producto") != null ? rsDetalles.getString("producto") : "Producto no encontrado");
                detalle.put("cantidad", rsDetalles.getInt("cantidad"));
                detalle.put("precio_unitario", rsDetalles.getDouble("precio_unitario"));
                detalle.put("subtotal", rsDetalles.getDouble("subtotal"));
                detalles.add(detalle);
            }
            
            respuesta.put("detalles", detalles);
            
            rsDetalles.close();
            psDetalles.close();
        } else {
            respuesta.put("error", "Venta no encontrada");
        }
        
        rsVenta.close();
        psVenta.close();
        
    } catch (Exception e) {
        respuesta.put("error", "Error al obtener los detalles: " + e.getMessage());
        System.err.println("Error en verDetalle: " + e.getMessage());
        e.printStackTrace();
    }
    
    out.print(respuesta);
    out.flush();

    } else if ("insertarCliente".equals(accion)) {
        StringBuilder jb = new StringBuilder();
        String line;
        while((line = request.getReader().readLine()) != null) {
            jb.append(line);
        }
        
        JSONParser parser = new JSONParser();
        JSONObject data = (JSONObject) parser.parse(jb.toString());

        String nombre = (String) data.get("nombre");
        String documento = (String) data.get("documento");
        String telefono = (String) data.get("telefono");
        String direccion = (String) data.get("direccion");
        String email = (String) data.get("email");
        
        PreparedStatement ps = conn.prepareStatement(
            "INSERT INTO clientes (nombre, documento, telefono, direccion, email) VALUES (?, ?, ?, ?, ?)",
            Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, nombre);
        ps.setString(2, documento);
        ps.setString(3, telefono);
        ps.setString(4, direccion);
        ps.setString(5, email);
        ps.executeUpdate();
        
        // Obtener el ID del cliente insertado
        int idCliente = 0;
        ResultSet rs = ps.getGeneratedKeys();
        if (rs.next()) {
            idCliente = rs.getInt(1);
        }
        rs.close();
        ps.close();
        
        JSONObject resp = new JSONObject();
        resp.put("id", idCliente);
        resp.put("mensaje", "Cliente agregado correctamente");
        out.print(resp);
        out.flush();
        
    } else {
        JSONObject error = new JSONObject();
        error.put("mensaje", "Acción no válida: " + accion);
        out.print(error);
        out.flush();
    }
} catch(Exception e) {
    System.err.println("Error en ventascontrolador.jsp: " + e.getMessage());
    e.printStackTrace();
    
    JSONObject error = new JSONObject();
    error.put("mensaje", "Error: " + e.getMessage());
    out.print(error);
    out.flush();
}
%>