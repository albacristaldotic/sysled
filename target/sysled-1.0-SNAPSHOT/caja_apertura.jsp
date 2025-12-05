<%@ page contentType="text/html; charset=UTF-8" %>
<html>
<head>
    <title>Apertura de Caja</title>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <h2>🟢 Apertura de Caja</h2>
    <form id="formApertura">
        Nombre: <input type="text" name="nombre" required><br><br>
        Saldo inicial: <input type="number" step="0.01" name="saldo_inicial" required><br><br>
        Observaciones: <input type="text" name="observaciones"><br><br>
        Usuario ID: <input type="number" name="user_id" required><br><br>
        <button type="submit">Abrir Caja</button>
    </form>

    <p id="resultado"></p>

    <script>
        $("#formApertura").on("submit", function(e) {
            e.preventDefault();
            $.ajax({
                url: "${pageContext.request.contextPath}/CajaAperturaServlet",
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
