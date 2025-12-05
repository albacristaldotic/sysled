<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String desde = request.getParameter("desde");
    String hasta = request.getParameter("hasta");
    String proveedorId = request.getParameter("proveedor");

    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        // Consulta corregida - usando idproveedor en lugar de proveedor_id
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT c.id, p.nombre AS proveedor, c.fecha, c.estado, ");
        sql.append("COALESCE(c.total_sin_iva, 0) as total ");
        sql.append("FROM compras c ");
        sql.append("JOIN proveedores p ON c.idproveedor = p.id ");
        sql.append("WHERE 1=1 ");
        
        if (desde != null && !desde.isEmpty()) {
            sql.append("AND c.fecha >= ? ");
        }
        if (hasta != null && !hasta.isEmpty()) {
            sql.append("AND c.fecha <= ? ");
        }
        if (proveedorId != null && !proveedorId.isEmpty()) {
            sql.append("AND c.idproveedor = ? ");
        }
        sql.append("ORDER BY c.id DESC");
        
        ps = conn.prepareStatement(sql.toString());
        
        int paramIndex = 1;
        if (desde != null && !desde.isEmpty()) {
            ps.setString(paramIndex++, desde);
        }
        if (hasta != null && !hasta.isEmpty()) {
            ps.setString(paramIndex++, hasta);
        }
        if (proveedorId != null && !proveedorId.isEmpty()) {
            ps.setInt(paramIndex++, Integer.parseInt(proveedorId));
        }
        
        rs = ps.executeQuery();
        
        boolean hasData = false;
        
        while (rs.next()) {
            hasData = true;
            int compraId = rs.getInt("id");
            String proveedor = rs.getString("proveedor");
            Date fecha = rs.getDate("fecha");
            double total = rs.getDouble("total");
            String estado = rs.getString("estado");
            
            String badgeClass = "";
            if (estado != null) {
                if (estado.equals("Registrado") || estado.equals("Finalizado")) badgeClass = "bg-success";
                else if (estado.equals("Pendiente")) badgeClass = "bg-warning";
                else if (estado.equals("Anulado") || estado.equals("anulado")) badgeClass = "bg-danger";
                else badgeClass = "bg-secondary";
            } else {
                estado = "Registrado";
                badgeClass = "bg-success";
            }
%>
<tr>
    <td><%= compraId %></td>
    <td><%= proveedor %></td>
    <td><%= fecha %></td>
    <td>
        <span class="badge <%= badgeClass %>"><%= estado %></span>
    </td>
    <td class="moneda-guaranies">Gs. <%= String.format("%,d", (int)total) %></td>
    <td>
        <button class="btn btn-sm btn-view btn-action ver-detalle" data-id="<%= compraId %>" title="Ver Detalles">
            <i class="fas fa-eye"></i>
        </button>
        <% if (!"anulado".equalsIgnoreCase(estado) && !"Anulado".equalsIgnoreCase(estado)) { %>
            <button class="btn btn-sm btn-danger btn-action anular-compra" data-id="<%= compraId %>" title="Anular compra">
                <i class="fas fa-ban"></i>
            </button>
        <% } %>
        <button class="btn btn-sm btn-imprimir btn-action imprimir-compra" data-id="<%= compraId %>" title="Imprimir Comprobante">
            <i class="fas fa-print"></i>
        </button>
    </td>
</tr>
<%
        }
        
        if (!hasData) {
            out.println("<tr><td colspan='6' class='text-center'>No se encontraron compras</td></tr>");
        }
        
    } catch (Exception e) {
        out.println("<tr><td colspan='6' class='text-center text-danger'>Error al cargar compras: " + e.getMessage() + "</td></tr>");
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) {}
        if (ps != null) try { ps.close(); } catch (SQLException e) {}
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>