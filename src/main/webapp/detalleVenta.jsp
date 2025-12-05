<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="ventascontrolador.jsp?accion=detalle&id=${param.id}" />
<!DOCTYPE html>
<html>
<head>
    <title>Detalle de Venta</title>
    <style>
        .detalle-container { margin-top: 20px; }
        .detalle-table { width: 100%; margin-top: 10px; }
    </style>
</head>
<body>
    <h1>Detalle de Venta</h1>
    <div id="venta-info">
        <!-- Información general de la venta -->
    </div>
    
    <h3>Productos</h3>
    <table class="detalle-table" id="productos-venta">
        <!-- Detalle de productos -->
    </table>
    
    <a href="ventas.jsp">Volver al listado</a>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Puedes cargar el detalle con AJAX si lo prefieres
            // o usar la inclusión directa como está configurado
        });
    </script>
</body>
</html>