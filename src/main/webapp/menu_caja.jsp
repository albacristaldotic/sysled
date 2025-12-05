<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Obtener datos de la sesión (las mismas claves que usas en dashboard)
    String rol = (String) session.getAttribute("user_role");
    String nombre = (String) session.getAttribute("nombre");
    if (nombre == null) {
        nombre = (String) session.getAttribute("user_name");
    }
    if (nombre == null) {
        nombre = "Usuario";
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menú Caja - CASA LED</title>

    <!-- Bootstrap y Font Awesome -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

    <!-- Reutilizamos el mismo estilo del dashboard -->
    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            display: flex;
            min-height: 100vh;
            background-color: #f5f5f5;
        }

        /* Sidebar */
        #sidebar {
            width: 260px;
            background: linear-gradient(180deg, #0d6efd 0%, #0b5ed7 100%);
            color: white;
            height: 100vh;
            position: fixed;
            overflow-y: auto;
            box-shadow: 2px 0 10px rgba(0,0,0,0.1);
        }

        #sidebar .sidebar-header {
            padding: 1.5rem 1rem;
            border-bottom: 1px solid rgba(255,255,255,0.1);
            text-align: center;
        }

        #sidebar .sidebar-header h4 {
            margin: 0;
            font-weight: 700;
        }

        #sidebar .nav-item {
            border-bottom: 1px solid rgba(255,255,255,0.05);
        }

        #sidebar a {
            color: white;
            text-decoration: none;
            transition: all 0.3s;
        }

        #sidebar .nav-link {
            padding: 12px 20px;
            display: flex;
            align-items: center;
            font-size: 0.95rem;
        }

        #sidebar .nav-link.active {
            background-color: rgba(255,255,255,0.15);
            border-left: 4px solid #fff;
            font-weight: 600;
        }

        #sidebar .nav-link:hover {
            background-color: rgba(255,255,255,0.1);
        }

        #sidebar .nav-link i {
            width: 20px;
            margin-right: 10px;
            text-align: center;
        }

        /* Content */
        #content {
            margin-left: 260px;
            padding: 20px;
            flex: 1;
        }

        .user-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 25px;
            background: linear-gradient(120deg, #134A8B, #3498db);
            color: white;
            border-radius: 12px;
            margin-bottom: 25px;
        }

        .rol-badge {
            padding: 6px 15px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            background-color: rgba(255,255,255,0.2);
            backdrop-filter: blur(10px);
        }

        .admin-badge { background-color: rgba(243, 156, 18, 0.8); }
        .user-badge { background-color: rgba(52, 152, 219, 0.8); }

        .card-caja {
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        .card-caja .btn {
            font-weight: 600;
            font-size: 1rem;
        }

        @media (max-width: 768px) {
            #sidebar { width: 100%; position: relative; }
            #content { margin-left: 0; width: 100%; }
        }
    </style>
</head>

<body>
    <!-- Sidebar -->
    <div id="sidebar">
        <div class="sidebar-header">
            <h4><i class="fas fa-lightbulb me-2"></i>CASA LED</h4>
            <small class="text-light">Sistema de Gestión</small>
        </div>

        <nav class="nav flex-column">
            <div class="nav-item">
                <a href="dashboard.jsp" class="nav-link"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
            </div>

            <div class="nav-item">
                <button class="btn btn-toggle collapsed w-100 text-start text-white" data-bs-toggle="collapse" data-bs-target="#submenuProcesos">
                    <i class="fas fa-cogs me-2"></i> Procesos
                </button>
                <ul class="collapse submenu list-unstyled ms-3" id="submenuProcesos">
                    <li><a href="compras.jsp" class="nav-link"><i class="fas fa-shopping-cart"></i> Compras</a></li>
                    <li><a href="ventas.jsp" class="nav-link"><i class="fas fa-cash-register"></i> Ventas</a></li>
                    <li><a href="menu_caja.jsp" class="nav-link active"><i class="fas fa-wallet"></i> Caja</a></li>
                    <li><a href="inventario.jsp" class="nav-link"><i class="fas fa-boxes"></i> Inventario</a></li>
                </ul>
            </div>

            <% if ("admin".equalsIgnoreCase(rol)) { %>
            <div class="nav-item">
                <a href="configuracion.jsp" class="nav-link"><i class="fas fa-cog"></i> Configuración</a>
            </div>
            <% } %>
        </nav>

        <div class="p-3 border-top border-light border-opacity-10">
            <div>
                <small class="text-light opacity-75">Conectado como:</small>
                <div class="fw-bold"><%= nombre %></div>
            </div>
        </div>
    </div>

    <!-- Contenido -->
    <div id="content">
        <!-- Navbar superior -->
        <div class="user-info">
            <div>
                <h5 class="mb-0">Módulo de Caja</h5>
                <small>Usuario: <%= nombre %></small>
            </div>
            <span class="rol-badge <%= "admin".equalsIgnoreCase(rol) ? "admin-badge" : "user-badge" %>">
                <%= "admin".equalsIgnoreCase(rol) ? "Administrador" : "Usuario" %>
            </span>
        </div>

        <!-- Contenido principal -->
        <div class="container">
            <div class="card card-caja">
                <div class="card-header bg-primary text-white">
                    <h4 class="mb-0"><i class="fas fa-wallet me-2"></i>Gestión de Caja</h4>
                </div>
                <div class="card-body">
                    <p>Selecciona una acción para trabajar con la caja:</p>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <a href="aperturaCaja.jsp" class="btn btn-success w-100">
                                <i class="fas fa-door-open me-2"></i>Abrir Caja
                            </a>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="movimientosCaja.jsp" class="btn btn-warning w-100">
                                <i class="fas fa-receipt me-2"></i>Movimientos
                            </a>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="cierreCaja.jsp" class="btn btn-danger w-100">
                                <i class="fas fa-door-closed me-2"></i>Cerrar Caja
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
