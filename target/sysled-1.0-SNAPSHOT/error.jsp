<%-- 
    Document   : error
    Created on : 10/06/2025, 01:35:08 PM
    Author     : User
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Error</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
    <div class="container py-5">
        <div class="alert alert-danger shadow-lg">
            <h4 class="alert-heading">Ha ocurrido un error</h4>
            <hr>
            <p>
                <% 
                    String mensaje = request.getParameter("mensaje");
                    if (mensaje == null) {
                        mensaje = (String) request.getAttribute("mensaje");
                    }
                    if (mensaje != null) {
                %>
                    <%= mensaje %>
                <% } else { %>
                    Ocurrió un error inesperado. Por favor, contacte al administrador.
                <% } %>
            </p>
            <a href="usuarios.jsp" class="btn btn-primary mt-3">Volver al panel de usuarios</a>
        </div>
    </div>
</body>
</html>