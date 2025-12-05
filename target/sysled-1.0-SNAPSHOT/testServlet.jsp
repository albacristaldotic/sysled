<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Test Servlet</title>
</head>
<body>
    <h1>Test Servlet de Caja</h1>
    
    <h2>1. Probar Servlet directamente:</h2>
    <a href="caja" target="_blank">http://localhost:8080/sysled/caja</a>
    
    <h2>2. Ver respuesta del Servlet:</h2>
    <iframe src="caja" width="100%" height="400px"></iframe>
    
    <h2>3. Probar con JavaScript:</h2>
    <button onclick="probarServlet()">Probar Servlet vía AJAX</button>
    <div id="resultado"></div>
    
    <script>
    function probarServlet() {
        fetch('caja')
            .then(response => response.text())
            .then(html => {
                document.getElementById('resultado').innerHTML = 
                    '<h3>Respuesta del Servlet:</h3><pre>' + html + '</pre>';
            })
            .catch(error => {
                document.getElementById('resultado').innerHTML = 
                    '<p style="color:red">Error: ' + error + '</p>';
            });
    }
    </script>
</body>
</html>