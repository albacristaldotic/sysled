<%@ page import="java.sql.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ include file="conexion.jsp" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
String username = request.getParameter("username");
String password = request.getParameter("password");

// Verificar si es una solicitud de registro
String campo = request.getParameter("campo");
if ("guardar".equals(campo)) {
    // Procesar registro de usuario
    String rol = request.getParameter("rol");
    String confirmPassword = request.getParameter("confirm_password");
    
    if (username == null || password == null || rol == null || confirmPassword == null) {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Por favor, complete todos los campos del registro", "UTF-8"));
        return;
    }
    
    username = username.trim();
    password = password.trim();
    rol = rol.trim();
    confirmPassword = confirmPassword.trim();
    
    // Validaciones de registro
    if (username.isEmpty() || password.isEmpty() || rol.isEmpty() || confirmPassword.isEmpty()) {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Por favor, complete todos los campos del registro", "UTF-8"));
        return;
    }
    
    if (!password.equals(confirmPassword)) {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Las contraseñas no coinciden", "UTF-8"));
        return;
    }
    
    if (password.length() < 6) {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("La contraseña debe tener al menos 6 caracteres", "UTF-8"));
        return;
    }
    
    if (!username.matches("^[a-zA-Z0-9_]{4,50}$")) {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Nombre de usuario inválido. Solo letras, números y guiones bajos (4-50 caracteres)", "UTF-8"));
        return;
    }
    
    PreparedStatement psCheck = null;
    PreparedStatement psInsert = null;
    ResultSet rs = null;
    
    try {
        // Verificar si el usuario ya existe
        String checkSql = "SELECT id FROM usuarios WHERE LOWER(username) = LOWER(?)";
        psCheck = conn.prepareStatement(checkSql);
        psCheck.setString(1, username);
        rs = psCheck.executeQuery();
        
        if (rs.next()) {
            response.sendRedirect("login.jsp?error=" + URLEncoder.encode("El nombre de usuario ya está registrado", "UTF-8"));
            return;
        }
        
        // Insertar nuevo usuario - SIN personal_id (será NULL)
        String insertSql = "INSERT INTO usuarios (username, password, rol) VALUES (?, ?, ?)";
        psInsert = conn.prepareStatement(insertSql);
        psInsert.setString(1, username);
        psInsert.setString(2, password);
        psInsert.setString(3, rol);
        
        int result = psInsert.executeUpdate();
        
        if (result > 0) {
            response.sendRedirect("login.jsp?success=" + URLEncoder.encode("Usuario registrado correctamente. Ahora puede iniciar sesión", "UTF-8"));
        } else {
            response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Error al registrar el usuario", "UTF-8"));
        }
        
    } catch (SQLException e) {
        e.printStackTrace();
        if (e.getSQLState().equals("23505")) { // Violación de unique constraint
            response.sendRedirect("login.jsp?error=" + URLEncoder.encode("El nombre de usuario ya está registrado", "UTF-8"));
        } else {
            response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Error en la base de datos: " + e.getMessage(), "UTF-8"));
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Error en el sistema: " + e.getMessage(), "UTF-8"));
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ex) {}
        try { if (psCheck != null) psCheck.close(); } catch (Exception ex) {}
        try { if (psInsert != null) psInsert.close(); } catch (Exception ex) {}
    }
    return;
}

// PROCESO DE LOGIN
if (username == null || password == null) {
    response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Por favor, complete todos los campos", "UTF-8"));
    return;
}

username = username.trim();
password = password.trim();

if (username.isEmpty() || password.isEmpty()) {
    response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Por favor, complete todos los campos", "UTF-8"));
    return;
}

PreparedStatement ps = null;
ResultSet rs = null;

try {
    // Consulta corregida para tu estructura de tabla
    String sql = "SELECT id, username, password, rol, personal_id FROM usuarios WHERE LOWER(username) = LOWER(?) LIMIT 1";
    ps = conn.prepareStatement(sql);
    ps.setString(1, username);
    rs = ps.executeQuery();

    if (rs.next()) {
        String dbPass = rs.getString("password");
        String dbUser = rs.getString("username");
        String dbRol  = rs.getString("rol");
        int idUsuarioBD = rs.getInt("id");
        Integer personalId = rs.getObject("personal_id") != null ? rs.getInt("personal_id") : null;

        if (password.equals(dbPass)) {
            // Guardar todos los atributos necesarios en sesión
            session.setAttribute("user_id", idUsuarioBD);
            session.setAttribute("user_name", dbUser);
            session.setAttribute("user_role", dbRol);
            session.setAttribute("personal_id", personalId);
            // Como no hay "nombre" en la tabla, usamos el username
            session.setAttribute("nombre", dbUser);
            session.setMaxInactiveInterval(30*60); // 30 minutos
            
            response.sendRedirect("dashboard.jsp");
        } else {
            response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Contraseña incorrecta", "UTF-8"));
        }
    } else {
        response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Usuario no encontrado", "UTF-8"));
    }

} catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("login.jsp?error=" + URLEncoder.encode("Error en el sistema: " + e.getMessage(), "UTF-8"));
} finally {
    try { if (rs != null) rs.close(); } catch (Exception ex) {}
    try { if (ps != null) ps.close(); } catch (Exception ex) {}
}
%>