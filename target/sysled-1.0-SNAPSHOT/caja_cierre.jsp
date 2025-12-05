<%@ page contentType="text/html; charset=UTF-8" %>
<html>
<head>
    <title>Cierre de Caja</title>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <h2>🔴 Cierre de Caja</h2>
    <form id="formCierre">
        ID de Caja: <input type="number" name="caja_id" required><br><br>
        Observaciones: <input type="text" name="observaciones"><br><br>
        Usuario ID: <input type="number" name="user_id" required><br><br>
        <button type="submit">Cerrar Caja</button>
    </form>

    <p id="resultado"></p>

    <script>
        $("#formCierre").on("submit", function(e) {
            e.preventDefault();
            $.ajax({
                url: "${pageContext.request.contextPath}/CajaCierreServlet",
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
