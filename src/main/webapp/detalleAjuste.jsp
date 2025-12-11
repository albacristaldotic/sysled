<%@ page import="java.sql.*" %>
<%@ page contentType="application/json; charset=UTF-8" %>
<%
    response.setHeader("Cache-Control", "no-cache");
    response.setHeader("Pragma", "no-cache");
    
    String id = request.getParameter("id");
    
    if (id == null || id.trim().isEmpty()) {
        out.print("{\"error\": \"ID no especificado\"}");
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
            out.print("{");
            out.print("\"id\": \"" + rs.getString("id") + "\",");
            out.print("\"fecha\": \"" + rs.getString("fecha_ajuste") + "\",");
            out.print("\"producto_id\": \"" + rs.getString("producto_id") + "\",");
            out.print("\"codigo_producto\": \"" + rs.getString("codigo_producto") + "\",");
            out.print("\"nombre_producto\": \"" + rs.getString("nombre_producto") + "\",");
            out.print("\"tipo_ajuste\": \"" + rs.getString("tipo_ajuste") + "\",");
            out.print("\"cantidad\": \"" + rs.getString("cantidad") + "\",");
            out.print("\"stock_anterior\": \"" + rs.getString("stock_anterior") + "\",");
            out.print("\"stock_nuevo\": \"" + rs.getString("stock_nuevo") + "\",");
            out.print("\"diferencia\": \"" + rs.getString("diferencia") + "\",");
            out.print("\"motivo\": \"" + (rs.getString("motivo") != null ? rs.getString("motivo").replace("\"", "\\\"") : "") + "\",");
            out.print("\"usuario\": \"" + rs.getString("usuario_nombre") + "\",");
            out.print("\"referencia\": \"" + (rs.getString("referencia") != null ? rs.getString("referencia") : "") + "\",");
            out.print("\"estado\": \"" + rs.getString("estado") + "\"");
            out.print("}");
        } else {
            out.print("{\"error\": \"Ajuste no encontrado\"}");
        }
        
        rs.close();
        pstmt.close();
    } catch (Exception e) {
        out.print("{\"error\": \"" + e.getMessage().replace("\"", "\\\"") + "\"}");
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>