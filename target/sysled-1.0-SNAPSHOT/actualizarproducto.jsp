<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
// Configurar codificación de caracteres
request.setCharacterEncoding("UTF-8");

// Variables para mensajes
String mensaje = "";
String tipoMensaje = "success"; // success, danger, warning

try {
    // Obtener parámetros del formulario
    int id = Integer.parseInt(request.getParameter("id"));
    String nombre = request.getParameter("nombre");
    String codigo = request.getParameter("codigo");
    String descripcion = request.getParameter("descripcion");
    String categoria = request.getParameter("categoria");
    String precioStr = request.getParameter("precio");
    String cantidadStr = request.getParameter("cantidad");
    
    // Validar campos obligatorios
    if (nombre == null || nombre.trim().isEmpty() ||
        codigo == null || codigo.trim().isEmpty() ||
        precioStr == null || precioStr.trim().isEmpty() ||
        cantidadStr == null || cantidadStr.trim().isEmpty() ||
        categoria == null || categoria.trim().isEmpty()) {
        
        throw new Exception("Todos los campos obligatorios deben estar completos");
    }
    
    // Convertir valores numéricos
    double precio = Double.parseDouble(precioStr);
    int cantidad = Integer.parseInt(cantidadStr);
    
    // Validar valores positivos
    if (precio <= 0) {
        throw new Exception("El precio debe ser mayor que cero");
    }
    
    if (cantidad < 0) {
        throw new Exception("La cantidad no puede ser negativa");
    }
    
    // Actualizar producto en la base de datos
   
    String sql = "UPDATE productos SET nombre=?, descripcion=?, precio=?, cantidad=?, categoria=?, codigo=? WHERE id=?";
    
    try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, nombre);
        ps.setString(2, descripcion);
        ps.setDouble(3, precio);
        ps.setInt(4, cantidad);
        ps.setString(5, categoria);
        ps.setString(6, codigo);
        ps.setInt(7, id);
        
        int filasAfectadas = ps.executeUpdate();
        
        if (filasAfectadas > 0) {
            mensaje = "Producto actualizado correctamente";
        } else {
            tipoMensaje = "warning";
            mensaje = "No se realizaron cambios en el producto";
        }
    }
    
} catch (NumberFormatException e) {
    tipoMensaje = "danger";
    mensaje = "Error en el formato de los números: " + e.getMessage();
} catch (SQLException e) {
    tipoMensaje = "danger";
    mensaje = "Error de base de datos: " + e.getMessage();
} catch (Exception e) {
    tipoMensaje = "danger";
    mensaje = "Error: " + e.getMessage();
} finally {
    // Redireccionar con mensaje
    String redirectURL = "productos.jsp?mensaje=" + java.net.URLEncoder.encode(mensaje, "UTF-8") +
                        "&tipo=" + tipoMensaje;
    response.sendRedirect(redirectURL);
}
%>
