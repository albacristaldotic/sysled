<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<h2>Insertar Producto</h2>
<form action="producto_save.jsp" method="post">
    Nombre: <input type="text" name="nombre"><br>
    Código: <input type="text" name="codigo"><br>
    Descripción: <input type="text" name="descripcion"><br>
    Precio: <input type="number" name="precio" step="0.01"><br>
    Cantidad: <input type="number" name="cantidad"><br>
    
    Categoría:
    <select name="categoria_id">
        <option value="">Seleccione una categoría</option>
        <%
            PreparedStatement ps = conn.prepareStatement("SELECT id, nombre FROM categorias ORDER BY nombre");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
        %>
            <option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
        <%
            }
            rs.close();
            ps.close();
        %>
    </select><br>
    
    <input type="submit" value="Guardar">
</form>
