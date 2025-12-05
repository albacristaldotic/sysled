<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String desde = request.getParameter("desde");
    String hasta = request.getParameter("hasta");
    String clienteId = request.getParameter("cliente");

    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        // Usando la misma consulta que funciona en ventas.jsp
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT v.id, c.nombre AS cliente, v.fecha, v.estado, ");
        sql.append("COALESCE(v.total_con_iva, 0) as total ");
        sql.append("FROM ventas v ");
        sql.append("JOIN clientes c ON v.cliente_id = c.id ");
        sql.append("WHERE 1=1 ");
        
        if (desde != null && !desde.isEmpty()) {
            sql.append("AND v.fecha >= ? ");
        }
        if (hasta != null && !hasta.isEmpty()) {
            sql.append("AND v.fecha <= ? ");
        }
        if (clienteId != null && !clienteId.isEmpty()) {
            sql.append("AND v.cliente_id = ? ");
        }
        sql.append("ORDER BY v.id DESC");
        
        ps = conn.prepareStatement(sql.toString());
        
        int paramIndex = 1;
        if (desde != null && !desde.isEmpty()) {
            ps.setString(paramIndex++, desde);
        }
        if (hasta != null && !hasta.isEmpty()) {
            ps.setString(paramIndex++, hasta);
        }
        if (clienteId != null && !clienteId.isEmpty()) {
            ps.setInt(paramIndex++, Integer.parseInt(clienteId));
        }
        
        rs = ps.executeQuery();
        
        boolean hasData = false;
        
        while (rs.next()) {
            hasData = true;
            int ventaId = rs.getInt("id");
            String cliente = rs.getString("cliente");
            Date fecha = rs.getDate("fecha");
            double total = rs.getDouble("total");
            String estado = rs.getString("estado");
            
            String badgeClass = "";
            if (estado != null) {
                if (estado.equals("Registrado")) badgeClass = "bg-success";
                else if (estado.equals("Pendiente")) badgeClass = "bg-warning";
                else if (estado.equals("Anulado") || estado.equals("anulado")) badgeClass = "bg-danger";
                else if (estado.equals("abierta")) badgeClass = "bg-info";
                else badgeClass = "bg-secondary";
            } else {
                estado = "Registrado";
                badgeClass = "bg-success";
            }
%>
<tr>
    <td><%= ventaId %></td>
    <td><%= cliente %></td>
    <td><%= fecha %></td>
    <td>
        <span class="badge <%= badgeClass %>"><%= estado %></span>
    </td>
    <td class="moneda-guaranies">Gs. <%= String.format("%,d", (int)total) %></td>
    <td>
        <button class="btn btn-sm btn-view btn-action ver-detalle" data-id="<%= ventaId %>" title="Ver Detalles">
            <i class="fas fa-eye"></i>
        </button>
        <% if (!"anulado".equalsIgnoreCase(estado) && !"Anulado".equalsIgnoreCase(estado)) { %>
            <button class="btn btn-sm btn-danger btn-action anular-venta" data-id="<%= ventaId %>" title="Anular venta">
                <i class="fas fa-ban"></i>
            </button>
        <% } %>
        <button class="btn btn-sm btn-imprimir btn-action imprimir-venta" data-id="<%= ventaId %>" title="Imprimir Comprobante">
            <i class="fas fa-print"></i>
        </button>
    </td>
</tr>
<%
        }
        
        if (!hasData) {
            out.println("<tr><td colspan='6' class='text-center'>No se encontraron ventas</td></tr>");
        }
        
    } catch (Exception e) {
        out.println("<tr><td colspan='6' class='text-center text-danger'>Error al cargar ventas: " + e.getMessage() + "</td></tr>");
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>