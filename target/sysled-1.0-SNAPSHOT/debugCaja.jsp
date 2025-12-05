<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="models.Caja"%>
<!DOCTYPE html>
<html>
<head>
    <title>Debug Caja</title>
</head>
<body>
    <h1>Debug - Sistema de Cajas</h1>
    
    <h2>Información del Request:</h2>
    <%
    List<Caja> cajas = (List<Caja>) request.getAttribute("cajas");
    String error = (String) request.getAttribute("error");
    
    out.println("<p><strong>Cajas en request:</strong> " + (cajas != null ? cajas.size() : "null") + "</p>");
    out.println("<p><strong>Error en request:</strong> " + (error != null ? error : "null") + "</p>");
    
    // Verificar parámetros de URL
    String mensajeParam = request.getParameter("mensaje");
    String errorParam = request.getParameter("error");
    out.println("<p><strong>Mensaje URL:</strong> " + (mensajeParam != null ? mensajeParam : "null") + "</p>");
    out.println("<p><strong>Error URL:</strong> " + (errorParam != null ? errorParam : "null") + "</p>");
    %>
    
    <hr>
    
    <h2>Probar Servlet Directo:</h2>
    <a href="caja">Ir a Servlet de Cajas</a>
    
    <hr>
    
    <h2>Test Base de Datos Directo:</h2>
    <a href="testCajaDAO.jsp">Test CajaDAO Directo</a>
</body>
</html>