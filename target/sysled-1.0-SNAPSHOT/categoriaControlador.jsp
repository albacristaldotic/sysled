<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
Connection conn = null;
try {
    String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
    String user = "postgres";
    String password = "123";

    Class.forName("org.postgresql.Driver");
    conn = DriverManager.getConnection(url, user, password);
    conn.setAutoCommit(true);

    String campo = request.getParameter("campo");
    if(campo == null) campo = "";

    if(campo.equals("listar")) {
        listarCategorias(out, conn);
    } else if(campo.equals("guardar") || campo.equals("modificar")) {
        guardarCategoria(out, conn, request, campo);
    } else if(campo.equals("eliminar")) {
        eliminarCategoria(out, conn, request.getParameter("id"));
    } else {
        out.print("error: acción inválida");
    }

} catch(Exception e) {
    out.print("error: " + e.getMessage());
} finally {
    if(conn != null) {
        try { conn.close(); } catch(Exception ex) {}
    }
}
%>

<%!
private void listarCategorias(JspWriter out, Connection conn) throws Exception {
    String sql = "SELECT id, nombre, codigo, descripcion FROM categorias ORDER BY id";
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery(sql);

    while(rs.next()) {
        int id = rs.getInt("id");
        String nombre = rs.getString("nombre");
        String codigo = rs.getString("codigo");
        String descripcion = rs.getString("descripcion");

        out.println("<tr>");
        out.println("<td>" + id + "</td>");
        out.println("<td>" + safeTexto(nombre) + "</td>");
        out.println("<td>" + safeTexto(codigo) + "</td>");
        out.println("<td>" + safeTexto(descripcion) + "</td>");
        out.println("<td>");
        out.println("<div class='btn-group'>");
        out.println("<button class='btn btn-sm btn-primary btn-action' onclick=\"editarCategoria(" + id + ", '" + escapeJS(nombre) + "', '" + escapeJS(codigo) + "', '" + escapeJS(descripcion) + "')\">");
        out.println("<i class='fas fa-edit'></i></button>");
        out.println("<button class='btn btn-sm btn-danger btn-action' onclick='eliminarCategoria(" + id + ")'>");
        out.println("<i class='fas fa-trash-alt'></i></button>");
        out.println("<button class='btn btn-sm btn-info btn-action' onclick='imprimirCategoria(" + id + ")'>");
        out.println("<i class='fas fa-print'></i></button>");
        out.println("</div>");
        out.println("</td>");
        out.println("</tr>");
    }

    rs.close();
    stmt.close();
}

// Guardar o modificar categoría
private void guardarCategoria(JspWriter out, Connection conn, javax.servlet.ServletRequest request, String accion) throws Exception {
    String id = request.getParameter("id");
    String nombre = request.getParameter("nombre");
    String codigo = request.getParameter("codigo");
    String descripcion = request.getParameter("descripcion");

    if(nombre == null || nombre.trim().isEmpty() || codigo == null || codigo.trim().isEmpty()) {
        out.print("error: campos obligatorios vacíos");
        return;
    }

    // Verificar código duplicado (excepto el registro actual)
    String sqlCheck = "SELECT id FROM categorias WHERE codigo = ? AND id != ?";
    PreparedStatement psCheck = conn.prepareStatement(sqlCheck);
    psCheck.setString(1, codigo.trim());
    psCheck.setInt(2, (id == null || id.isEmpty()) ? 0 : Integer.parseInt(id));
    ResultSet rsCheck = psCheck.executeQuery();
    if(rsCheck.next()) {
        out.print("codigo_duplicado");
        return;
    }
    rsCheck.close();
    psCheck.close();

    if(accion.equals("guardar")) {
        String sqlInsert = "INSERT INTO categorias (nombre, codigo, descripcion) VALUES (?, ?, ?)";
        PreparedStatement psInsert = conn.prepareStatement(sqlInsert);
        psInsert.setString(1, nombre.trim());
        psInsert.setString(2, codigo.trim());
        psInsert.setString(3, descripcion != null ? descripcion.trim() : "");
        psInsert.executeUpdate();
        psInsert.close();
        out.print("ok");
    } else if(accion.equals("modificar")) {
        String sqlUpdate = "UPDATE categorias SET nombre = ?, codigo = ?, descripcion = ? WHERE id = ?";
        PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate);
        psUpdate.setString(1, nombre.trim());
        psUpdate.setString(2, codigo.trim());
        psUpdate.setString(3, descripcion != null ? descripcion.trim() : "");
        psUpdate.setInt(4, Integer.parseInt(id));
        psUpdate.executeUpdate();
        psUpdate.close();
        out.print("ok");
    } else {
        out.print("error: acción inválida");
    }
}

private void eliminarCategoria(JspWriter out, Connection conn, String id) throws Exception {
    if(id == null || id.trim().isEmpty()) {
        out.print("error: id inválido");
        return;
    }
    String sqlDelete = "DELETE FROM categorias WHERE id = ?";
    PreparedStatement psDelete = conn.prepareStatement(sqlDelete);
    psDelete.setInt(1, Integer.parseInt(id));
    int filas = psDelete.executeUpdate();
    psDelete.close();

    if(filas > 0) {
        out.print("ok");
    } else {
        out.print("error: no se encontró categoría");
    }
}

// Función para evitar problemas con caracteres especiales en HTML
private String safeTexto(String texto) {
    if(texto == null) return "";
    return texto.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
}

// Escapar texto para JS en HTML inline
private String escapeJS(String texto) {
    if(texto == null) return "";
    return texto.replace("\\", "\\\\")
                .replace("'", "\\'")
                .replace("\"", "\\\"")
                .replace("\r", "")
                .replace("\n", " ");
}
%>