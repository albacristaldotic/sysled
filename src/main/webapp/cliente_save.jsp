<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    int id = 0;
    String idStr = request.getParameter("id");
    if (idStr != null && !idStr.isEmpty()) {
        id = Integer.parseInt(idStr);
    }

    String nombre = request.getParameter("nombre");
    String documento = request.getParameter("documento");
    String email = request.getParameter("email");
    String telefono = request.getParameter("telefono");
    String direccion = request.getParameter("direccion");

    Connection conn = null;
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");

        if (id == 0) {
            // INSERT sin fecha_alta
            String sql = "INSERT INTO clientes (nombre, email, telefono, direccion, documento) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, nombre);
            ps.setString(2, email);
            ps.setString(3, telefono);
            ps.setString(4, direccion);
            ps.setString(5, documento);
            ps.executeUpdate();
            ps.close();
        } else {
            // UPDATE sin fecha_alta
            String sql = "UPDATE clientes SET nombre = ?, email = ?, telefono = ?, direccion = ?, documento = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, nombre);
            ps.setString(2, email);
            ps.setString(3, telefono);
            ps.setString(4, direccion);
            ps.setString(5, documento);
            ps.setInt(6, id);
            ps.executeUpdate();
            ps.close();
        }

        response.sendRedirect("clientes.jsp");

    } catch (Exception e) {
        out.println("Error al guardar cliente: " + e.getMessage());
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { }
        }
    }
%>
