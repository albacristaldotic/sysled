<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
// Obtener parámetros
String productoId = request.getParameter("id");
String productoNombre = request.getParameter("nombre");

// Validar parámetros
if (productoId == null || productoNombre == null) {
    out.println("<div class='alert alert-danger'>Error: Parámetros faltantes. ID: " + productoId + ", Nombre: " + productoNombre + "</div>");
    return;
}

String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
String user = "postgres";
String password = "123";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Verificar Relaciones - <%= productoNombre %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
</head>
<body>
<div class="container mt-4">
    <h3><i class="fas fa-search"></i> Verificando relaciones para: <span class="text-primary"><%= productoNombre %></span></h3>
    <p class="text-muted">ID del producto: <%= productoId %></p>
    
    <%
    Connection conn = null;
    try {
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(url, user, password);
        
        // Tablas específicas de TU base de datos que contienen relaciones con productos
        String[] tablasAVerificar = {"detalle_ventas", "movimientos_inventario"};
        
        int totalRegistros = 0;
        boolean hayRegistros = false;
    %>
    
    <div class="card mt-3">
        <div class="card-header bg-info text-white">
            <i class="fas fa-database"></i> Tablas Verificadas
        </div>
        <div class="card-body">
            <p>Se verificaron las siguientes tablas en busca de relaciones:</p>
            <ul>
                <%
                for (String tabla : tablasAVerificar) {
                    out.println("<li><strong>" + tabla + "</strong></li>");
                }
                %>
            </ul>
        </div>
    </div>

    <div class="card mt-3">
        <div class="card-header">
            <i class="fas fa-list"></i> Resultado de la Búsqueda
        </div>
        <div class="card-body">
            <%
            for (String tabla : tablasAVerificar) {
                try {
                    String sql = "SELECT COUNT(*) as total FROM " + tabla + " WHERE producto_id = ?";
                    PreparedStatement ps = conn.prepareStatement(sql);
                    ps.setInt(1, Integer.parseInt(productoId));
                    ResultSet rs = ps.executeQuery();
                    rs.next();
                    int total = rs.getInt("total");
                    
                    if (total > 0) {
                        hayRegistros = true;
                        totalRegistros += total;
                        %>
                        <div class="alert alert-warning">
                            <h6><i class="fas fa-exclamation-triangle"></i> <strong><%= tabla %></strong></h6>
                            <p class="mb-1">Registros encontrados: <span class="badge bg-danger"><%= total %></span></p>
                            <small class="text-muted">Esta tabla contiene registros históricos relacionados con el producto.</small>
                        </div>
                        <%
                    } else {
                        %>
                        <div class="alert alert-success">
                            <h6><i class="fas fa-check-circle"></i> <strong><%= tabla %></strong></h6>
                            <p class="mb-0">No se encontraron registros relacionados.</p>
                        </div>
                        <%
                    }
                    
                    rs.close();
                    ps.close();
                } catch (SQLException e) {
                    %>
                    <div class="alert alert-danger">
                        <h6><i class="fas fa-times-circle"></i> <strong><%= tabla %></strong></h6>
                        <p class="mb-0">Error al verificar: <%= e.getMessage() %></p>
                    </div>
                    <%
                }
            }
            
            if (hayRegistros) {
            %>
                <div class="alert alert-danger mt-3">
                    <h5><i class="fas fa-exclamation-triangle"></i> Se encontraron relaciones</h5>
                    <p class="mb-2">Total de registros relacionados: <strong class="fs-4"><%= totalRegistros %></strong></p>
                    <p class="mb-0">
                        <small>
                            No puedes eliminar el producto directamente porque tiene registros históricos en otras tablas. 
                            Debes eliminar primero los registros relacionados.
                        </small>
                    </p>
                </div>
                
                <form action="eliminarProductoCompleto.jsp" method="post" 
                      onsubmit="return confirm('¿ESTÁ ABSOLUTAMENTE SEGURO?\\n\\nEsto eliminará permanentemente:\\n- Producto: <%= productoNombre %>\\n- <%= totalRegistros %> registros relacionados\\n\\n⚠️  Esta acción NO se puede deshacer.')">
                    <input type="hidden" name="id" value="<%= productoId %>">
                    <input type="hidden" name="nombre" value="<%= productoNombre %>">
                    <div class="d-grid gap-2 d-md-flex justify-content-md-start">
                        <button type="submit" class="btn btn-danger btn-lg">
                            <i class="fas fa-bomb"></i> Eliminar Producto y Todas las Relaciones
                        </button>
                        <a href="productos.jsp" class="btn btn-secondary btn-lg">
                            <i class="fas fa-times"></i> Cancelar
                        </a>
                    </div>
                </form>
            <%
            } else {
            %>
                <div class="alert alert-success mt-3">
                    <h5><i class="fas fa-check-circle"></i> No se encontraron relaciones</h5>
                    <p class="mb-0">El producto no tiene registros relacionados. Puedes eliminarlo directamente.</p>
                </div>
                
                <form action="eliminarProductoDirecto.jsp" method="post"
                      onsubmit="return confirm('¿Está seguro de eliminar el producto \\'<%= productoNombre %>\\'?')">
                    <input type="hidden" name="id" value="<%= productoId %>">
                    <input type="hidden" name="nombre" value="<%= productoNombre %>">
                    <div class="d-grid gap-2 d-md-flex justify-content-md-start">
                        <button type="submit" class="btn btn-success btn-lg">
                            <i class="fas fa-trash"></i> Eliminar Producto
                        </button>
                        <a href="productos.jsp" class="btn btn-secondary btn-lg">
                            <i class="fas fa-times"></i> Cancelar
                        </a>
                    </div>
                </form>
            <%
            }
            %>
        </div>
    </div>

    <%
    } catch (Exception e) {
    %>
        <div class="alert alert-danger">
            <h5><i class="fas fa-exclamation-circle"></i> Error de conexión</h5>
            <p class="mb-0"><%= e.getMessage() %></p>
        </div>
    <%
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
    %>
    
    <div class="mt-4">
        <div class="card">
            <div class="card-header bg-light">
                <i class="fas fa-info-circle"></i> Información
            </div>
            <div class="card-body">
                <h6>¿Por qué no puedo eliminar directamente?</h6>
                <p class="mb-2">El producto tiene registros en otras tablas debido a:</p>
                <ul class="mb-0">
                    <li><strong>Ventas realizadas:</strong> Registros en <code>detalle_ventas</code></li>
                    <li><strong>Movimientos de inventario:</strong> Registros en <code>movimientos_inventario</code></li>
                </ul>
                <p class="mt-2 mb-0 text-muted"><small>Estas relaciones mantienen la integridad de los datos históricos de tu negocio.</small></p>
            </div>
        </div>
    </div>
</div>
</body>
</html>