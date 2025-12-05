<%@ page contentType="text/html; charset=UTF-8" %>
<html>
<head>
    <title>Registrar Movimiento de Caja</title>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <h2>💰 Registrar Movimiento</h2>
    <form id="formMovimiento">
        ID de Caja: <input type="number" name="caja_id" required><br><br>
        Tipo: 
        <select name="tipo" required>
            <option value="ingreso">Ingreso</option>
            <option value="egreso">Egreso</option>
        </select><br><br>
        Monto: <input type="number" step="0.01" name="monto" required><br><br>
        Concepto: <input type="text" name="concepto" required><br><br>
        Usuario ID: <input type="number" name="user_id" required><br><br>
        <button type="submit">Registrar Movimiento</button>
    </form>

    <p id="resultado"></p>

    <script>
        $("#formMovimiento").on("submit", function(e) {
            e.preventDefault();
            $.ajax({
                url: "${pageContext.request.contextPath}/CajaMovimientoServlet",
                method: "POST",
                data: $(this).serialize(),
                success: function(res) {
                    $("#resultado").html("<b style='color:green'>" + res.message + "</b>");
                },
                error: function() {
                    $("#resultado").html("<b style='color:red'>Error al conectar con el servidor</b>");
                }
            });
        });
    </script>
</body>
</html>
