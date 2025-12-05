<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>

<%
    String campo = request.getParameter("campo");   // usado para combos dinámicos (por ej. compras)
    String accion = request.getParameter("accion"); // ABM (insertar, actualizar, eliminar)

    // ⚙️ Listado para combos AJAX
    if ("listar".equals(campo)) {
        try {
            String sql = "SELECT id, nombre FROM proveedores ORDER BY nombre";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
%>
<option value="<%= rs.getInt("id") %>"><%= rs.getString("nombre") %></option>
<%
            }
            rs.close();
            ps.close();
        } catch (Exception e) {
            out.print("<option>Error al listar: " + e.getMessage() + "</option>");
        }
        return;
    }

    // 🚦 Si no viene acción, redirigir a la vista principal
    if (accion == null || accion.isEmpty()) {
        response.sendRedirect("proveedores.jsp");
        return;
    }

    // ✅ Inserción o actualización
    if ("insertar".equals(accion) || "actualizar".equals(accion)) {

        String nombre = request.getParameter("nombre");
        String ruc = request.getParameter("ruc");
        String rubro = request.getParameter("rubro");

        if (nombre == null || nombre.trim().isEmpty() || ruc == null || ruc.trim().isEmpty()) {
            response.sendRedirect("proveedores.jsp?error=Debe completar nombre y RUC");
            return;
        }

        try {
            if ("insertar".equals(accion)) {
                PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO proveedores (nombre, ruc, rubro) VALUES (?, ?, ?)");
                ps.setString(1, nombre);
                ps.setString(2, ruc);
                ps.setString(3, rubro);
                ps.executeUpdate();
                ps.close();
                response.sendRedirect("proveedores.jsp?msg=agregado");

            } else {
                int id = Integer.parseInt(request.getParameter("id"));
                PreparedStatement ps = conn.prepareStatement(
                    "UPDATE proveedores SET nombre = ?, ruc = ?, rubro = ? WHERE id = ?");
                ps.setString(1, nombre);
                ps.setString(2, ruc);
                ps.setString(3, rubro);
                ps.setInt(4, id);
                ps.executeUpdate();
                ps.close();
                response.sendRedirect("proveedores.jsp?msg=modificado");
            }

        } catch (Exception e) {
            out.println("Error en guardar: " + e.getMessage());
        }

    } 
    // ❌ Eliminación
    else if ("eliminar".equals(accion)) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            PreparedStatement ps = conn.prepareStatement("DELETE FROM proveedores WHERE id = ?");
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            response.sendRedirect("proveedores.jsp?msg=eliminado");

        } catch (Exception e) {
            out.println("Error al eliminar: " + e.getMessage());
        }
    } 
    // 🔄 Redirección por defecto
    else {
        response.sendRedirect("proveedores.jsp");
    }
%>
