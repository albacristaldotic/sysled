<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
String query = request.getParameter("q");
if (query == null || query.trim().isEmpty()) {
    out.println("<div class='alert alert-warning'>Por favor ingrese un término para buscar.</div>");
    return;
}

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    conn = conectar();
    String sql = "SELECT 'Usuario' AS tipo, username AS nombre FROM usuarios WHERE username ILIKE ? " +
                 "UNION " +
                 "SELECT 'Personal' AS tipo, nombre FROM personales WHERE nombre ILIKE ? " +
                 "UNION " +
                 "SELECT 'Proveedor' AS tipo, nombre FROM proveedores WHERE nombre ILIKE ? " +
                 "UNION " +
                 "SELECT 'Cliente' AS tipo, nombre FROM clientes WHERE nombre ILIKE ?";

    ps = conn.prepareStatement(sql);
    for (int i = 1; i <= 4; i++) {
        ps.setString(i, "%" + query + "%");
    }
    rs = ps.executeQuery();
%>

<h3>Resultados para: "<%= query %>"</h3>
<table class="table table-bordered mt-3">
    <thead>
        <tr><th>Tipo</th><th>Nombre</th></tr>
    </thead>
    <tbody>
    <%
        boolean hayResultados = false;
        while (rs.next()) {
            hayResultados = true;
    %>
        <tr>
            <td><%= rs.getString("tipo") %></td>
            <td><%= rs.getString("nombre") %></td>
        </tr>
    <%
        }
        if (!hayResultados) {
    %>
        <tr><td colspan="2">No se encontraron resultados.</td></tr>
    <%
        }
    %>
    </tbody>
</table>

<%
} catch (Exception e) {
    out.println("<div class='alert alert-danger'>Error al buscar: " + e.getMessage() + "</div>");
} finally {
    if (rs != null) try { rs.close(); } catch (Exception e) {}
    if (ps != null) try { ps.close(); } catch (Exception e) {}
    if (conn != null) try { conn.close(); } catch (Exception e) {}
}
%>
