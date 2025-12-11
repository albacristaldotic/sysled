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
    String sql = "SELECT u.id, u.username, u.rol, u.personal_id, p.nombre || ' ' || p.apellido as personal_nombre " +
                 "FROM usuarios u " +
                 "LEFT JOIN personales p ON u.personal_id = p.id " +
                 "ORDER BY u.id";
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery(sql);

    while (rs.next()) {
        int id = rs.getInt("id");
        String username = escapeHtml(rs.getString("username"));
        String rol = escapeHtml(rs.getString("rol"));
        int personalId = rs.getInt("personal_id");
        String personalNombre = rs.getString("personal_nombre");

        out.println("<tr>");
        out.println("<td>" + id + "</td>");
        out.println("<td>" + username + "</td>");
        out.println("<td>" + (rol.equals("admin") ? "Administrador" : "Usuario") + "</td>");
        out.println("<td>");
        if (personalNombre != null && !personalNombre.trim().isEmpty()) {
            out.println("<span class='badge bg-info badge-personal'>" + personalNombre + "</span>");
        } else {
            out.println("<span class='badge bg-secondary badge-personal'>Sin asociar</span>");
        }
        out.println("</td>");
        out.println("<td>");
        // Botones en grupo igual que en personales
        out.println("<div class='btn-group btn-group-sm' role='group'>");
        out.println("<button class='btn btn-outline-primary btn-action'");
        out.println("onclick=\"editarUsuario(" + id + ", '" + username + "', '" + rol + "', " + personalId + ")\"");
        out.println("title='Editar'>");
        out.println("<i class='fas fa-edit'></i>");
        out.println("</button>");
        
        out.println("<button class='btn btn-outline-info btn-action'");
        out.println("onclick=\"imprimirUsuario(" + id + ")\"");
        out.println("title='Imprimir Reporte'>");
        out.println("<i class='fas fa-print'></i>");
        out.println("</button>");
        
        out.println("<button class='btn btn-outline-danger btn-action'");
        out.println("onclick=\"eliminarUsuario(" + id + ")\"");
        out.println("title='Eliminar'>");
        out.println("<i class='fas fa-trash'></i>");
        out.println("</button>");
        out.println("</div>");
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
    String personalId = request.getParameter("personal_id");

    // Escapamos los valores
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

        // Verificar si el personal ya está asociado a otro usuario
        if (personalId != null && !personalId.isEmpty() && !personalId.equals("0")) {
            String sqlVerificarPersonal = "SELECT id FROM usuarios WHERE personal_id = ? AND id != ?";
            PreparedStatement pstmtVerificarPersonal = conn.prepareStatement(sqlVerificarPersonal);
            pstmtVerificarPersonal.setInt(1, Integer.parseInt(personalId));
            pstmtVerificarPersonal.setInt(2, id == null || id.isEmpty() ? 0 : Integer.parseInt(id));
            ResultSet rsVerificarPersonal = pstmtVerificarPersonal.executeQuery();
            
            if (rsVerificarPersonal.next()) {
                out.print("personal_ya_asociado");
                return;
            }
            rsVerificarPersonal.close();
            pstmtVerificarPersonal.close();
        }

        // Insertar o actualizar
        String sql;
        PreparedStatement pstmt;

        if (accion.equals("guardar")) {
            sql = "INSERT INTO usuarios (username, password, rol, personal_id) VALUES (?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            pstmt.setString(3, rol);
            if (personalId != null && !personalId.isEmpty() && !personalId.equals("0")) {
                pstmt.setInt(4, Integer.parseInt(personalId));
            } else {
                pstmt.setNull(4, java.sql.Types.INTEGER);
            }
        } else {
            if (password != null && !password.isEmpty()) {
                sql = "UPDATE usuarios SET username = ?, password = ?, rol = ?, personal_id = ? WHERE id = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, username);
                pstmt.setString(2, password);
                pstmt.setString(3, rol);
                if (personalId != null && !personalId.isEmpty() && !personalId.equals("0")) {
                    pstmt.setInt(4, Integer.parseInt(personalId));
                } else {
                    pstmt.setNull(4, java.sql.Types.INTEGER);
                }
                pstmt.setInt(5, Integer.parseInt(id));
            } else {
                sql = "UPDATE usuarios SET username = ?, rol = ?, personal_id = ? WHERE id = ?";
                pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, username);
                pstmt.setString(2, rol);
                if (personalId != null && !personalId.isEmpty() && !personalId.equals("0")) {
                    pstmt.setInt(3, Integer.parseInt(personalId));
                } else {
                    pstmt.setNull(3, java.sql.Types.INTEGER);
                }
                pstmt.setInt(4, Integer.parseInt(id));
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

// Método para cargar los personales en el select
private void cargarPersonales(JspWriter out, Connection conn) throws Exception {
    String sql = "SELECT id, nombre, apellido, ci FROM personales ORDER BY nombre, apellido";
    Statement stmt = conn.createStatement();
    ResultSet rs = stmt.executeQuery(sql);
    
    while (rs.next()) {
        int id = rs.getInt("id");
        String nombre = escapeHtml(rs.getString("nombre"));
        String apellido = escapeHtml(rs.getString("apellido"));
        String ci = escapeHtml(rs.getString("ci"));
        
        out.println("<option value=\"" + id + "\">" + nombre + " " + apellido + " - CI: " + ci + "</option>");
    }
    
    rs.close();
    stmt.close();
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
    } else if (campo.equals("cargar_personales")) {
        cargarPersonales(out, conn);
    }

} catch (Exception e) {
    out.print("error: " + e.getMessage());
} finally {
    if (conn != null) {
        try { conn.close(); } catch (SQLException e) { /* ignored */ }
    }
}
%>