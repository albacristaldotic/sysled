<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
String listar = request.getParameter("listar");
Statement st = null;
ResultSet rs = null;

try {
    if ("buscarproveedor".equals(listar)) {
        st = conn.createStatement();
        rs = st.executeQuery("SELECT id, nombre, ruc FROM proveedores");
        while (rs.next()) {
            out.println("<option value='" + rs.getString("id") + "," + rs.getString("ruc") + "'>" 
                + rs.getString("nombre") + "</option>");
        }
    } 
    else if ("buscararticulo".equals(listar)) {
        st = conn.createStatement();
        rs = st.executeQuery("SELECT id, descripcion, precio FROM productos");
        while (rs.next()) {
            out.println("<option value='" + rs.getString("id") + "," + rs.getString("precio") + "'>" 
                + rs.getString("descripcion") + " - Gs. " + rs.getString("precio") + "</option>");
        }
    } 
    else if ("buscarcliente".equals(listar)) {
        st = conn.createStatement();
        rs = st.executeQuery("SELECT id, nombre FROM clientes ORDER BY nombre");
        while (rs.next()) {
            out.println("<option value='" + rs.getInt("id") + ",0'>" 
                + rs.getString("nombre") + "</option>");
        }
    } 
    else if ("buscarproducto".equals(listar)) {
        st = conn.createStatement();
        rs = st.executeQuery("SELECT id, nombre, precio FROM productos ORDER BY nombre");
        while (rs.next()) {
            out.println("<option value='" + rs.getInt("id") + "," + rs.getDouble("precio") + "'>" 
                + rs.getString("nombre") + " - Gs. " + rs.getDouble("precio") + "</option>");
        }
    } 
    else {
        out.println("<option value=''>No hay datos</option>");
    }
} catch (SQLException e) {
    out.println("<option value=''>Error al cargar datos</option>");
    e.printStackTrace();
} finally {
    // Cerrar recursos
    if (rs != null) try { rs.close(); } catch (SQLException e) {}
    if (st != null) try { st.close(); } catch (SQLException e) {}
    // No cerramos conn porque sigue siendo usada
}
%>