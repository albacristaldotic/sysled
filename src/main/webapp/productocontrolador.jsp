<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%
request.setCharacterEncoding("UTF-8");
response.setCharacterEncoding("UTF-8");

// Prevenir caché
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setDateHeader("Expires", 0);

String accion = request.getParameter("accion");
if (accion == null) accion = "";

String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
String user = "postgres";
String password = "123";

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("org.postgresql.Driver");
    conn = DriverManager.getConnection(url, user, password);

    // --- Lógica para LISTAR productos ---
    if ("listar".equals(accion)) {
        Statement stmt = null;
        try {
            stmt = conn.createStatement();
            
            // CONSULTA MODIFICADA - ORDENAR POR ID
            String query = "SELECT p.id, p.nombre, p.codigo, p.descripcion, p.precio, p.cantidad, c.nombre as categoria " +
                          "FROM productos p LEFT JOIN categorias c ON p.categoria_id = c.id " +
                          "ORDER BY p.id ASC";
            
            rs = stmt.executeQuery(query);
                
            while (rs.next()) {
                double precio = rs.getDouble("precio");
                String nombre = rs.getString("nombre");
                // Escapar comillas simples para JavaScript
                String nombreEscapado = nombre.replace("'", "\\'");
%>
<tr>
    <td><%= rs.getInt("id") %></td>
    <td><%= nombre %></td>
    <td><%= rs.getString("codigo") %></td>
    <td><%= rs.getString("descripcion") != null ? rs.getString("descripcion") : "" %></td>
    <td class="precio">Gs. <%= String.format("%,.0f", precio) %></td>
    <td class="cantidad"><%= rs.getInt("cantidad") %></td>
    <td><%= rs.getString("categoria") != null ? rs.getString("categoria") : "Sin categoría" %></td>
    <td>
        <div class="btn-group btn-group-sm" role="group">
            <button class="btn btn-outline-primary btn-action" 
                    onclick="mostrarFormulario('editar', <%= rs.getInt("id") %>)" 
                    title="Editar">
                <i class="fas fa-edit"></i>
            </button>
<button class="btn btn-outline-danger btn-action" onclick="imprimirProducto(<%= rs.getInt("id") %>)">
    <i class="fas fa-file-pdf"></i>
</button>

            <button class="btn btn-outline-danger btn-action" 
                    onclick="verificarRelaciones(<%= rs.getInt("id") %>, '<%= nombreEscapado %>')" 
                    title="Eliminar">
                <i class="fas fa-trash"></i>
            </button>
        </div>
    </td>
</tr>
<%
            }
        } finally {
            if (rs != null) {
                try { rs.close(); } catch (SQLException e) { /* ignorar */ }
            }
            if (stmt != null) {
                try { stmt.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }
        return;
    }

    // --- Lógica para CARGAR CATEGORIAS ---
    if ("cargarCategorias".equals(accion)) {
        Statement stmt = null;
        try {
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT id, nombre FROM categorias ORDER BY nombre");
            while(rs.next()) {
%>
<option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
<%
            }
        } finally {
            if (rs != null) {
                try { rs.close(); } catch (SQLException e) { /* ignorar */ }
            }
            if (stmt != null) {
                try { stmt.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }
        return;
    }

    // --- Lógica para OBTENER un producto por ID (para edición) ---
    if ("obtener".equals(accion)) {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            out.print("error: ID no proporcionado");
            return;
        }
        int id = Integer.parseInt(idStr);
        PreparedStatement psObtener = null;
        ResultSet rsObtener = null;
        try {
            psObtener = conn.prepareStatement("SELECT * FROM productos WHERE id=?");
            psObtener.setInt(1, id);
            rsObtener = psObtener.executeQuery();
            if (rsObtener.next()) {
                out.print(
                    rsObtener.getInt("id") + "|" +
                    (rsObtener.getString("nombre") == null ? "" : rsObtener.getString("nombre")) + "|" +
                    (rsObtener.getString("codigo") == null ? "" : rsObtener.getString("codigo")) + "|" +
                    (rsObtener.getString("descripcion") == null ? "" : rsObtener.getString("descripcion")) + "|" +
                    String.format("%.0f", rsObtener.getDouble("precio")) + "|" +
                    rsObtener.getInt("cantidad") + "|" +
                    (rsObtener.getObject("categoria_id") == null ? "" : rsObtener.getInt("categoria_id"))
                );
            } else {
                out.print("error: Producto no encontrado");
            }
        } finally {
            if (rsObtener != null) {
                try { rsObtener.close(); } catch (SQLException e) { /* ignorar */ }
            }
            if (psObtener != null) {
                try { psObtener.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }
        return;
    }

    // --- Lógica para GUARDAR o EDITAR un producto ---
    if ("guardar".equals(accion) || "editar".equals(accion)) {
        String nombre = request.getParameter("nombre");
        String codigo = request.getParameter("codigo");
        String descripcion = request.getParameter("descripcion");
        String precioStr = request.getParameter("precio");
        String cantidadStr = request.getParameter("cantidad");
        String categoriaIdStr = request.getParameter("categoria_id");
        String idStr = request.getParameter("id");
        
        // Validaciones básicas
        if (nombre == null || nombre.trim().isEmpty()) {
            out.print("error: El nombre es obligatorio");
            return;
        }
        if (codigo == null || codigo.trim().isEmpty()) {
            out.print("error: El código es obligatorio");
            return;
        }
        
        // Conversión de datos numéricos
        double precio = 0;
        int cantidad = 0;
        int categoriaId = 0;
        int id = 0;
        
        try {
            precio = Double.parseDouble(precioStr);
            cantidad = Integer.parseInt(cantidadStr);
            categoriaId = Integer.parseInt(categoriaIdStr);
            if (idStr != null && !idStr.isEmpty()) {
                id = Integer.parseInt(idStr);
            }
        } catch (NumberFormatException e) {
            out.print("error: Datos numéricos inválidos");
            return;
        }

        // Verificar si el código ya existe para otro producto
        PreparedStatement psVerificar = null;
        ResultSet rsVerificar = null;
        try {
            psVerificar = conn.prepareStatement("SELECT id FROM productos WHERE codigo=? AND id<>?");
            psVerificar.setString(1, codigo);
            psVerificar.setInt(2, id);
            rsVerificar = psVerificar.executeQuery();
            if (rsVerificar.next()) {
                out.print("duplicado");
                return;
            }
        } finally {
            if (rsVerificar != null) {
                try { rsVerificar.close(); } catch (SQLException e) { /* ignorar */ }
            }
            if (psVerificar != null) {
                try { psVerificar.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }

        PreparedStatement psGuardar = null;
        try {
            if ("guardar".equals(accion)) {
                // INSERTAR nuevo producto
                psGuardar = conn.prepareStatement("INSERT INTO productos(nombre, codigo, descripcion, precio, cantidad, categoria_id) VALUES(?,?,?,?,?,?)");
                psGuardar.setString(1, nombre);
                psGuardar.setString(2, codigo);
                psGuardar.setString(3, descripcion);
                psGuardar.setDouble(4, precio);
                psGuardar.setInt(5, cantidad);
                psGuardar.setInt(6, categoriaId);
                psGuardar.executeUpdate();
                out.print("ok");
            } else { 
                // EDITAR producto existente
                psGuardar = conn.prepareStatement("UPDATE productos SET nombre=?, codigo=?, descripcion=?, precio=?, cantidad=?, categoria_id=? WHERE id=?");
                psGuardar.setString(1, nombre);
                psGuardar.setString(2, codigo);
                psGuardar.setString(3, descripcion);
                psGuardar.setDouble(4, precio);
                psGuardar.setInt(5, cantidad);
                psGuardar.setInt(6, categoriaId);
                psGuardar.setInt(7, id);
                psGuardar.executeUpdate();
                out.print("ok");
            }
        } finally {
            if (psGuardar != null) {
                try { psGuardar.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }
        return;
    }

    // --- Lógica para ELIMINAR un producto ---
    if ("eliminar".equals(accion)) {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            out.print("error: ID no proporcionado para eliminar");
            return;
        }
        int id = Integer.parseInt(idStr);
        
        PreparedStatement psEliminar = null;
        try {
            // ELIMINACIÓN DIRECTA
            psEliminar = conn.prepareStatement("DELETE FROM productos WHERE id=?");
            psEliminar.setInt(1, id);
            int filasAfectadas = psEliminar.executeUpdate();

            if (filasAfectadas > 0) {
                out.print("ok");
            } else {
                out.print("error: Producto no encontrado para eliminar");
            }
        } finally {
            if (psEliminar != null) {
                try { psEliminar.close(); } catch (SQLException e) { /* ignorar */ }
            }
        }
        return;
    }

} catch (Exception e) {
    // Manejo genérico de errores
    out.print("error: " + e.getMessage());
    e.printStackTrace();
} finally {
    // Cerrar recursos
    try {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    } catch (SQLException e) {
        // Ignorar errores al cerrar
    }
}
%>