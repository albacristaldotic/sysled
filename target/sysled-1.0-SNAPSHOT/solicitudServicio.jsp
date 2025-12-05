<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Solicitud de Servicio</title>
    <!-- Bootstrap y Font Awesome -->
    <link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

    <style>
        :root {
            --sidebar-width: 220px;
            --navbar-height: 56px;
            --primary-color: #134A8B;
            --secondary-color: #0f3a6e;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8f9fa;
            padding-top: var(--navbar-height);
            padding-left: var(--sidebar-width);
        }

        #sidebar {
            width: var(--sidebar-width);
            background: var(--primary-color);
            color: white;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            z-index: 1000;
            overflow-y: auto;
            transition: all 0.3s;
        }

        #sidebar a {
            color: rgba(255, 255, 255, 0.8);
            display: block;
            padding: 12px 20px;
            text-decoration: none;
        }

        #sidebar a:hover,
        #sidebar a.active {
            background-color: var(--secondary-color);
            color: white;
            padding-left: 25px;
        }

        nav.navbar {
            position: fixed;
            top: 0;
            left: var(--sidebar-width);
            right: 0;
            height: var(--navbar-height);
            z-index: 1100;
            background-color: var(--primary-color);
        }

        #content {
            padding: 30px;
        }

        .card {
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }

        .card-header {
            background-color: var(--primary-color);
            color: white;
            font-weight: bold;
            border-radius: 10px 10px 0 0;
        }

        .form-label {
            font-weight: bold;
        }

        #mensaje {
            display: none;
        }

        @media (max-width: 992px) {
            body { padding-left: 0; }
            #sidebar { left: -220px; }
            nav.navbar { left: 0; }
            #sidebar.active { left: 0; }
        }
    </style>
</head>
<body>

    <!-- Navbar y Sidebar -->
    <jsp:include page="navbar.jsp" />
    <jsp:include page="sidebar.jsp" />

    <div id="content">
        <div class="container">
            <div class="card fade-in">
                <div class="card-header">
                    <i class="fas fa-bolt"></i> Solicitud de Servicio Eléctrico
                </div>
                <div class="card-body">
                    <form id="formServicio">
                        <div class="mb-3">
                            <label for="cliente" class="form-label">Nombre del Cliente</label>
                            <input type="text" class="form-control" id="cliente" name="cliente" required placeholder="Ej: Juan Pérez">
                        </div>

                        <div class="mb-3">
                            <label for="telefono" class="form-label">Teléfono</label>
                            <input type="tel" class="form-control" id="telefono" name="telefono" required placeholder="Ej: 0981 123 456">
                        </div>

                        <div class="mb-3">
                            <label for="servicio" class="form-label">Servicio</label>
                            <select class="form-control" id="servicio" name="servicio" required>
                                <option value="">Seleccione un servicio</option>
                                <%
                                    Statement stmt = conn.createStatement();
                                    ResultSet rs = stmt.executeQuery("SELECT * FROM servicios ORDER BY nombre ASC");
                                    while(rs.next()) {
                                        int id = rs.getInt("id");
                                        String nombre = rs.getString("nombre");
                                        double costo = rs.getDouble("costo");
                                %>
                                <option value="<%=id%>" data-costo="<%=costo%>"><%=nombre%></option>
                                <%
                                    }
                                    rs.close();
                                    stmt.close();
                                %>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label for="costo" class="form-label">Costo</label>
                            <input type="text" class="form-control" id="costo" name="costo" readonly>
                        </div>

                        <button type="submit" class="btn btn-primary"><i class="fas fa-save"></i> Solicitar Servicio</button>
                    </form>

                    <div id="mensaje" class="mt-3 alert alert-success"></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script>
    $(document).ready(function () {
        // Mostrar costo del servicio
        $('#servicio').on('change', function () {
            const costo = $('option:selected', this).data('costo');
            $('#costo').val(costo ? costo + ' Gs' : '');
        });

        // Enviar solicitud con AJAX
        $('#formServicio').on('submit', function (e) {
            e.preventDefault();
            const cliente = $('#cliente').val().trim();
            const telefono = $('#telefono').val().trim();
            const servicio = $('#servicio').val();

            if (!cliente || !telefono || !servicio) {
                alert("Complete todos los campos.");
                return;
            }

            $.ajax({
                url: 'solicitudControlador.jsp',
                method: 'POST',
                data: { cliente, telefono, servicio },
                success: function (res) {
                    $('#mensaje').text(res).show();
                    $('#formServicio')[0].reset();
                    $('#costo').val('');
                    setTimeout(() => $('#mensaje').fadeOut(), 4000);
                },
                error: function () {
                    $('#mensaje').removeClass('alert-success').addClass('alert-danger').text('Error al registrar la solicitud.').show();
                }
            });
        });
    });
    </script>
</body>
</html>
