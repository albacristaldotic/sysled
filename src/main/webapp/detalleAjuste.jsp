<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, org.json.*" %>
<%
    String id = request.getParameter("id");
    JSONObject respuesta = new JSONObject();
    
    if (id == null || id.trim().isEmpty()) {
        respuesta.put("error", "ID no especificado");
        out.print(respuesta.toString());
        return;
    }
    
    Connection conn = null;
    try {
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        String sql = "SELECT * FROM ajustes_inventario WHERE id = ?";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(id));
        ResultSet rs = pstmt.executeQuery();
        
        if (rs.next()) {
            respuesta.put("id", rs.getInt("id"));
            respuesta.put("fecha", rs.getString("fecha"));
            respuesta.put("producto_id", rs.getInt("producto_id"));
            respuesta.put("codigo_producto", rs.getString("codigo_producto"));
            respuesta.put("nombre_producto", rs.getString("nombre_producto"));
            respuesta.put("tipo_ajuste", rs.getString("tipo_ajuste"));
            respuesta.put("cantidad", rs.getInt("cantidad"));
            respuesta.put("stock_anterior", rs.getInt("stock_anterior"));
            respuesta.put("stock_nuevo", rs.getInt("stock_nuevo"));
            respuesta.put("motivo", rs.getString("motivo"));
            respuesta.put("usuario", rs.getString("usuario"));
            respuesta.put("referencia", rs.getString("referencia"));
        } else {
            respuesta.put("error", "Ajuste no encontrado");
        }
        
        rs.close();
        pstmt.close();
    } catch (Exception e) {
        respuesta.put("error", e.getMessage());
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
    }
    
    out.print(respuesta.toString());
%>