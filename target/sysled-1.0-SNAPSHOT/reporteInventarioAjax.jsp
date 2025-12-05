<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        String sql = "SELECT " +
                    "p.id, " +
                    "p.codigo, " +
                    "p.nombre AS producto, " +
                    "c.nombre AS categoria, " +
                    "COALESCE(i.stock_actual, 0) AS stock, " +
                    "p.precio, " +
                    "p.preciocompra, " +
                    "i.fecha_ultima_entrada, " +
                    "i.fecha_ultima_salida " +
                    "FROM productos p " +
                    "LEFT JOIN inventario i ON p.id = i.id_producto " +
                    "LEFT JOIN categorias c ON p.categoria_id = c.id " +
                    "WHERE p.activo = true " +
                    "ORDER BY p.nombre ASC";
        
        ps = conn.prepareStatement(sql);
        rs = ps.executeQuery();
        
        boolean hasData = false;
        
        while (rs.next()) {
            hasData = true;
            int id = rs.getInt("id");
            String codigo = rs.getString("codigo");
            String nombreProducto = rs.getString("producto");
            String nombreCategoria = rs.getString("categoria");
            int stock = rs.getInt("stock");
            double precio = rs.getDouble("precio");
            double precioCompra = rs.getDouble("preciocompra");
            Timestamp fechaEntrada = rs.getTimestamp("fecha_ultima_entrada");
            Timestamp fechaSalida = rs.getTimestamp("fecha_ultima_salida");
            
            // Determinar clase para el stock
            String stockClass = "";
            if (stock == 0) {
                stockClass = "stock-critico";
            } else if (stock < 5) {
                stockClass = "stock-critico";
            } else if (stock < 10) {
                stockClass = "stock-bajo";
            } else {
                stockClass = "stock-normal";
            }
            
            // Formatear fechas
            String fechaEntradaStr = fechaEntrada != null ? 
                new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(fechaEntrada) : "Nunca";
            String fechaSalidaStr = fechaSalida != null ? 
                new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(fechaSalida) : "Nunca";
%>
<tr>
    <td><strong><%= codigo %></strong></td>
    <td><%= nombreProducto %></td>
    <td><%= nombreCategoria != null ? nombreCategoria : "Sin categoría" %></td>
    <td class="text-center fw-bold <%= stockClass %>">
        <%= stock %>
    </td>
    <td class="moneda-guaranies">Gs. <%= String.format("%,d", (int)precio) %></td>
    <td class="moneda-guaranies">Gs. <%= String.format("%,d", (int)precioCompra) %></td>
    <td><small><%= fechaEntradaStr %></small></td>
    <td><small><%= fechaSalidaStr %></small></td>
    <td>
        <button class="btn btn-sm btn-view btn-action ver-detalle" data-id="<%= id %>" title="Ver Detalles">
            <i class="fas fa-eye"></i>
        </button>
        <button class="btn btn-sm btn-print btn-action imprimir-producto" data-id="<%= id %>" title="Imprimir Individual">
            <i class="fas fa-print"></i>
        </button>
    </td>
</tr>
<%
        }
        
        if (!hasData) {
            out.println("<tr><td colspan='9' class='text-center'>No se encontraron productos en el inventario</td></tr>");
        }
        
    } catch (Exception e) {
        out.println("<tr><td colspan='9' class='text-center text-danger'>Error al cargar inventario: " + e.getMessage() + "</td></tr>");
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>