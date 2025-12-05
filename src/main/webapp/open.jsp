<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Abrir Caja</title>
    <style>
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; }
        input, textarea { width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px; }
        .btn { padding: 10px 20px; border: none; border-radius: 4px; cursor: pointer; }
        .btn-primary { background-color: #007bff; color: white; }
        .btn-secondary { background-color: #6c757d; color: white; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Abrir Caja: ${caja.nombre}</h1>
        
        <form action="caja?action=open" method="post">
            <input type="hidden" name="cajaId" value="${caja.id}">
            
            <div class="form-group">
                <label for="saldoInicial">Saldo Inicial:</label>
                <input type="number" id="saldoInicial" name="saldoInicial" step="0.01" min="0" required>
            </div>
            
            <div class="form-group">
                <label for="observaciones">Observaciones:</label>
                <textarea id="observaciones" name="observaciones" rows="3" required></textarea>
            </div>
            
            <div class="form-group">
                <button type="submit" class="btn btn-primary">Abrir Caja</button>
                <a href="caja?action=list" class="btn btn-secondary">Cancelar</a>
            </div>
        </form>
    </div>
</body>
</html>