<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Gestión de Cajas</title>
    <style>
        .container { max-width: 1200px; margin: 0 auto; padding: 20px; }
        .table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        .table th, .table td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        .table th { background-color: #f2f2f2; }
        .btn { padding: 8px 16px; text-decoration: none; border-radius: 4px; margin: 2px; }
        .btn-primary { background-color: #007bff; color: white; }
        .btn-success { background-color: #28a745; color: white; }
        .btn-danger { background-color: #dc3545; color: white; }
        .btn-info { background-color: #17a2b8; color: white; }
        .estado-abierta { color: green; font-weight: bold; }
        .estado-cerrada { color: red; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Gestión de Cajas</h1>
        
        <c:if test="${not empty sessionScope.mensaje}">
            <div style="color: green; margin: 10px 0;">${sessionScope.mensaje}</div>
            <c:remove var="mensaje" scope="session"/>
        </c:if>
        
        <c:if test="${not empty sessionScope.error}">
            <div style="color: red; margin: 10px 0;">${sessionScope.error}</div>
            <c:remove var="error" scope="session"/>
        </c:if>
        
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nombre</th>
                    <th>Estado</th>
                    <th>Saldo Inicial</th>
                    <th>Saldo Actual</th>
                    <th>Total Ventas</th>
                    <th>Usuario</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="caja" items="${cajas}">
                    <tr>
                        <td>${caja.id}</td>
                        <td>${caja.nombre}</td>
                        <td>
                            <c:choose>
                                <c:when test="${caja.estado == 'abierta'}">
                                    <span class="estado-abierta">Abierta</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="estado-cerrada">Cerrada</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>$${caja.saldoInicial}</td>
                        <td>$${caja.saldoActual}</td>
                        <td>$${caja.totalVentas}</td>
                        <td>Usuario ${caja.userId}</td>
                        <td>
                            <c:choose>
                                <c:when test="${caja.estado == 'cerrada'}">
                                    <a href="caja?action=open&id=${caja.id}" class="btn btn-primary">Abrir</a>
                                </c:when>
                                <c:otherwise>
                                    <a href="caja?action=close&id=${caja.id}" class="btn btn-danger">Cerrar</a>
                                </c:otherwise>
                            </c:choose>
                            <a href="caja?action=view&id=${caja.id}" class="btn btn-info">Movimientos</a>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</body>
</html>