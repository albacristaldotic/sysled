<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%!
private String escapeHtml(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
}

private void listarUsuarios(JspWriter out, Connection conn) throws Exception {
    String sql = "SELECT id, username, rol FROM usuarios ORDER BY id";
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery(sql);

    while (rs.next()) {
        int id = rs.getInt("id");
        String username = escapeHtml(rs.getString("username"));
        String rol = escapeHtml(rs.getString("rol"));

        out.println("<tr>");
        out.println("<td>" + id + "</td>");
        out.println("<td>" + username + "</td>");
        out.println("<td>" + (rol.equals("admin") ? "Administrador" : "Usuario") + "</td>");
        out.println("<td>");
        out.println("<button class='btn btn-sm btn-warning btn-action btn-edit' onclick=\"editarUsuario(" + 
                   id + ", '" + username + "', '" + rol + "')\">");
        out.println("<i class='fas fa-edit'></i> Editar</button>");
        out.println("<button class='btn btn-sm btn-danger btn-action btn-delete' onclick=\"eliminarUsuario(" + id + ")\">");
        out.println("<i class='fas fa-trash-alt'></i> Eliminar</button>");
        out.println("<button class='btn btn-sm btn-primary btn-action btn-print' onclick=\"imprimirUsuario(" + id + ")\">");
        out.println("<i class='fas fa-print'></i> Reporte</button>");
        out.println("</td>");
        out.println("</tr>");
    }

    rs.close();
    stmt.close();
}

private void guardarUsuario(JspWriter out, Connection conn, ServletRequest request, String accion) throws Exception {
    String id = request.getParameter("id");
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String rol = request.getParameter("rol");

    // Escapamos username y rol para prevenir inyección o problemas HTML (por si los usamos en salida)
    username = escapeHtml(username);
    rol = escapeHtml(rol);

    try {
        // Verificar si el username ya existe (excepto para el usuario actual)
        String sqlVerificar = "SELECT id FROM usuarios WHERE username = ? AND id != ?";
        PreparedStatement pstmtVerificar = conn.prepareStatement(sqlVerificar);
        pstmtVerificar.setString(1, username);
        pstmtVerificar.setInt(2, id == null || id.isEmpty() ? 0 : Integer.parseInt(id));
        ResultSet rsVerificar = pstmtVerificar.executeQuery();

        if (rsVerificar.next()) {
            out.print("username_duplicado");
            return;
        }
        rsVerificar.close();
        pstmtVerificar.close();

        // Insertar o actualizar
        String sql;
        PreparedStatement pstmt;

        if (accion.equals("guardar")) {
            sql = "INSERT INTO usuarios (username, password, rol) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            pstmt.setString(3, rol);
        } else {
            if (password != null && !password.isEmpty()) {
                sql = "UPDATE usuarios SET username = ?, password = ?, rol = ? WHERE id = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, username);
                pstmt.setString(2, password);
                pstmt.setString(3, rol);
                pstmt.setInt(4, Integer.parseInt(id));
            } else {
                sql = "UPDATE usuarios SET username = ?, rol = ? WHERE id = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, username);
                pstmt.setString(2, rol);
                pstmt.setInt(3, Integer.parseInt(id));
            }
        }

        pstmt.executeUpdate();
        pstmt.close();

        out.print("ok");
    } catch (Exception e) {
        out.print("error: " + e.getMessage());
    }
}

private void eliminarUsuario(JspWriter out, Connection conn, String id) throws Exception {
    if (id != null && !id.isEmpty()) {
        try {
            String sql = "DELETE FROM usuarios WHERE id = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, Integer.parseInt(id));
            pstmt.executeUpdate();
            pstmt.close();

            out.print("ok");
        } catch (Exception e) {
            out.print("error: " + e.getMessage());
        }
    }
}
%>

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

    if (campo == null) {
        campo = "";
    }

    if (campo.equals("listar")) {
        listarUsuarios(out, conn);
    } else if (campo.equals("guardar") || campo.equals("modificar")) {
        guardarUsuario(out, conn, request, campo);
    } else if (campo.equals("eliminar")) {
        eliminarUsuario(out, conn, request.getParameter("id"));
    }

} catch (Exception e) {
    out.print("error: " + e.getMessage());
} finally {
    if (conn != null) {
        try { conn.close(); } catch (SQLException e) { /* ignored */ }
    }
}
%>