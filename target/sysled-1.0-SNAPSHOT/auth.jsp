<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
// Obtener parámetros del formulario
String username = request.getParameter("username");
String password = request.getParameter("password");

// Debug: imprimir valores recibidos
System.out.println("DEBUG - Usuario recibido: '" + username + "'");
System.out.println("DEBUG - Password recibido: '" + password + "'");

// Validar que no estén vacíos
if (username == null || username.trim().isEmpty() || 
    password == null || password.trim().isEmpty()) {
    System.out.println("DEBUG - Campos vacíos");
    response.sendRedirect("login.jsp?error=empty");
    return;
}

Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

try {
    // Obtener conexión de la aplicación
    conn = (Connection) application.getAttribute("conn");
    
    if (conn == null || conn.isClosed()) {
        // Si no hay conexión, crear una nueva
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String dbPassword = "123";
        
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, dbPassword);
        application.setAttribute("conn", conn);
        System.out.println("DEBUG - Nueva conexión creada");
    } else {
        System.out.println("DEBUG - Conexión reutilizada");
    }
    
    // Consulta CORREGIDA con los nombres exactos de tus columnas
    String sql = "SELECT id, username, password, rol, personal_id FROM usuarios WHERE username = ? AND password = ?";
    System.out.println("DEBUG - Ejecutando query: " + sql);
    System.out.println("DEBUG - Parámetros: username=" + username + ", password=" + password);
    
    pstmt = conn.prepareStatement(sql);
    pstmt.setString(1, username);
    pstmt.setString(2, password);
    
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        // Login exitoso
        String dbUsername = rs.getString("username");
        String dbPassword = rs.getString("password");
        String dbRol = rs.getString("rol");
        int dbId = rs.getInt("id");
        String dbPersonalId = rs.getString("personal_id");
        
        System.out.println("DEBUG - Login exitoso:");
        System.out.println("DEBUG - ID: " + dbId);
        System.out.println("DEBUG - Usuario DB: '" + dbUsername + "'");
        System.out.println("DEBUG - Password DB: '" + dbPassword + "'");
        System.out.println("DEBUG - Rol: '" + dbRol + "'");
        System.out.println("DEBUG - Personal ID: '" + dbPersonalId + "'");
        
        // Guardar datos en sesión
        session.setAttribute("user", dbUsername);
        session.setAttribute("user_id", dbId);
        session.setAttribute("user_role", dbRol);
        session.setAttribute("personal_id", dbPersonalId);
        
        // Redirigir al dashboard
        response.sendRedirect("dashboard.jsp");
        
    } else {
        System.out.println("DEBUG - Credenciales incorrectas o usuario no encontrado");
        
        // Para debugging adicional, verificar si al menos el usuario existe
        try {
            PreparedStatement debugStmt = conn.prepareStatement("SELECT username, password FROM usuarios WHERE username = ?");
            debugStmt.setString(1, username);
            ResultSet debugRs = debugStmt.executeQuery();
            
            if (debugRs.next()) {
                String dbUser = debugRs.getString("username");
                String dbPass = debugRs.getString("password");
                System.out.println("DEBUG - Usuario existe: '" + dbUser + "'");
                System.out.println("DEBUG - Password en DB: '" + dbPass + "'");
                System.out.println("DEBUG - Password ingresado: '" + password + "'");
                System.out.println("DEBUG - Coinciden: " + password.equals(dbPass));
            } else {
                System.out.println("DEBUG - Usuario NO existe en la base de datos");
            }
            
            debugRs.close();
            debugStmt.close();
            
        } catch (Exception e) {
            System.out.println("DEBUG - Error en consulta de debug: " + e.getMessage());
        }
        
        response.sendRedirect("login.jsp?error=invalid");
    }
    
} catch (Exception e) {
    System.out.println("DEBUG - Error general: " + e.getMessage());
    e.printStackTrace();
    response.sendRedirect("login.jsp?error=invalid");
} finally {
    // Cerrar recursos
    try { if (rs != null) rs.close(); } catch (SQLException e) {
        System.out.println("DEBUG - Error cerrando ResultSet: " + e.getMessage());
    }
    try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {
        System.out.println("DEBUG - Error cerrando PreparedStatement: " + e.getMessage());
    }
    // No cerramos conn porque la reutilizamos
}
%>