<%@ page import="java.sql.*" %>
<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>
<%@ include file="conexion.jsp" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM productos WHERE id = ?");
    ps.setInt(1, id);
    ResultSet rs = ps.executeQuery();
    if (!rs.next()) {
        response.sendRedirect("productos.jsp?error=Producto_no_encontrado");
        return;
    }
%>
<div class="container-fluid" style="margin-left: 220px; padding: 30px;">
    <h2>Editar Producto</h2>
    <form action="producto_update.jsp" method="post">
        <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
        <div class="mb-3">
            <label class="form-label">Nombre</label>
            <input type="text" name="nombre" class="form-control" value="<%= rs.getString("nombre") %>" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Código</label>
            <input type="text" name="codigo" class="form-control" value="<%= rs.getString("codigo") %>" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Descripción</label>
            <textarea name="descripcion" class="form-control" required><%= rs.getString("descripcion") %></textarea>
        </div>
        <div class="mb-3">
            <label class="form-label">Precio (Gs)</label>
            <input type="number" name="precio" class="form-control" step="0.01" value="<%= rs.getDouble("precio") %>" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Cantidad</label>
            <input type="number" name="cantidad" class="form-control" value="<%= rs.getInt("cantidad") %>" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Categoría</label>
            <select name="categoria_id" class="form-select" required>
                <option value="">Seleccione una categoría</option>
                <%
                    PreparedStatement psCat = conn.prepareStatement("SELECT id, nombre FROM categorias ORDER BY nombre");
                    ResultSet rsCat = psCat.executeQuery();
                    while (rsCat.next()) {
                        int catId = rsCat.getInt("id");
                        String selected = (catId == rs.getInt("categoria_id")) ? "selected" : "";
                %>
                    <option value="<%= catId %>" <%= selected %>><%= rsCat.getString("nombre") %></option>
                <%
                    }
                    rsCat.close();
                    psCat.close();
                %>
            </select>
        </div>
        <button type="submit" class="btn btn-primary">Actualizar Producto</button>
        <a href="productos.jsp" class="btn btn-secondary">Cancelar</a>
    </form>
</div>
<%
    rs.close();
    ps.close();
%>
<%@ include file="footer.jsp" %>
