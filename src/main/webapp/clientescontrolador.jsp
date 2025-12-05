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
        listarClientes(out, conn);
    } else if(campo.equals("guardar") || campo.equals("modificar")) {
        guardarCliente(out, conn, request, campo);
    } else if(campo.equals("eliminar")) {
        eliminarCliente(out, conn, request.getParameter("id"));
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
private void listarClientes(JspWriter out, Connection conn) throws Exception {
    String sql = "SELECT id, nombre, documento, email, telefono, direccion FROM clientes ORDER BY id";
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery(sql);

    while(rs.next()) {
        int id = rs.getInt("id");
        String nombre = rs.getString("nombre");
        String documento = rs.getString("documento");
        String email = rs.getString("email");
        String telefono = rs.getString("telefono");
        String direccion = rs.getString("direccion");

        out.println("<tr>");
        out.println("<td>" + id + "</td>");
        out.println("<td>" + safeTexto(nombre) + "</td>");
        out.println("<td>" + safeTexto(documento) + "</td>");
        out.println("<td>" + safeTexto(email) + "</td>");
        out.println("<td>" + safeTexto(telefono) + "</td>");
        out.println("<td>" + safeTexto(direccion) + "</td>");
        out.println("<td>");
        out.println("<div class='btn-group'>");
        out.println("<button class='btn btn-sm btn-primary btn-action' onclick=\"editarCliente(" + id + ", '" + escapeJS(nombre) + "', '" + escapeJS(documento) + "', '" + escapeJS(email) + "', '" + escapeJS(telefono) + "', '" + escapeJS(direccion) + "')\">");
        out.println("<i class='fas fa-edit'></i></button>");
        out.println("<button class='btn btn-sm btn-danger btn-action' onclick='eliminarCliente(" + id + ")'>");
        out.println("<i class='fas fa-trash-alt'></i></button>");
        out.println("<button class='btn btn-sm btn-info btn-action' onclick='imprimirCliente(" + id + ")'>");
        out.println("<i class='fas fa-print'></i></button>");
        out.println("</div>");
        out.println("</td>");
        out.println("</tr>");
    }

    rs.close();
    stmt.close();
}

// Guardar o modificar cliente
// Guardar o modificar cliente
private void guardarCliente(JspWriter out, Connection conn, javax.servlet.ServletRequest request, String accion) throws Exception {
    String id = request.getParameter("id");
    String nombre = request.getParameter("nombre");
    String documento = request.getParameter("documento");
    String email = request.getParameter("email");
    String telefono = request.getParameter("telefono");
    String direccion = request.getParameter("direccion");

    PreparedStatement ps;
    if ("guardar".equals(accion)) {
        String sql = "INSERT INTO clientes(nombre, documento, email, telefono, direccion) VALUES(?,?,?,?,?)";
        ps = conn.prepareStatement(sql);
        ps.setString(1, nombre);
        ps.setString(2, documento);
        ps.setString(3, email);
        ps.setString(4, telefono);
        ps.setString(5, direccion);
        ps.executeUpdate();
        ps.close();
        out.print("ok");
    } else if ("modificar".equals(accion)) {
        String sql = "UPDATE clientes SET nombre=?, documento=?, email=?, telefono=?, direccion=? WHERE id=?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, nombre);
        ps.setString(2, documento);
        ps.setString(3, email);
        ps.setString(4, telefono);
        ps.setString(5, direccion);
        ps.setInt(6, Integer.parseInt(id));
        ps.executeUpdate();
        ps.close();
        out.print("ok");
    } else {
        out.print("error: acción no reconocida");
    }
}


private void eliminarCliente(JspWriter out, Connection conn, String id) throws Exception {
    String sql = "DELETE FROM clientes WHERE id=?";
    PreparedStatement ps = conn.prepareStatement(sql);
    ps.setInt(1, Integer.parseInt(id));
    int rows = ps.executeUpdate();
    ps.close();
    if (rows > 0) {
        out.print("ok");
    } else {
        out.print("error: no encontrado");
    }
}


// Función para evitar problemas con caracteres especiales en HTML
private String safeTexto(String texto) {
    if (texto == null) return "";
    return texto.replaceAll("<", "&lt;").replaceAll(">", "&gt;");
}

private String escapeJS(String texto) {
    if (texto == null) return "";
    return texto.replace("'", "\\'").replace("\"", "\\\"");
}

%>