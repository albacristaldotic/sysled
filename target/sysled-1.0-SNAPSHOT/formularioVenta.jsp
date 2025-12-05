<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Registro de Venta</title>
    <!-- Bootstrap 4 CSS -->
    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
    <style>
        .table-detalle thead th {
            background-color: #343a40;
            color: white;
        }
        .btn-eliminar {
            color: #dc3545;
            background: none;
            border: none;
        }
        .btn-eliminar:hover {
            color: #c82333;
        }
    </style>
</head>
<body>
    <div class="container mt-4">
        <div class="card">
            <div class="card-header bg-dark text-white">
                <h4 class="mb-0"><i class="fas fa-cash-register mr-2"></i>Nueva Venta</h4>
            </div>
            
            <div class="card-body">
                <!-- Sección Maestro -->
                <div class="row mb-4">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label for="cliente">Cliente</label>
                            <select class="form-control" id="cliente" required>
                                <option value="">Seleccione un cliente...</option>
                                <!-- Opciones se cargan con AJAX -->
                            </select>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label for="fecha">Fecha</label>
                            <input type="date" class="form-control" id="fecha" required>
                        </div>
                    </div>
                </div>
                
                <!-- Sección Detalle -->
                <h5 class="mb-3"><i class="fas fa-boxes mr-2"></i>Productos</h5>
                
                <div class="mb-3">
                    <div class="row">
                        <div class="col-md-5">
                            <select class="form-control" id="producto-select">
                                <option value="">Seleccione producto...</option>
                                <!-- Opciones se cargan con AJAX -->
                            </select>
                        </div>
                        <div class="col-md-2">
                            <input type="number" class="form-control" id="cantidad" min="1" value="1" placeholder="Cantidad">
                        </div>
                        <div class="col-md-2">
                            <input type="number" class="form-control" id="precio" step="0.01" placeholder="Precio" readonly>
                        </div>
                        <div class="col-md-2">
                            <button class="btn btn-primary btn-block" onclick="agregarProducto()">
                                <i class="fas fa-plus"></i> Agregar
                            </button>
                        </div>
                    </div>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-bordered table-hover table-detalle">
                        <thead>
                            <tr>
                                <th>Producto</th>
                                <th>Cantidad</th>
                                <th>Precio Unitario</th>
                                <th>Subtotal</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="detalle-body">
                            <!-- Filas de productos se agregarán aquí -->
                        </tbody>
                        <tfoot>
                            <tr>
                                <td colspan="3" class="text-right"><strong>Total:</strong></td>
                                <td colspan="2"><strong>$<span id="total">0.00</span></strong></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
                
                <div class="text-right mt-4">
                    <button class="btn btn-secondary mr-2" onclick="limpiarFormulario()">
                        <i class="fas fa-broom mr-1"></i> Limpiar
                    </button>
                    <button class="btn btn-success" onclick="guardarVenta()">
                        <i class="fas fa-save mr-1"></i> Guardar Venta
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap 4 JS y dependencias -->
    <script src="https://code.jquery.com/jquery-3.5.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
    <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>

    <script>
        // Variable para llevar el conteo de productos
        let productosAgregados = [];
        
        // Cargar clientes y productos al iniciar
        document.addEventListener('DOMContentLoaded', function() {
            cargarClientes();
            cargarProductos();
            document.getElementById('fecha').valueAsDate = new Date();
        });
        
        function cargarClientes() {
            const xhr = new XMLHttpRequest();
            xhr.open('GET', 'ventascontrolador.jsp?accion=cargarclientes', true);
            xhr.onload = function() {
                if (this.status === 200) {
                    document.getElementById('cliente').innerHTML = 
                        '<option value="">Seleccione un cliente...</option>' + this.responseText;
                }
            };
            xhr.send();
        }
        
        function cargarProductos() {
            const xhr = new XMLHttpRequest();
            xhr.open('GET', 'ventascontrolador.jsp?accion=cargarproductos', true);
            xhr.onload = function() {
                if (this.status === 200) {
                    document.getElementById('producto-select').innerHTML = 
                        '<option value="">Seleccione producto...</option>' + this.responseText;
                }
            };
            xhr.send();
        }
        
        function agregarProducto() {
            const select = document.getElementById('producto-select');
            const productoId = select.value;
            const productoNombre = select.options[select.selectedIndex].text.split(' - ')[0];
            const cantidad = parseInt(document.getElementById('cantidad').value) || 0;
            const precio = parseFloat(document.getElementById('precio').value) || 0;
            
            if (!productoId) {
                alert('Seleccione un producto');
                return;
            }
            
            if (cantidad <= 0) {
                alert('La cantidad debe ser mayor a cero');
                return;
            }
            
            if (precio <= 0) {
                alert('Precio no válido');
                return;
            }
            
            // Verificar si el producto ya fue agregado
            const productoExistente = productosAgregados.find(p => p.id === productoId);
            if (productoExistente) {
                if (!confirm('Este producto ya fue agregado. ¿Desea actualizar la cantidad?')) {
                    return;
                }
                // Actualizar cantidad
                productoExistente.cantidad = cantidad;
                actualizarTabla();
                return;
            }
            
            // Agregar nuevo producto
            productosAgregados.push({
                id: productoId,
                nombre: productoNombre,
                cantidad: cantidad,
                precio: precio,
                subtotal: cantidad * precio
            });
            
            actualizarTabla();
            
            // Limpiar selección
            select.value = '';
            document.getElementById('cantidad').value = '1';
            document.getElementById('precio').value = '';
        }
        
        function actualizarTabla() {
            const tbody = document.getElementById('detalle-body');
            tbody.innerHTML = '';
            
            let total = 0;
            
            productosAgregados.forEach((producto, index) => {
                const subtotal = producto.cantidad * producto.precio;
                total += subtotal;
                
                const row = `
                    <tr>
                        <td>${producto.nombre}</td>
                        <td>${producto.cantidad}</td>
                        <td>$${producto.precio.toFixed(2)}</td>
                        <td>$${subtotal.toFixed(2)}</td>
                        <td class="text-center">
                            <button class="btn-eliminar" onclick="eliminarProducto(${index})">
                                <i class="fas fa-trash-alt"></i>
                            </button>
                        </td>
                    </tr>`;
                
                tbody.insertAdjacentHTML('beforeend', row);
            });
            
            document.getElementById('total').textContent = total.toFixed(2);
        }
        
        function eliminarProducto(index) {
            if (confirm('¿Eliminar este producto de la venta?')) {
                productosAgregados.splice(index, 1);
                actualizarTabla();
            }
        }
        
        function limpiarFormulario() {
            if (confirm('¿Está seguro de limpiar todo el formulario?')) {
                document.getElementById('cliente').value = '';
                document.getElementById('fecha').valueAsDate = new Date();
                productosAgregados = [];
                actualizarTabla();
            }
        }
        
        // Cargar precio cuando se selecciona un producto
        document.getElementById('producto-select').addEventListener('change', function() {
            const precioInput = document.getElementById('precio');
            if (this.value) {
                const precio = this.options[this.selectedIndex].getAttribute('data-precio');
                precioInput.value = precio;
            } else {
                precioInput.value = '';
            }
        });
        
        function guardarVenta() {
            const clienteId = document.getElementById('cliente').value;
            const fecha = document.getElementById('fecha').value;
            
            if (!clienteId) {
                alert('Seleccione un cliente');
                return;
            }
            
            if (productosAgregados.length === 0) {
                alert('Agregue al menos un producto');
                return;
            }
            
            const venta = {
                clienteId: clienteId,
                fecha: fecha,
                productos: productosAgregados.map(p => ({
                    productoId: p.id,
                    cantidad: p.cantidad,
                    precio: p.precio
                }))
            };
            
            const xhr = new XMLHttpRequest();
            xhr.open('POST', 'ventascontrolador.jsp', true);
            xhr.setRequestHeader('Content-Type', 'application/json');
            
            xhr.onload = function() {
                if (this.status === 200) {
                    try {
                        const response = JSON.parse(this.responseText);
                        if (response.success) {
                            alert('Venta registrada exitosamente! ID: ' + response.ventaId);
                            limpiarFormulario();
                        } else {
                            alert('Error: ' + (response.error || 'Error desconocido'));
                        }
                    } catch (e) {
                        alert('Error al procesar la respuesta');
                    }
                } else {
                    alert('Error en la petición');
                }
            };
            
            xhr.onerror = function() {
                alert('Error de conexión');
            };
            
            xhr.send(JSON.stringify(venta));
        }
    </script>
</body>
</html>