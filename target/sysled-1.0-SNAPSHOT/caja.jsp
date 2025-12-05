<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="models.Caja" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Gestion de Cajas</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <style>
        .estado-abierta { color: #198754; font-weight: bold; }
        .estado-cerrada { color: #dc3545; font-weight: bold; }
        .btn-action { margin: 2px; }
        .table-hover tbody tr:hover { background-color: rgba(0,0,0,.075); }
    </style>
</head>
<body>
    <div class="container-fluid mt-4">
        <div class="row">
            <div class="col-12">
                <h1 class="mb-4">
                    <i class="bi bi-cash-coin"></i> Gestion de Cajas
                </h1>

                <!-- Mensajes -->
                <% 
                String mensaje = request.getParameter("mensaje");
                String error = request.getParameter("error");
                %>
                
                <% if (mensaje != null) { %>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="bi bi-check-circle-fill"></i> <%= mensaje %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>
                
                <% if (error != null) { %>
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="bi bi-exclamation-triangle-fill"></i> <%= error %>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>

                <div class="card">
                    <div class="card-header bg-primary text-white">
                        <h5 class="card-title mb-0">
                            <i class="bi bi-list-ul"></i> Lista de Cajas
                        </h5>
                    </div>
                    <div class="card-body">
                        <%
                        List<Caja> cajas = (List<Caja>) request.getAttribute("cajas");
                        
                        if (cajas != null && !cajas.isEmpty()) { 
                        %>
                        <div class="table-responsive">
                            <table class="table table-striped table-hover">
                                <thead class="table-dark">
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
                                    <% for (Caja caja : cajas) { %>
                                    <tr>
                                        <td><strong><%= caja.getId() %></strong></td>
                                        <td><%= caja.getNombre() %></td>
                                        <td>
                                            <span class="badge <%= "abierta".equals(caja.getEstado()) ? "bg-success" : "bg-danger" %>">
                                                <%= "abierta".equals(caja.getEstado()) ? "Abierta" : "Cerrada" %>
                                            </span>
                                        </td>
                                        <td class="text-success fw-bold">$<%= caja.getSaldoInicial() %></td>
                                        <td class="text-primary fw-bold">$<%= caja.getSaldoActual() %></td>
                                        <td class="text-info fw-bold">$<%= caja.getTotalVentas() != null ? caja.getTotalVentas() : "0.00" %></td>
                                        <td>
                                            <span class="badge bg-secondary">
                                                <i class="bi bi-person-fill"></i> Usuario <%= caja.getUserId() %>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="btn-group" role="group">
                                                <% if ("cerrada".equals(caja.getEstado())) { %>
                                                    <!-- Botón Abrir Caja -->
                                                    <button type="button" class="btn btn-success btn-sm btn-action" 
                                                            data-bs-toggle="modal" data-bs-target="#modalAbrirCaja"
                                                            data-caja-id="<%= caja.getId() %>"
                                                            data-caja-nombre="<%= caja.getNombre() %>">
                                                        <i class="bi bi-unlock-fill"></i> Abrir
                                                    </button>
                                                <% } else { %>
                                                    <!-- Botón Cobrar -->
                                                    <button type="button" class="btn btn-warning btn-sm btn-action" 
                                                            data-bs-toggle="modal" data-bs-target="#modalCobrar"
                                                            data-caja-id="<%= caja.getId() %>"
                                                            data-caja-nombre="<%= caja.getNombre() %>"
                                                            data-saldo-actual="<%= caja.getSaldoActual() %>">
                                                        <i class="bi bi-cash-coin"></i> Cobrar
                                                    </button>
                                                    
                                                    <!-- Botón Cerrar Caja -->
                                                    <button type="button" class="btn btn-danger btn-sm btn-action" 
                                                            data-bs-toggle="modal" data-bs-target="#modalCerrarCaja"
                                                            data-caja-id="<%= caja.getId() %>"
                                                            data-caja-nombre="<%= caja.getNombre() %>"
                                                            data-saldo-actual="<%= caja.getSaldoActual() %>">
                                                        <i class="bi bi-lock-fill"></i> Cerrar
                                                    </button>
                                                <% } %>
                                                
                                                <!-- Botón Movimientos -->
                                                <button type="button" class="btn btn-info btn-sm btn-action"
                                                        data-bs-toggle="modal" data-bs-target="#modalMovimientos"
                                                        data-caja-id="<%= caja.getId() %>"
                                                        data-caja-nombre="<%= caja.getNombre() %>">
                                                    <i class="bi bi-clock-history"></i> Movimientos
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                        <% } else { %>
                        <div class="text-center py-4">
                            <i class="bi bi-inbox display-1 text-muted"></i>
                            <h4 class="text-muted">No hay cajas registradas</h4>
                            <p class="text-muted">No se encontraron cajas en el sistema.</p>
                        </div>
                        <% } %>
                    </div>
                </div>
                
                <div class="mt-3">
                    <a href="index.jsp" class="btn btn-secondary">
                        <i class="bi bi-arrow-left"></i> Volver al Inicio
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================= -->
    <!-- MODAL ABRIR CAJA -->
    <!-- ========================================= -->
    <div class="modal fade" id="modalAbrirCaja" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header bg-success text-white">
                    <h5 class="modal-title">
                        <i class="bi bi-unlock-fill"></i> Abrir Caja
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form action="caja" method="post">
                    <div class="modal-body">
                        <input type="hidden" name="action" value="abrir">
                        <input type="hidden" name="cajaId" id="abrirCajaId">
                        
                        <div class="mb-3">
                            <label class="form-label">Caja:</label>
                            <input type="text" class="form-control" id="abrirCajaNombre" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label for="saldoInicial" class="form-label">Saldo Inicial:</label>
                            <input type="number" class="form-control" id="saldoInicial" name="saldoInicial" 
                                   step="0.01" min="0" value="0.00" required>
                        </div>
                        
                        <div class="mb-3">
                            <label for="observacionesAbrir" class="form-label">Observaciones:</label>
                            <textarea class="form-control" id="observacionesAbrir" name="observaciones" 
                                     rows="3" placeholder="Motivo de apertura..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-success">
                            <i class="bi bi-unlock-fill"></i> Abrir Caja
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- ========================================= -->
    <!-- MODAL COBRAR -->
    <!-- ========================================= -->
    <div class="modal fade" id="modalCobrar" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header bg-warning text-dark">
                    <h5 class="modal-title">
                        <i class="bi bi-cash-coin"></i> Registrar Cobro
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="caja" method="post">
                    <div class="modal-body">
                        <input type="hidden" name="action" value="cobrar">
                        <input type="hidden" name="cajaId" id="cobrarCajaId">
                        
                        <div class="mb-3">
                            <label class="form-label">Caja:</label>
                            <input type="text" class="form-control" id="cobrarCajaNombre" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Saldo Actual:</label>
                            <input type="text" class="form-control" id="cobrarSaldoActual" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label for="montoCobro" class="form-label">Monto a Cobrar:</label>
                            <input type="number" class="form-control" id="montoCobro" name="monto" 
                                   step="0.01" min="0.01" required placeholder="0.00">
                        </div>
                        
                        <div class="mb-3">
                            <label for="conceptoCobro" class="form-label">Concepto:</label>
                            <input type="text" class="form-control" id="conceptoCobro" name="concepto" 
                                   required placeholder="Venta de productos, servicio, etc.">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-warning">
                            <i class="bi bi-cash-coin"></i> Registrar Cobro
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- ========================================= -->
    <!-- MODAL CERRAR CAJA -->
    <!-- ========================================= -->
    <div class="modal fade" id="modalCerrarCaja" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header bg-danger text-white">
                    <h5 class="modal-title">
                        <i class="bi bi-lock-fill"></i> Cerrar Caja
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form action="caja" method="post">
                    <div class="modal-body">
                        <input type="hidden" name="action" value="cerrar">
                        <input type="hidden" name="cajaId" id="cerrarCajaId">
                        
                        <div class="mb-3">
                            <label class="form-label">Caja:</label>
                            <input type="text" class="form-control" id="cerrarCajaNombre" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label">Saldo Final:</label>
                            <input type="text" class="form-control" id="cerrarSaldoActual" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label for="observacionesCerrar" class="form-label">Observaciones:</label>
                            <textarea class="form-control" id="observacionesCerrar" name="observaciones" 
                                     rows="3" placeholder="Resumen del día, incidencias..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
                        <button type="submit" class="btn btn-danger">
                            <i class="bi bi-lock-fill"></i> Cerrar Caja
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- ========================================= -->
    <!-- MODAL MOVIMIENTOS -->
    <!-- ========================================= -->
    <div class="modal fade" id="modalMovimientos" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header bg-info text-white">
                    <h5 class="modal-title">
                        <i class="bi bi-clock-history"></i> Movimientos de Caja
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div id="contenidoMovimientos">
                        <p class="text-center text-muted">Cargando movimientos...</p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Configurar modales con datos de la caja
        document.addEventListener('DOMContentLoaded', function() {
            // Modal Abrir Caja
            const modalAbrir = document.getElementById('modalAbrirCaja');
            modalAbrir.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;
                document.getElementById('abrirCajaId').value = button.getAttribute('data-caja-id');
                document.getElementById('abrirCajaNombre').value = button.getAttribute('data-caja-nombre');
            });

            // Modal Cobrar
            const modalCobrar = document.getElementById('modalCobrar');
            modalCobrar.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;
                document.getElementById('cobrarCajaId').value = button.getAttribute('data-caja-id');
                document.getElementById('cobrarCajaNombre').value = button.getAttribute('data-caja-nombre');
                document.getElementById('cobrarSaldoActual').value = '$' + button.getAttribute('data-saldo-actual');
            });

            // Modal Cerrar Caja
            const modalCerrar = document.getElementById('modalCerrarCaja');
            modalCerrar.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;
                document.getElementById('cerrarCajaId').value = button.getAttribute('data-caja-id');
                document.getElementById('cerrarCajaNombre').value = button.getAttribute('data-caja-nombre');
                document.getElementById('cerrarSaldoActual').value = '$' + button.getAttribute('data-saldo-actual');
            });

            // Modal Movimientos
            const modalMovimientos = document.getElementById('modalMovimientos');
            modalMovimientos.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;
                const cajaId = button.getAttribute('data-caja-id');
                const cajaNombre = button.getAttribute('data-caja-nombre');
                
                document.querySelector('.modal-title').innerHTML = 
                    '<i class="bi bi-clock-history"></i> Movimientos - ' + cajaNombre;
                
                // Aquí puedes cargar los movimientos via AJAX
                cargarMovimientos(cajaId);
            });
        });

        function cargarMovimientos(cajaId) {
            // Simulación de carga de movimientos
            const contenido = document.getElementById('contenidoMovimientos');
            contenido.innerHTML = `
                <div class="text-center">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Cargando...</span>
                    </div>
                    <p class="mt-2">Cargando movimientos...</p>
                </div>
            `;
            
            // En una implementación real, harías una petición AJAX al servlet
            setTimeout(() => {
                contenido.innerHTML = `
                    <p class="text-muted">Funcionalidad de movimientos en desarrollo...</p>
                    <p>Se cargarán los movimientos de la caja ID: ${cajaId}</p>
                `;
            }, 1000);
        }
    </script>
</body>
</html>