<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
request.setCharacterEncoding("UTF-8");
String accion = request.getParameter("accion");

if ("anular".equalsIgnoreCase(accion)) {
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.trim().isEmpty()) {
        out.print("ID de compra no válido.");
        return;
    }
    int idCompra = Integer.parseInt(idStr);
    try {
        PreparedStatement psAnular = conn.prepareStatement("UPDATE compras SET estado = 'anulado' WHERE id = ?");
        psAnular.setInt(1, idCompra);
        int filas = psAnular.executeUpdate();
        psAnular.close();

        if (filas > 0) {
            out.print("Compra anulada correctamente.");
        } else {
            out.print("No se encontró la compra para anular.");
        }
    } catch (Exception e) {
        out.print("Error al anular compra: " + e.getMessage());
    }
    return;  // Termina aquí para devolver respuesta inmediata
}

String campo = request.getParameter("campo");

if ("listar".equalsIgnoreCase(campo)) {
    String proveedor = request.getParameter("proveedor");
    String fechaDesde = request.getParameter("fechaDesde");
    String fechaHasta = request.getParameter("fechaHasta");

    StringBuilder sql = new StringBuilder();
    sql.append("SELECT c.id, p.nombre AS proveedor, c.fecha, c.estado, ");
    sql.append("COALESCE(SUM(dc.cantidad * dc.precio), 0) AS total ");
    sql.append("FROM compras c ");
    sql.append("JOIN proveedores p ON c.idproveedor = p.id ");
    sql.append("LEFT JOIN detallecompras dc ON c.id = dc.idcompra ");
    sql.append("WHERE 1=1 ");

    if (proveedor != null && !proveedor.isEmpty()) {
        sql.append("AND c.idproveedor = ").append(proveedor).append(" ");
    }
    if (fechaDesde != null && !fechaDesde.isEmpty()) {
        sql.append("AND c.fecha >= '").append(fechaDesde).append("' ");
    }
    if (fechaHasta != null && !fechaHasta.isEmpty()) {
        sql.append("AND c.fecha <= '").append(fechaHasta).append("' ");
    }

    sql.append("GROUP BY c.id, p.nombre, c.fecha, c.estado ");
    sql.append("ORDER BY c.fecha DESC, c.id DESC");

    try (PreparedStatement ps = conn.prepareStatement(sql.toString());
         ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            int id = rs.getInt("id");
            String proveedorNombre = rs.getString("proveedor");
            String fecha = rs.getString("fecha");
            String estado = rs.getString("estado");
            int total = rs.getInt("total");
%>
<tr>
    <td><%= id %></td>
    <td><%= proveedorNombre %></td>
    <td><%= fecha %></td>
    <td><%= estado %></td>
    <td>Gs. <%= String.format("%,d", total) %></td>
    <td>
        <button class="btn btn-info btn-sm" onclick="verDetalleCompra(<%= id %>)">
            <i class="fas fa-eye"></i> Ver
        </button>
        <% if (!"anulado".equalsIgnoreCase(estado)) { %>
            <button class="btn btn-danger btn-sm btnAnularCompra" data-id="<%= id %>">
                <i class="fas fa-ban"></i> Anular
            </button>
        <% } else { %>
            <span class="text-muted">Anulada</span>
        <% } %>
    </td>
</tr>
<%
        }
    } catch (Exception e) {
        out.print("<tr><td colspan='6' class='text-danger'>Error: " + e.getMessage() + "</td></tr>");
    }
    return;
}

if ("detalle".equalsIgnoreCase(campo)) {
    String idCompra = request.getParameter("id");

    String sqlDetalle = "SELECT p.nombre, dc.cantidad, dc.precio, (dc.cantidad * dc.precio) AS subtotal " +
                       "FROM detallecompras dc " +
                       "JOIN productos p ON dc.idproducto = p.id " +
                       "WHERE dc.idcompra = ?";

    try (PreparedStatement ps = conn.prepareStatement(sqlDetalle)) {
        ps.setInt(1, Integer.parseInt(idCompra));
        ResultSet rs = ps.executeQuery();
%>
<table class="table table-bordered table-sm">
    <thead class="thead-light">
        <tr>
            <th>Producto</th>
            <th>Cantidad</th>
            <th>Precio (Gs.)</th>
            <th>Subtotal (Gs.)</th>
        </tr>
    </thead>
    <tbody>
<%
        boolean hayDatos = false;
        while (rs.next()) {
            hayDatos = true;
%>
        <tr>
            <td><%= rs.getString("nombre") %></td>
            <td><%= rs.getInt("cantidad") %></td>
            <td><%= String.format("%,d", rs.getInt("precio")) %></td>
            <td><%= String.format("%,d", rs.getInt("subtotal")) %></td>
        </tr>
<%
        }
        if (!hayDatos) {
%>
        <tr><td colspan="4" class="text-center text-muted">No hay detalles registrados.</td></tr>
<%
        }
%>
    </tbody>
</table>
<%
    } catch (Exception e) {
        out.print("<div class='alert alert-danger'>Error al cargar detalle: " + e.getMessage() + "</div>");
    }
    return;
}
%>
