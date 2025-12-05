<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect("productos.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Ficha de Producto - CASA LED</title>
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
        .stock-critico { color: #dc3545; font-weight: bold; }
        .stock-bajo { color: #fd7e14; font-weight: bold; }
        .stock-normal { color: #28a745; font-weight: bold; }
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

            String sql = "SELECT p.*, c.nombre as categoria_nombre FROM productos p LEFT JOIN categorias c ON p.categoria_id = c.id WHERE p.id = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, Integer.parseInt(idParam));
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                int stock = rs.getInt("cantidad");
                String stockClass = "stock-normal";
                if (stock == 0) stockClass = "stock-critico";
                else if (stock <= 5) stockClass = "stock-critico";
                else if (stock <= 15) stockClass = "stock-bajo";
    %>
    <div class="header">
        <div class="title">CASA LED</div>
        <div class="subtitle">Ficha Técnica de Producto</div>
    </div>

    <table class="table">
        <tr>
            <td class="info-label">ID:</td>
            <td><%= rs.getInt("id") %></td>
        </tr>
        <tr>
            <td class="info-label">Nombre:</td>
            <td><%= rs.getString("nombre") %></td>
        </tr>
        <tr>
            <td class="info-label">Código:</td>
            <td><%= rs.getString("codigo") %></td>
        </tr>
        <tr>
            <td class="info-label">Descripción:</td>
            <td><%= rs.getString("descripcion") != null ? rs.getString("descripcion") : "No especificada" %></td>
        </tr>
        <tr>
            <td class="info-label">Precio:</td>
            <td><strong>Gs. <%= String.format("%,.0f", rs.getDouble("precio")) %></strong></td>
        </tr>
        <tr>
            <td class="info-label">Stock:</td>
            <td class="<%= stockClass %>"><%= stock %> unidades</td>
        </tr>
        <tr>
            <td class="info-label">Categoría:</td>
            <td><%= rs.getString("categoria_nombre") != null ? rs.getString("categoria_nombre") : "Sin categoría" %></td>
        </tr>
        <tr>
            <td class="info-label">Estado:</td>
            <td class="<%= stockClass %>">
                <% 
                    if (stock == 0) out.print("AGOTADO");
                    else if (stock <= 5) out.print("STOCK CRÍTICO");
                    else if (stock <= 15) out.print("STOCK BAJO");
                    else out.print("STOCK NORMAL");
                %>
            </td>
        </tr>
    </table>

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
        ❌ Producto no encontrado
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