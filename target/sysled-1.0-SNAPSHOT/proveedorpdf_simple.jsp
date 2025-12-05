<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect("proveedores.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Ficha de Proveedor - CASA LED</title>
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
        .table { 
            width: 100%; 
            border-collapse: collapse; 
            margin: 20px 0;
        }
        .table th, .table td { 
            border: 1px solid #ddd; 
            padding: 12px; 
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
        .info-label { 
            font-weight: bold; 
            color: #134A8B; 
            width: 30%;
        }
        .footer { 
            margin-top: 30px; 
            text-align: center; 
            color: #666; 
            font-size: 12px;
            border-top: 1px solid #ddd;
            padding-top: 10px;
        }
        .contact-info { 
            background-color: #e8f4fd; 
            padding: 15px; 
            border-radius: 5px; 
            margin: 15px 0;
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
            body { margin: 0; }
            .no-print { display: none; }
        }
    </style>
</head>
<body>
    <%
        Connection conn = null;
        try {
            // CONEXIÓN DIRECTA
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String user = "postgres";
            String password = "123";
            
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(url, user, password);

            String sql = "SELECT * FROM proveedores WHERE id = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, Integer.parseInt(idParam));
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                String rucRaw = rs.getString("ruc");
                String rucFormateado = rucRaw != null && rucRaw.length() > 1
                        ? rucRaw.substring(0, rucRaw.length() - 1) + "-" + rucRaw.substring(rucRaw.length() - 1)
                        : rucRaw;
    %>
    <div class="header">
        <div class="title">CASA LED</div>
        <div class="subtitle">Ficha Técnica de Proveedor</div>
    </div>

    <table class="table">
        <tr>
            <td class="info-label">ID:</td>
            <td><strong>#<%= rs.getInt("id") %></strong></td>
        </tr>
        <tr>
            <td class="info-label">Nombre:</td>
            <td><%= rs.getString("nombre") %></td>
        </tr>
        <tr>
            <td class="info-label">RUC:</td>
            <td><strong><%= rucFormateado %></strong></td>
        </tr>
        <tr>
            <td class="info-label">Rubro:</td>
            <td><%= rs.getString("rubro") != null ? rs.getString("rubro") : "No especificado" %></td>
        </tr>
    </table>

    <div class="contact-info">
        <h4 style="color: #134A8B; margin-bottom: 15px;">📞 Información de Contacto</h4>
        <table class="table" style="background: white;">
            <tr>
                <td class="info-label">Teléfono:</td>
                <td>
                    <% if (rs.getString("telefono") != null && !rs.getString("telefono").trim().isEmpty()) { %>
                        📞 <%= rs.getString("telefono") %>
                    <% } else { %>
                        <span class="text-muted">No especificado</span>
                    <% } %>
                </td>
            </tr>
            <tr>
                <td class="info-label">Email:</td>
                <td>
                    <% if (rs.getString("email") != null && !rs.getString("email").trim().isEmpty()) { %>
                        ✉️ <%= rs.getString("email") %>
                    <% } else { %>
                        <span class="text-muted">No especificado</span>
                    <% } %>
                </td>
            </tr>
            <tr>
                <td class="info-label">Dirección:</td>
                <td>
                    <% if (rs.getString("direccion") != null && !rs.getString("direccion").trim().isEmpty()) { %>
                        📍 <%= rs.getString("direccion") %>
                    <% } else { %>
                        <span class="text-muted">No especificada</span>
                    <% } %>
                </td>
            </tr>
        </table>
    </div>

    <div class="footer">
        Generado el: <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()) %> | 
        Usuario: <%= session.getAttribute("nombre") != null ? session.getAttribute("nombre") : "Sistema" %>
    </div>

    <div class="no-print">
        <button class="btn btn-print" onclick="window.print()">🖨️ Imprimir</button>
        <button class="btn btn-close" onclick="window.close()">❌ Cerrar</button>
    </div>
    <%
            } else {
    %>
    <div style="text-align: center; color: red; font-size: 18px; margin-top: 50px;">
        ❌ Proveedor no encontrado
    </div>
    <%
            }
            rs.close();
            pstmt.close();
        } catch (Exception e) {
    %>
    <div style="text-align: center; color: red; font-size: 18px; margin-top: 50px;">
        ❌ Error: <%= e.getMessage() %>
    </div>
    <%
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { }
            }
        }
    %>

    <script>
        // Auto-imprimir al cargar (opcional - descomenta si quieres)
        // window.onload = function() { 
        //     window.print(); 
        // }
    </script>
</body>
</html>