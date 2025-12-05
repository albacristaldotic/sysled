<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="conexion.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Registrar Nueva Caja</title>
    <style>
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input, textarea, select { 
            width: 100%; 
            padding: 8px; 
            border: 1px solid #ddd; 
            border-radius: 4px; 
            box-sizing: border-box;
        }
        .btn { 
            padding: 10px 20px; 
            border: none; 
            border-radius: 4px; 
            cursor: pointer; 
            margin-right: 10px;
        }
        .btn-primary { background-color: #007bff; color: white; }
        .btn-secondary { background-color: #6c757d; color: white; }
        .message { padding: 10px; margin: 10px 0; border-radius: 4px; }
        .success { background-color: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .error { background-color: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Registrar Nueva Caja</h1>
        
        <%
        String mensaje = "";
        String tipoMensaje = "";
        
        // Procesar el formulario si se envió
        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String nombre = request.getParameter("nombre");
            String saldoInicial = request.getParameter("saldo_inicial");
            String observaciones = request.getParameter("observaciones");
            
            try {
                if (conn != null && !conn.isClosed()) {
                    String sql = "INSERT INTO cajas (nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, observaciones, created_at, updated_at) " +
                                "VALUES (?, 'cerrada', ?, ?, 0.00, 1, ?, NOW(), NOW())";
                    
                    PreparedStatement stmt = conn.prepareStatement(sql);
                    stmt.setString(1, nombre);
                    stmt.setBigDecimal(2, new java.math.BigDecimal(saldoInicial));
                    stmt.setBigDecimal(3, new java.math.BigDecimal(saldoInicial));
                    stmt.setString(4, observaciones);
                    
                    int filas = stmt.executeUpdate();
                    stmt.close();
                    
                    if (filas > 0) {
                        mensaje = "¡Caja registrada exitosamente!";
                        tipoMensaje = "success";
                    } else {
                        mensaje = "Error al registrar la caja";
                        tipoMensaje = "error";
                    }
                } else {
                    mensaje = "No hay conexión a la base de datos";
                    tipoMensaje = "error";
                }
            } catch (Exception e) {
                mensaje = "Error: " + e.getMessage();
                tipoMensaje = "error";
                e.printStackTrace();
            }
        }
        %>
        
        <% if (!mensaje.isEmpty()) { %>
            <div class="message <%= tipoMensaje %>">
                <%= mensaje %>
            </div>
        <% } %>
        
        <form method="POST" action="">
            <div class="form-group">
                <label for="nombre">Nombre de la Caja:</label>
                <input type="text" id="nombre" name="nombre" required 
                       placeholder="Ej: Caja Principal, Caja Ventas, etc.">
            </div>
            
            <div class="form-group">
                <label for="saldo_inicial">Saldo Inicial:</label>
                <input type="number" id="saldo_inicial" name="saldo_inicial" 
                       step="0.01" min="0" value="0.00" required>
            </div>
            
            <div class="form-group">
                <label for="observaciones">Observaciones:</label>
                <textarea id="observaciones" name="observaciones" rows="3" 
                         placeholder="Descripción o notas sobre esta caja"></textarea>
            </div>
            
            <div class="form-group">
                <button type="submit" class="btn btn-primary">Registrar Caja</button>
                <a href="caja" class="btn btn-secondary">Volver a Cajas</a>
            </div>
        </form>
        
        <hr>
        
        <h3>Cajas Existentes</h3>
        <%
        try {
            if (conn != null && !conn.isClosed()) {
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery("SELECT id, nombre, estado FROM cajas ORDER BY id");
                
                out.println("<ul>");
                while (rs.next()) {
                    out.println("<li>ID: " + rs.getLong("id") + " - " + 
                               rs.getString("nombre") + " (" + 
                               rs.getString("estado") + ")</li>");
                }
                out.println("</ul>");
                
                rs.close();
                stmt.close();
            }
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error al cargar cajas: " + e.getMessage() + "</p>");
        }
        %>
    </div>
</body>
</html>