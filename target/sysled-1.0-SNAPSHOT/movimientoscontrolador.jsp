<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, javax.naming.*, javax.sql.DataSource, org.json.*" %>
<%
    String accion = request.getParameter("accion");
    
    if ("verDetalle".equals(accion)) {
        String id = request.getParameter("id");
        
        Connection conn = null;
        JSONObject respuesta = new JSONObject();
        
        try {
            Context initContext = new InitialContext();
            Context envContext = (Context) initContext.lookup("java:/comp/env");
            DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
            conn = ds.getConnection();
            
            // Consulta corregida - solo incluir columnas que existen
            String sql = "SELECT m.id, m.fecha, m.tipo, m.cantidad, m.motivo, m.usuario, " +
                        "p.codigo, p.nombre as producto_nombre " +
                        "FROM movimientos_inventario m " +
                        "LEFT JOIN productos p ON m.producto_id = p.id " +
                        "WHERE m.id = ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, Integer.parseInt(id));
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        respuesta.put("id", rs.getInt("id"));
                        respuesta.put("fecha", rs.getTimestamp("fecha").toString());
                        respuesta.put("producto", rs.getString("codigo") + " - " + rs.getString("producto_nombre"));
                        respuesta.put("tipo", rs.getString("tipo"));
                        respuesta.put("cantidad", rs.getInt("cantidad"));
                        respuesta.put("motivo", rs.getString("motivo") != null ? rs.getString("motivo") : "N/A");
                        respuesta.put("usuario", rs.getString("usuario") != null ? rs.getString("usuario") : "N/A");
                        // No incluir observaciones ya que no existe en la tabla
                    } else {
                        respuesta.put("error", "Movimiento no encontrado");
                    }
                }
            }
        } catch (Exception e) {
            // Fallback a conexión directa
            try {
                Class.forName("org.postgresql.Driver");
                String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
                String user = "postgres";
                String password = "123";
                conn = DriverManager.getConnection(url, user, password);
                
                // Misma consulta corregida para el fallback
                String sql = "SELECT m.id, m.fecha, m.tipo, m.cantidad, m.motivo, m.usuario, " +
                            "p.codigo, p.nombre as producto_nombre " +
                            "FROM movimientos_inventario m " +
                            "LEFT JOIN productos p ON m.producto_id = p.id " +
                            "WHERE m.id = ?";
                
                try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                    pstmt.setInt(1, Integer.parseInt(id));
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (rs.next()) {
                            respuesta.put("id", rs.getInt("id"));
                            respuesta.put("fecha", rs.getTimestamp("fecha").toString());
                            respuesta.put("producto", rs.getString("codigo") + " - " + rs.getString("producto_nombre"));
                            respuesta.put("tipo", rs.getString("tipo"));
                            respuesta.put("cantidad", rs.getInt("cantidad"));
                            respuesta.put("motivo", rs.getString("motivo") != null ? rs.getString("motivo") : "N/A");
                            respuesta.put("usuario", rs.getString("usuario") != null ? rs.getString("usuario") : "N/A");
                        } else {
                            respuesta.put("error", "Movimiento no encontrado");
                        }
                    }
                }
            } catch (Exception fallbackException) {
                respuesta.put("error", "Error de conexión: " + fallbackException.getMessage());
            }
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
        
        out.print(respuesta.toString());
    }
%>