<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    String idStr = request.getParameter("id");
    int id = (idStr != null && !idStr.isEmpty()) ? Integer.parseInt(idStr) : 0;

    int cliente_id = Integer.parseInt(request.getParameter("cliente_id"));
    int usuario_id = Integer.parseInt(request.getParameter("usuario_id"));
    String fecha = request.getParameter("fecha");
    double total = Double.parseDouble(request.getParameter("total"));

    try {
        if (conn != null) {
            if (id == 0) {
                // Insertar nueva venta
                String sql = "INSERT INTO ventas (cliente_id, usuario_id, fecha, total) VALUES (?, ?, ?, ?)";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, cliente_id);
                ps.setInt(2, usuario_id);
                ps.setDate(3, Date.valueOf(fecha));
                ps.setDouble(4, total);
                ps.executeUpdate();
                ps.close();
            } else {
                // Actualizar venta existente
                String sql = "UPDATE ventas SET cliente_id=?, usuario_id=?, fecha=?, total=? WHERE id=?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, cliente_id);
                ps.setInt(2, usuario_id);
                ps.setDate(3, Date.valueOf(fecha));
                ps.setDouble(4, total);
                ps.setInt(5, id);
                ps.executeUpdate();
                ps.close();
            }
            response.sendRedirect("ventas.jsp");
        } else {
            out.println("Error: No hay conexión con la base de datos.");
        }
    } catch (Exception e) {
        out.println("Error al guardar la venta: " + e.getMessage());
    }
%>
