<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="org.json.*" %>
<%@ page import="java.util.*" %>
<%
    response.setHeader("Access-Control-Allow-Origin", "*");
    response.setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
    response.setHeader("Access-Control-Allow-Headers", "Content-Type");
    
    String accion = request.getParameter("accion");
    System.out.println("=== ACCIÓN SOLICITADA: " + accion + " ===");
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    try {
        // CONEXIÓN POSTGRESQL - CORREGIDA
        String driver = "org.postgresql.Driver";
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String usuario = "postgres";
        String clave = "123";
        
        System.out.println("Cargando driver: " + driver);
        Class.forName(driver);
        System.out.println("Conectando a: " + url);
        conn = DriverManager.getConnection(url, usuario, clave);
        System.out.println("✅ Conexión exitosa a PostgreSQL");
        
        if ("listarProveedores".equals(accion)) {
            System.out.println("Listando proveedores...");
            String sql = "SELECT id, nombre FROM proveedores WHERE activo = true ORDER BY nombre";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            JSONArray proveedores = new JSONArray();
            while (rs.next()) {
                JSONObject proveedor = new JSONObject();
                proveedor.put("id", rs.getInt("id"));
                proveedor.put("nombre", rs.getString("nombre"));
                proveedores.put(proveedor);
            }
            
            System.out.println("Proveedores encontrados: " + proveedores.length());
            out.print(proveedores.toString());
            
        } else if ("listarProductos".equals(accion)) {
            System.out.println("Listando productos...");
            String sql = "SELECT id, nombre, preciocompra as precio FROM productos WHERE activo = true ORDER BY nombre";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            JSONArray productos = new JSONArray();
            while (rs.next()) {
                JSONObject producto = new JSONObject();
                producto.put("id", rs.getInt("id"));
                producto.put("nombre", rs.getString("nombre"));
                producto.put("precio", rs.getDouble("precio"));
                productos.put(producto);
            }
            
            System.out.println("Productos encontrados: " + productos.length());
            out.print(productos.toString());
            
        } else if ("listarCategorias".equals(accion)) {
            System.out.println("Listando categorías...");
            String sql = "SELECT id, nombre FROM categorias ORDER BY nombre";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            JSONArray categorias = new JSONArray();
            while (rs.next()) {
                JSONObject categoria = new JSONObject();
                categoria.put("id", rs.getInt("id"));
                categoria.put("nombre", rs.getString("nombre"));
                categorias.put(categoria);
            }
            
            System.out.println("Categorías encontradas: " + categorias.length());
            out.print(categorias.toString());
            
        } else if ("insertarProveedor".equals(accion)) {
            System.out.println("Insertando nuevo proveedor...");
            // Obtener parámetros
            String nombre = request.getParameter("nombre");
            String ruc = request.getParameter("ruc");
            String email = request.getParameter("email");
            String telefono = request.getParameter("telefono");
            String direccion = request.getParameter("direccion");
            String rubro = request.getParameter("rubro");
            
            System.out.println("Datos recibidos - Nombre: " + nombre + ", RUC: " + ruc + ", Email: " + email);
            
            String sql = "INSERT INTO proveedores (nombre, ruc, email, telefono, direccion, rubro, activo) VALUES (?, ?, ?, ?, ?, ?, true)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nombre);
            pstmt.setString(2, ruc);
            pstmt.setString(3, email);
            pstmt.setString(4, telefono);
            pstmt.setString(5, direccion);
            pstmt.setString(6, rubro);
            
            int filas = pstmt.executeUpdate();
            System.out.println("Filas afectadas: " + filas);
            
            JSONObject respuesta = new JSONObject();
            if (filas > 0) {
                respuesta.put("success", true);
                respuesta.put("mensaje", "Proveedor agregado exitosamente");
                System.out.println("✅ Proveedor insertado correctamente");
            } else {
                respuesta.put("success", false);
                respuesta.put("mensaje", "Error al agregar proveedor");
                System.out.println("❌ Error insertando proveedor");
            }
            
            out.print(respuesta.toString());
            
        } else if ("insertarProducto".equals(accion)) {
            System.out.println("Insertando nuevo producto...");
            // Obtener parámetros
            String nombre = request.getParameter("nombre");
            String codigo = request.getParameter("codigo");
            String descripcion = request.getParameter("descripcion");
            String precioStr = request.getParameter("precio");
            String categoriaIdStr = request.getParameter("categoria_id");
            String ivaIdStr = request.getParameter("iva_id");
            
            System.out.println("Datos recibidos - Nombre: " + nombre + ", Código: " + codigo + ", Precio: " + precioStr);
            
            double precio = Double.parseDouble(precioStr);
            int categoria_id = Integer.parseInt(categoriaIdStr);
            int iva_id = Integer.parseInt(ivaIdStr);
            
            String sql = "INSERT INTO productos (nombre, codigo, descripcion, preciocompra, categoria_id, iva_id, activo, cantidad) VALUES (?, ?, ?, ?, ?, ?, true, 0)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, nombre);
            pstmt.setString(2, codigo);
            pstmt.setString(3, descripcion);
            pstmt.setDouble(4, precio);
            pstmt.setInt(5, categoria_id);
            pstmt.setInt(6, iva_id);
            
            int filas = pstmt.executeUpdate();
            System.out.println("Filas afectadas: " + filas);
            
            JSONObject respuesta = new JSONObject();
            if (filas > 0) {
                respuesta.put("success", true);
                respuesta.put("mensaje", "Producto agregado exitosamente");
                System.out.println("✅ Producto insertado correctamente");
            } else {
                respuesta.put("success", false);
                respuesta.put("mensaje", "Error al agregar producto");
                System.out.println("❌ Error insertando producto");
            }
            
            out.print(respuesta.toString());
            
        } else if ("insertarCategoria".equals(accion)) {
            // Insertar nueva categoría
            System.out.println("Insertando nueva categoría...");
            String nombre = request.getParameter("nombre");
            String descripcion = request.getParameter("descripcion");
            
            System.out.println("Datos recibidos - Nombre: " + nombre + ", Descripción: " + descripcion);
            
            // Generar código automático
            String codigo = "CAT-" + System.currentTimeMillis();
            
            String sql = "INSERT INTO categorias (nombre, codigo, descripcion) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, nombre);
            pstmt.setString(2, codigo);
            pstmt.setString(3, descripcion);
            
            int filas = pstmt.executeUpdate();
            System.out.println("Filas afectadas: " + filas);
            
            JSONObject respuesta = new JSONObject();
            if (filas > 0) {
                // Obtener el ID de la categoría insertada
                rs = pstmt.getGeneratedKeys();
                int idCategoria = 0;
                if (rs.next()) {
                    idCategoria = rs.getInt(1);
                }
                respuesta.put("success", true);
                respuesta.put("mensaje", "Categoría agregada exitosamente");
                respuesta.put("id", idCategoria);
                respuesta.put("nombre", nombre);
                System.out.println("✅ Categoría insertada correctamente - ID: " + idCategoria);
            } else {
                respuesta.put("success", false);
                respuesta.put("mensaje", "Error al agregar categoría");
                System.out.println("❌ Error insertando categoría");
            }
            
            out.print(respuesta.toString());
            
        } else if ("obtenerDetalle".equals(accion)) {
            // Obtener detalle de una compra específica
            int idCompra = Integer.parseInt(request.getParameter("id"));
            System.out.println("Obteniendo detalle de compra ID: " + idCompra);
            
            String sql = "SELECT " +
                        "p.nombre as producto, " +
                        "dc.cantidad, " +
                        "dc.precio, " +
                        "dc.subtotal, " +
                        "dc.iva_porcentaje, " +
                        "dc.iva_monto " +
                        "FROM detallecompras dc " +
                        "INNER JOIN productos p ON dc.idproducto = p.id " +
                        "WHERE dc.idcompra = ? " +
                        "ORDER BY p.nombre";
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, idCompra);
            rs = pstmt.executeQuery();
            
            JSONArray detalles = new JSONArray();
            while (rs.next()) {
                JSONObject detalle = new JSONObject();
                detalle.put("producto", rs.getString("producto"));
                detalle.put("cantidad", rs.getInt("cantidad"));
                detalle.put("precio", rs.getDouble("precio"));
                detalle.put("subtotal", rs.getDouble("subtotal"));
                detalle.put("iva_porcentaje", rs.getDouble("iva_porcentaje"));
                detalle.put("iva_monto", rs.getDouble("iva_monto"));
                detalles.put(detalle);
            }
            
            // También obtener información general de la compra
            String sqlCompra = "SELECT " +
                              "c.id, " +
                              "p.nombre as proveedor, " +
                              "c.fecha, " +
                              "c.estado, " +
                              "c.subtotal, " +
                              "c.iva, " +
                              "c.total_sin_iva " +
                              "FROM compras c " +
                              "INNER JOIN proveedores p ON c.idproveedor = p.id " +
                              "WHERE c.id = ?";
            
            pstmt = conn.prepareStatement(sqlCompra);
            pstmt.setInt(1, idCompra);
            rs = pstmt.executeQuery();
            
            JSONObject respuesta = new JSONObject();
            if (rs.next()) {
                JSONObject compra = new JSONObject();
                compra.put("id", rs.getInt("id"));
                compra.put("proveedor", rs.getString("proveedor"));
                compra.put("fecha", rs.getString("fecha"));
                compra.put("estado", rs.getString("estado"));
                compra.put("subtotal", rs.getDouble("subtotal"));
                compra.put("iva", rs.getDouble("iva"));
                compra.put("total_sin_iva", rs.getDouble("total_sin_iva"));
                
                respuesta.put("compra", compra);
                respuesta.put("detalles", detalles);
                respuesta.put("success", true);
            } else {
                respuesta.put("success", false);
                respuesta.put("mensaje", "Compra no encontrada");
            }
            
            System.out.println("Detalles encontrados: " + detalles.length());
            out.print(respuesta.toString());
            
        } else if ("listar".equals(accion)) {
            // Listar compras - CORREGIDO para PostgreSQL
            String sql = "SELECT c.id, p.nombre as proveedor, c.fecha, c.estado, c.total_sin_iva as total " +
                        "FROM compras c " +
                        "INNER JOIN proveedores p ON c.idproveedor = p.id " +
                        "ORDER BY c.fecha DESC, c.id DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            JSONArray compras = new JSONArray();
            while (rs.next()) {
                JSONObject compra = new JSONObject();
                compra.put("id", rs.getInt("id"));
                compra.put("proveedor", rs.getString("proveedor"));
                compra.put("fecha", rs.getString("fecha"));
                compra.put("estado", rs.getString("estado"));
                compra.put("total", rs.getDouble("total"));
                compras.put(compra);
            }
            
            out.print(compras.toString());
            
        } else if ("insertar".equals(accion)) {
            // Insertar nueva compra
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = request.getReader().readLine()) != null) {
                sb.append(line);
            }
            
            JSONObject datos = new JSONObject(sb.toString());
            int idproveedor = datos.getInt("idproveedor");
            String fecha = datos.getString("fecha");
            JSONArray productos = datos.getJSONArray("productos");
            
            System.out.println("Insertando compra - Proveedor: " + idproveedor + ", Fecha: " + fecha + ", Productos: " + productos.length());
            
            // Iniciar transacción
            conn.setAutoCommit(false);
            
            JSONObject respuesta = new JSONObject();
            
            try {
                // Calcular totales
                double subtotal = 0;
                double totalIva = 0;
                double totalSinIva = 0;
                
                // Calcular totales primero
                for (int i = 0; i < productos.length(); i++) {
                    JSONObject producto = productos.getJSONObject(i);
                    int cantidad = producto.getInt("cantidad");
                    double precio = producto.getDouble("precio");
                    double productoSubtotal = cantidad * precio;
                    subtotal += productoSubtotal;
                }
                
                // Por defecto usar 10% de IVA (ajusta según necesites)
                double ivaPorcentaje = 10.0;
                totalIva = subtotal * (ivaPorcentaje / 100);
                totalSinIva = subtotal + totalIva;
                
                // 1. Insertar la compra - CORREGIDO: usar to_date para PostgreSQL
                String sqlCompra = "INSERT INTO compras (idproveedor, fecha, estado, iva, subtotal, total_sin_iva, total_iva) VALUES (?, to_date(?, 'YYYY-MM-DD'), 'Registrado', ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(sqlCompra, Statement.RETURN_GENERATED_KEYS);
                pstmt.setInt(1, idproveedor);
                pstmt.setString(2, fecha);  // Se convierte a DATE usando to_date
                pstmt.setDouble(3, totalIva);
                pstmt.setDouble(4, subtotal);
                pstmt.setDouble(5, totalSinIva);
                pstmt.setDouble(6, totalIva);
                pstmt.executeUpdate();
                
                // Obtener el ID de la compra insertada
                int idCompra = 0;
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    idCompra = rs.getInt(1);
                }
                
                System.out.println("Compra insertada - ID: " + idCompra);
                
                // 2. Insertar detalles de compra
                String sqlDetalle = "INSERT INTO detallecompras (idcompra, idproducto, cantidad, precio, subtotal, iva_porcentaje, iva_monto) VALUES (?, ?, ?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(sqlDetalle);
                
                for (int i = 0; i < productos.length(); i++) {
                    JSONObject producto = productos.getJSONObject(i);
                    int idproducto = producto.getInt("id");
                    int cantidad = producto.getInt("cantidad");
                    double precio = producto.getDouble("precio");
                    double productoSubtotal = cantidad * precio;
                    double productoIvaMonto = productoSubtotal * (ivaPorcentaje / 100);
                    
                    pstmt.setInt(1, idCompra);
                    pstmt.setInt(2, idproducto);
                    pstmt.setInt(3, cantidad);
                    pstmt.setDouble(4, precio);
                    pstmt.setDouble(5, productoSubtotal);
                    pstmt.setDouble(6, ivaPorcentaje);
                    pstmt.setDouble(7, productoIvaMonto);
                    pstmt.executeUpdate();
                    
                    // 3. Actualizar stock del producto
                    String sqlStock = "UPDATE productos SET cantidad = cantidad + ? WHERE id = ?";
                    PreparedStatement pstmtStock = conn.prepareStatement(sqlStock);
                    pstmtStock.setInt(1, cantidad);
                    pstmtStock.setInt(2, idproducto);
                    pstmtStock.executeUpdate();
                    pstmtStock.close();
                    
                    System.out.println("Producto agregado - ID: " + idproducto + ", Cantidad: " + cantidad);
                }
                
                // Confirmar transacción
                conn.commit();
                
                respuesta.put("success", true);
                respuesta.put("mensaje", "Compra registrada exitosamente");
                respuesta.put("idCompra", idCompra);
                System.out.println("✅ Compra registrada exitosamente");
                
            } catch (Exception e) {
                // Revertir transacción en caso de error
                conn.rollback();
                respuesta.put("success", false);
                respuesta.put("mensaje", "Error al registrar compra: " + e.getMessage());
                System.out.println("❌ Error registrando compra: " + e.getMessage());
                e.printStackTrace();
            } finally {
                conn.setAutoCommit(true);
            }
            
            out.print(respuesta.toString());
            
        } else if ("eliminar".equals(accion)) {
            // Eliminar compra
            int id = Integer.parseInt(request.getParameter("id"));
            
            // Iniciar transacción
            conn.setAutoCommit(false);
            
            JSONObject respuesta = new JSONObject();
            
            try {
                // 1. Obtener detalles de la compra para revertir stock
                String sqlDetalles = "SELECT idproducto, cantidad FROM detallecompras WHERE idcompra = ?";
                pstmt = conn.prepareStatement(sqlDetalles);
                pstmt.setInt(1, id);
                rs = pstmt.executeQuery();
                
                // 2. Revertir stock de productos
                while (rs.next()) {
                    int idproducto = rs.getInt("idproducto");
                    int cantidad = rs.getInt("cantidad");
                    
                    String sqlRevertirStock = "UPDATE productos SET cantidad = cantidad - ? WHERE id = ?";
                    PreparedStatement pstmtStock = conn.prepareStatement(sqlRevertirStock);
                    pstmtStock.setInt(1, cantidad);
                    pstmtStock.setInt(2, idproducto);
                    pstmtStock.executeUpdate();
                    pstmtStock.close();
                }
                
                // 3. Eliminar detalles de compra
                String sqlEliminarDetalles = "DELETE FROM detallecompras WHERE idcompra = ?";
                pstmt = conn.prepareStatement(sqlEliminarDetalles);
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                
                // 4. Eliminar compra
                String sqlEliminarCompra = "DELETE FROM compras WHERE id = ?";
                pstmt = conn.prepareStatement(sqlEliminarCompra);
                pstmt.setInt(1, id);
                int filasAfectadas = pstmt.executeUpdate();
                
                if (filasAfectadas > 0) {
                    respuesta.put("success", true);
                    respuesta.put("mensaje", "Compra eliminada exitosamente");
                } else {
                    respuesta.put("success", false);
                    respuesta.put("mensaje", "No se pudo eliminar la compra");
                }
                
                // Confirmar transacción
                conn.commit();
                
            } catch (Exception e) {
                // Revertir transacción en caso de error
                conn.rollback();
                respuesta.put("success", false);
                respuesta.put("mensaje", "Error al eliminar compra: " + e.getMessage());
            } finally {
                conn.setAutoCommit(true);
            }
            
            out.print(respuesta.toString());
            
        } else {
            System.out.println("Acción no reconocida: " + accion);
            JSONObject respuesta = new JSONObject();
            respuesta.put("success", false);
            respuesta.put("mensaje", "Acción no válida: " + accion);
            out.print(respuesta.toString());
        }
        
    } catch (Exception e) {
        System.out.println("❌ ERROR EN CONTROLADOR: " + e.getMessage());
        e.printStackTrace();
        JSONObject error = new JSONObject();
        error.put("success", false);
        error.put("mensaje", "Error en el servidor: " + e.getMessage());
        out.print(error.toString());
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
%>