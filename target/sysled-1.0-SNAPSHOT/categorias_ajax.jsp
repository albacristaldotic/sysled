<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@ include file="conexion.jsp" %>

<%
String accion = request.getParameter("accion");
String mensaje = "", tipo = "";

try {
    if ("agregar".equals(accion)) {
        String nombre = request.getParameter("nombre");
        String codigo = request.getParameter("codigo");
        String descripcion = request.getParameter("descripcion");

        if (nombre == null || nombre.trim().isEmpty() ||
            codigo == null || codigo.trim().isEmpty() ||
            descripcion == null || descripcion.trim().isEmpty()) {

            tipo = "warning";
            mensaje = "⚠️ Todos los campos son obligatorios.";
        } else {
            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO categorias(nombre, codigo, descripcion) VALUES (?, ?, ?)");
            ps.setString(1, nombre.trim());
            ps.setString(2, codigo.trim());
            ps.setString(3, descripcion.trim());
            int filas = ps.executeUpdate();
            ps.close();

            if (filas > 0) {
                tipo = "success";
                mensaje = "✅ Categoría agregada correctamente.";
            } else {
                tipo = "danger";
                mensaje = "❌ No se pudo agregar la categoría.";
            }
        }

    } else if ("actualizar".equals(accion)) {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombre = request.getParameter("nombre");
        String codigo = request.getParameter("codigo");
        String descripcion = request.getParameter("descripcion");

        if (nombre == null || nombre.trim().isEmpty() ||
            codigo == null || codigo.trim().isEmpty() ||
            descripcion == null || descripcion.trim().isEmpty()) {

            tipo = "warning";
            mensaje = "⚠️ Todos los campos son obligatorios.";
        } else {
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE categorias SET nombre=?, codigo=?, descripcion=? WHERE id=?");
            ps.setString(1, nombre.trim());
            ps.setString(2, codigo.trim());
            ps.setString(3, descripcion.trim());
            ps.setInt(4, id);
            int filas = ps.executeUpdate();
            ps.close();

            if (filas > 0) {
                tipo = "success";
                mensaje = "✅ Categoría actualizada correctamente.";
            } else {
                tipo = "danger";
                mensaje = "❌ No se pudo actualizar la categoría.";
            }
        }

    } else if ("eliminar".equals(accion)) {
        int id = Integer.parseInt(request.getParameter("id"));
        PreparedStatement ps = conn.prepareStatement("DELETE FROM categorias WHERE id=?");
        ps.setInt(1, id);
        int filas = ps.executeUpdate();
        ps.close();

        if (filas > 0) {
            tipo = "success";
            mensaje = "✅ Categoría eliminada correctamente.";
        } else {
            tipo = "danger";
            mensaje = "⚠️ No se encontró la categoría para eliminar.";
        }
    } else {
        tipo = "warning";
        mensaje = "⚠️ Acción no reconocida.";
    }
} catch (Exception e) {
    tipo = "danger";
    mensaje = "❌ Error: " + e.getMessage();
}
%>

<!-- Mensaje que se devuelve al frontend -->
<div class="alert alert-<%= tipo %> alert-dismissible fade show" role="alert">
  <%= mensaje %>
  <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Cerrar"></button>
</div>
