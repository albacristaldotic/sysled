<%@ page contentType="application/json; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, org.json.*" %>
<%@ include file="conexion.jsp" %>

<%
// Este controlador está diseñado específicamente para devolver categorías en formato JSON
// para ser consumido por otras páginas (como producto.jsp).

try {
    JSONArray listaCategorias = new JSONArray();

    String sql = "SELECT id, nombre FROM categorias ORDER BY nombre ASC";
    PreparedStatement ps = conn.prepareStatement(sql);
    ResultSet rs = ps.executeQuery();

    while (rs.next()) {
        JSONObject obj = new JSONObject();
        obj.put("id", rs.getInt("id"));
        obj.put("nombre", rs.getString("nombre"));
        listaCategorias.put(obj);
    }

    rs.close();
    ps.close();

    // Imprime el JSON de las categorías
    out.print(listaCategorias.toString());

} catch(Exception e) {
    // En caso de error, también es importante devolver un JSON con el error
    response.setStatus(500); // Código de error interno del servidor
    out.print("{\"error\":\"Error al cargar categorías\", \"detalle\":\"" + e.getMessage() + "\"}");
    e.printStackTrace(response.getWriter()); // Imprime el stack trace para depuración en el log del servidor
} finally {
    try {
        if (conn != null) conn.close(); // Asegura que la conexión se cierre
    } catch (SQLException e) {
        System.err.println("Error al cerrar conexión en categoriaJsonControlador: " + e.getMessage());
    }
}
%>