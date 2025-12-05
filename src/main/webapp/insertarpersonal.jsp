<%-- 
    Document   : insertarpersonal
    Created on : 08/06/2025, 11:49:39 AM
    Author     : User
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String id = request.getParameter("id");
    String nombre = request.getParameter("nombre");
    String rol = request.getParameter("rol");

    boolean edicion = id != null && !id.isEmpty();
    String accion = edicion ? "actualizar" : "insertar";
%>
<!DOCTYPE html>
<html>
<head>
    <title><%= edicion ? "Editar" : "Agregar" %> Personal</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body>

<div class="container mt-4">
    <h2><%= edicion ? "Editar" : "Agregar" %> Personal</h2>
    
    <form action="personalcontrolador.jsp" method="post">
        <input type="hidden" name="accion" value="<%= accion %>" />
        <input type="hidden" name="id" value="<%= id != null ? id : "" %>" />

        <div class="mb-3">
            <label for="nombre" class="form-label">Nombre:</label>
            <input type="text" class="form-control" id="nombre" name="nombre" 
                   value="<%= nombre != null ? nombre : "" %>" required />
        </div>

        <div class="mb-3">
            <label for="rol" class="form-label">Rol:</label>
            <input type="text" class="form-control" id="rol" name="rol"
                   value="<%= rol != null ? rol : "" %>" required />
        </div>

        <button type="submit" class="btn btn-primary">Guardar</button>
        <a href="personales.jsp" class="btn btn-secondary">Cancelar</a>
    </form>
</div>

</body>
</html>

