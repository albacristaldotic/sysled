<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");
    String nombre = request.getParameter("nombre");
    String codigo = request.getParameter("codigo");
    String descripcion = request.getParameter("descripcion");
    double precio = Double.parseDouble(request.getParameter("precio"));
    int cantidad = Integer.parseInt(request.getParameter("cantidad"));
    int categoria_id = Integer.parseInt(request.getParameter("categoria_id"));

    try {
        PreparedStatement ps = conn.prepareStatement("INSERT INTO productos (nombre, codigo, descripcion, precio, cantidad, categoria_id) VALUES (?, ?, ?, ?, ?, ?)");
        ps.setString(1, nombre);
        ps.setString(2, codigo);
        ps.setString(3, descripcion);
        ps.setDouble(4, precio);
        ps.setInt(5, cantidad);
        ps.setInt(6, categoria_id);
        ps.executeUpdate();
        ps.close();
        response.sendRedirect("productos.jsp?success=Producto_agregado_correctamente");
    } catch (SQLException e) {
        e.printStackTrace();
        response.sendRedirect("productos.jsp?error=Error_al_agregar_el_producto");
    }
%>
