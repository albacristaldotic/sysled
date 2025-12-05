<script>
// Función para guardar la venta con AJAX nativo
function guardarVenta() {
    // Validación básica
    const clienteId = document.getElementById('clienteId').value;
    if (!clienteId) {
        alert("Debe ingresar un cliente");
        return;
    }

    // Recolectar datos
    const ventaData = {
        clienteId: clienteId,
        fecha: document.getElementById('fechaVenta').value || new Date().toISOString().split('T')[0],
        productos: []
    };

    // Recolectar productos
    document.querySelectorAll('.producto-row').forEach(row => {
        const rowId = row.id.split('-')[1];
        const select = document.querySelector(`.producto-select[data-id="${rowId}"]`);
        const cantidad = document.querySelector(`.cantidad[data-id="${rowId}"]`).value;
        const precio = document.querySelector(`.precio[data-id="${rowId}"]`).value;

        if (select.value && cantidad > 0) {
            ventaData.productos.push({
                productoId: select.value,
                cantidad: cantidad,
                precio: precio
            });
        }
    });

    // Validar productos
    if (ventaData.productos.length === 0) {
        alert("Debe agregar al menos un producto");
        return;
    }

    // Configurar AJAX
    const xhr = new XMLHttpRequest();
    xhr.open('POST', 'ventascontrolador.jsp', true);
    xhr.setRequestHeader('Content-Type', 'application/json');
    
    xhr.onload = function() {
        if (xhr.status === 200) {
            try {
                const response = JSON.parse(xhr.responseText);
                if (response.success) {
                    alert(`Venta guardada exitosamente! ID: ${response.ventaId}`);
                    window.location.href = 'nuevaventa.jsp'; // Recargar para nueva venta
                } else {
                    alert("Error: " + (response.error || "Error desconocido"));
                }
            } catch (e) {
                alert("Error al procesar respuesta: " + e.message);
            }
        } else {
            alert("Error en la petición: " + xhr.statusText);
        }
    };
    
    xhr.onerror = function() {
        alert("Error de conexión");
    };
    
    xhr.send(JSON.stringify(ventaData));
}
</script>