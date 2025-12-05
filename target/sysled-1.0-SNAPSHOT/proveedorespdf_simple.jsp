<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    // Verificar sesión
    String nombreUsuario = (String) session.getAttribute("nombre");
    if (nombreUsuario == null) {
        nombreUsuario = "Sistema";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Reporte General de Proveedores - CASA LED</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            margin: 20px; 
            background: white;
        }
        .header { 
            text-align: center; 
            border-bottom: 2px solid #134A8B; 
            padding-bottom: 10px;
            margin-bottom: 20px;
        }
        .title { 
            color: #134A8B; 
            font-size: 24px; 
            font-weight: bold;
        }
        .subtitle { 
            color: #666; 
            font-size: 16px;
        }
        .report-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin: 15px 0;
            border-left: 4px solid #134A8B;
        }
        .table { 
            width: 100%; 
            border-collapse: collapse; 
            margin: 20px 0;
            font-size: 12px;
        }
        .table th, .table td { 
            border: 1px solid #ddd; 
            padding: 8px; 
            text-align: left;
        }
        .table th { 
            background: #134A8B; 
            color: white; 
            font-weight: bold;
        }
        .table tr:nth-child(even) { 
            background-color: #f8f9fa;
        }
        .table tr:hover {
            background-color: #e8f4fd;
        }
        .total-registros {
            background: #134A8B;
            color: white;
            padding: 10px;
            border-radius: 5px;
            font-weight: bold;
            text-align: center;
            margin: 15px 0;
        }
        .footer { 
            margin-top: 30px; 
            text-align: center; 
            color: #666; 
            font-size: 11px;
            border-top: 1px solid #ddd;
            padding-top: 10px;
        }
        .no-print { 
            text-align: center; 
            margin-top: 20px; 
        }
        .btn { 
            padding: 10px 20px; 
            border: none; 
            border-radius: 5px; 
            cursor: pointer;
            margin: 0 5px;
        }
        .btn-print { background: #134A8B; color: white; }
        .btn-close { background: #6c757d; color: white; }
        @media print {
            body { margin: 0; font-size: 12px; }
            .no-print { display: none; }
            .table { font-size: 10px; }
            .table th, .table td { padding: 6px; }
        }
    </style>
</head>
<body>
    <%
        Connection conn = null;
        int totalProveedores = 0;
        
        try {
            // CONEXIÓN DIRECTA
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(url, user, password);

            // Obtener total de proveedores
            Statement stmtCount = conn.createStatement();
            ResultSet rsCount = stmtCount.executeQuery("SELECT COUNT(*) as total FROM proveedores");
            if (rsCount.next()) {
                totalProveedores = rsCount.getInt("total");
            }
            rsCount.close();
            stmtCount.close();

            // Obtener todos los proveedores
            String sql = "SELECT * FROM proveedores ORDER BY nombre";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            ResultSet rs = pstmt.executeQuery();
    %>
    <div class="header">
        <div class="title">CASA LED</div>
        <div class="subtitle">Reporte General de Proveedores</div>
    </div>

    <div class="report-info">
        <strong>Fecha de generación:</strong> <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()) %><br>
        <strong>Usuario:</strong> <%= nombreUsuario %><br>
        <strong>Tipo de reporte:</strong> Listado completo de proveedores
    </div>

    <div class="total-registros">
        📊 Total de Proveedores Registrados: <%= totalProveedores %>
    </div>

    <div class="table-responsive">
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nombre</th>
                    <th>RUC</th>
                    <th>Rubro</th>
                    <th>Teléfono</th>
                    <th>Email</th>
                    <th>Dirección</th>
                </tr>
            </thead>
            <tbody>
                <%
                while (rs.next()) {
                    String rucRaw = rs.getString("ruc");
                    String rucFormateado = rucRaw != null && rucRaw.length() > 1
                            ? rucRaw.substring(0, rucRaw.length() - 1) + "-" + rucRaw.substring(rucRaw.length() - 1)
                            : rucRaw;
                %>
                <tr>
                    <td><strong>#<%= rs.getInt("id") %></strong></td>
                    <td><%= rs.getString("nombre") %></td>
                    <td><%= rucFormateado %></td>
                    <td><%= rs.getString("rubro") != null ? rs.getString("rubro") : "<span style='color:#666;'>N/A</span>" %></td>
                    <td><%= rs.getString("telefono") != null ? rs.getString("telefono") : "<span style='color:#666;'>N/A</span>" %></td>
                    <td><%= rs.getString("email") != null ? rs.getString("email") : "<span style='color:#666;'>N/A</span>" %></td>
                    <td><%= rs.getString("direccion") != null ? rs.getString("direccion") : "<span style='color:#666;'>N/A</span>" %></td>
                </tr>
                <%
                }
                %>
            </tbody>
        </table>
    </div>

    <div class="footer">
        Sistema de Gestión CASA LED | 
        Generado el: <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()) %> | 
        Página 1 de 1
    </div>

    <div class="no-print">
        <button class="btn btn-print" onclick="window.print()">🖨️ Imprimir Reporte</button>
        <button class="btn btn-close" onclick="window.close()">❌ Cerrar</button>
    </div>
    <%
            rs.close();
            pstmt.close();
        } catch (Exception e) {
    %>
    <div style="text-align: center; color: red; font-size: 18px; margin-top: 50px;">
        ❌ Error al generar reporte: <%= e.getMessage() %>
    </div>
    <%
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { }
            }
        }
    %>

    <script>
        // Auto-imprimir al cargar
        window.onload = function() { 
            window.print(); 
        }
    </script>
</body>
</html>