<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ include file="conexion.jsp" %>
<%
    String mensaje = "";
    try {
        if (conn != null) {
            // Insertar cajas de prueba
            String[] inserts = {
                "INSERT INTO cajas (nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, observaciones, created_at, updated_at) VALUES ('Caja Principal', 'cerrada', 1000.00, 1000.00, 0.00, 1, 'Caja principal del sistema', NOW(), NOW())",
                "INSERT INTO cajas (nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, observaciones, created_at, updated_at) VALUES ('Caja Ventas', 'cerrada', 500.00, 500.00, 0.00, 1, 'Para ventas generales', NOW(), NOW())",
                "INSERT INTO cajas (nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, observaciones, created_at, updated_at) VALUES ('Caja Emergencia', 'cerrada', 2000.00, 2000.00, 0.00, 1, 'Caja de emergencia', NOW(), NOW())"
            };
            
            int cajasInsertadas = 0;
            for (String sql : inserts) {
                PreparedStatement stmt = conn.prepareStatement(sql);
                if (stmt.executeUpdate() > 0) {
                    cajasInsertadas++;
                }
                stmt.close();
            }
            
            mensaje = "Se insertaron " + cajasInsertadas + " cajas de prueba correctamente";
        }
    } catch (Exception e) {
        mensaje = "Error: " + e.getMessage();
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Insertar Datos de Prueba</title>
</head>
<body>
    <h1>Datos de Prueba</h1>
    <p><%= mensaje %></p>
    <a href="caja">Ver Cajas</a> | 
    <a href="registrarCaja.jsp">Registrar Caja Manual</a>
</body>
</html>