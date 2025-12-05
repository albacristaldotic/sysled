<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
try {
    String busqueda = request.getParameter("busqueda");
    Connection conn = (Connection) request.getAttribute("conn");
    
    String sql = "SELECT * FROM productos";
    if (busqueda != null && !busqueda.trim().isEmpty()) {
        sql += " WHERE LOWER(nombre) LIKE ? OR LOWER(codigo) LIKE ?";
    }
    sql += " ORDER BY id";
    
    PreparedStatement ps = conn.prepareStatement(sql);
    
    if (busqueda != null && !busqueda.trim().isEmpty()) {
        ps.setString(1, "%" + busqueda.toLowerCase() + "%");
        ps.setString(2, "%" + busqueda.toLowerCase() + "%");
    }
    
    ResultSet rs = ps.executeQuery();
%>

<table class="table table-bordered table-striped">
    <thead class="thead-dark">
        <tr>
            <th>ID</th>
            <th>Nombre</th>
            <th>Código</th>
            <th>Descripción</th>
            <th>Precio</th>
            <th>Cantidad</th>
            <th>Categoría</th>
            <th>Acciones</th>
        </tr>
    </thead>
    <tbody>
    <%
    boolean hayResultados = false;
    while (rs.next()) {
        hayResultados = true;
    %>
        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("nombre") %></td>
            <td><%= rs.getString("codigo") %></td>
            <td><%= rs.getString("descripcion") %></td>
            <td><%= String.format("%,.2f", rs.getDouble("precio")) %></td>
            <td><%= rs.getInt("cantidad") %></td>
            <td><%= rs.getString("categoria") %></td>
            <td>
                <a href="producto_form.jsp?id=<%= rs.getInt("id") %>" class="btn btn-sm btn-primary">Editar</a>
                <a href="producto_delete.jsp?id=<%= rs.getInt("id") %>" class="btn btn-sm btn-danger" 
                   onclick="return confirm('¿Seguro que deseas eliminar este producto?')">Eliminar</a>
            </td>
        </tr>
    <%
    }
    
    if (!hayResultados) {
    %>
        <tr>
            <td colspan="8" class="text-center">No se encontraron productos</td>
        </tr>
    <%
    }
    
    rs.close();
    ps.close();
} catch(Exception e) {
    out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    e.printStackTrace();
}
%>
    </tbody>
</table>