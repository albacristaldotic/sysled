<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String id = request.getParameter("id");
    
    if (id == null || id.isEmpty()) {
        out.println("<div class='alert alert-danger'>ID de producto no especificado</div>");
        return;
    }
    
    Connection conn = null;
    try {
        // Conexión directa como en inventario.jsp
        Class.forName("org.postgresql.Driver");
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String user = "postgres";
        String password = "123";
        conn = DriverManager.getConnection(url, user, password);
        
        String sql = "SELECT p.*, c.nombre as categoria_nombre " +
                    "FROM productos p " +
                    "LEFT JOIN categorias c ON p.categoria_id = c.id " +
                    "WHERE p.id = ?";
        
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, Integer.parseInt(id));
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    int cantidad = rs.getInt("cantidad");
                    String estado = "";
                    String badgeClass = "";
                    
                    if (cantidad == 0) {
                        estado = "Sin Stock";
                        badgeClass = "danger";
                    } else if (cantidad <= 5) {
                        estado = "Stock Bajo";
                        badgeClass = "warning";
                    } else {
                        estado = "Stock Óptimo";
                        badgeClass = "success";
                    }
%>
<div class="row">
    <div class="col-md-8">
        <h4 class="text-primary mb-3">
            <i class="fas fa-box me-2"></i><%= rs.getString("nombre") %>
        </h4>
    </div>
    <div class="col-md-4 text-end">
        <span class="badge bg-<%= badgeClass %> fs-6"><%= estado %></span>
    </div>
</div>

<div class="row">
    <div class="col-md-6">
        <div class="card mb-3">
            <div class="card-header bg-light">
                <h6 class="mb-0"><i class="fas fa-info-circle me-2"></i>Información Básica</h6>
            </div>
            <div class="card-body">
                <table class="table table-sm table-borderless">
                    <tr>
                        <th width="40%">Código:</th>
                        <td><strong class="text-primary"><%= rs.getString("codigo") %></strong></td>
                    </tr>
                    <tr>
                        <th>Categoría:</th>
                        <td>
                            <span class="badge bg-secondary">
                                <%= rs.getString("categoria_nombre") != null ? rs.getString("categoria_nombre") : "Sin categoría" %>
                            </span>
                        </td>
                    </tr>
                    <tr>
                        <th>Precio:</th>
                        <td class="fw-bold text-success">Gs. <%= String.format("%,.0f", rs.getDouble("precio")) %></td>
                    </tr>
                    <tr>
                        <th>Stock Actual:</th>
                        <td>
                            <span class="fw-bold fs-5 <%= cantidad == 0 ? "text-danger" : (cantidad <= 5 ? "text-warning" : "text-success") %>">
                                <%= cantidad %> unidades
                            </span>
                        </td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
    
    <div class="col-md-6">
        <div class="card">
            <div class="card-header bg-light">
                <h6 class="mb-0"><i class="fas fa-file-alt me-2"></i>Descripción</h6>
            </div>
            <div class="card-body">
                <% 
                    String descripcion = rs.getString("descripcion");
                    if (descripcion != null && !descripcion.trim().isEmpty()) { 
                %>
                    <p class="mb-0"><%= descripcion %></p>
                <% } else { %>
                    <p class="text-muted fst-italic mb-0">No hay descripción disponible para este producto.</p>
                <% } %>
            </div>
        </div>
    </div>
</div>

<!-- Información adicional -->
<div class="row mt-3">
    <div class="col-12">
        <div class="card">
            <div class="card-header bg-light">
                <h6 class="mb-0"><i class="fas fa-chart-bar me-2"></i>Estado del Inventario</h6>
            </div>
            <div class="card-body">
                <div class="progress mb-2" style="height: 25px;">
                    <%
                        int maxStock = Math.max(cantidad, 10); // Para calcular el porcentaje
                        int porcentaje = (int) ((cantidad * 100.0) / maxStock);
                        String progressClass = "bg-danger";
                        if (cantidad > 5) progressClass = "bg-success";
                        else if (cantidad > 0) progressClass = "bg-warning";
                    %>
                    <div class="progress-bar <%= progressClass %> progress-bar-striped" 
                         role="progressbar" 
                         style="width: <%= porcentaje %>%"
                         aria-valuenow="<%= cantidad %>" 
                         aria-valuemin="0" 
                         aria-valuemax="<%= maxStock %>">
                        <%= cantidad %> unidades
                    </div>
                </div>
                <div class="row text-center">
                    <div class="col-4">
                        <small class="text-muted">Mínimo: 0</small>
                    </div>
                    <div class="col-4">
                        <small class="text-muted">Actual: <%= cantidad %></small>
                    </div>
                    <div class="col-4">
                        <small class="text-muted">Óptimo: 6+</small>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="row mt-3">
    <div class="col-12 text-center">
        <button type="button" class="btn btn-primary me-2" 
                onclick="ajustarStock(<%= rs.getInt("id") %>, '<%= rs.getString("nombre") %>')">
            <i class="fas fa-exchange-alt me-1"></i>Ajustar Stock
        </button>
        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
            <i class="fas fa-times me-1"></i>Cerrar
        </button>
    </div>
</div>
<%
                } else {
                    out.println("<div class='alert alert-danger text-center'><i class='fas fa-exclamation-triangle me-2'></i>Producto no encontrado</div>");
                }
            }
        }
    } catch (Exception e) {
        out.println("<div class='alert alert-danger text-center'>");
        out.println("<i class='fas fa-exclamation-triangle me-2'></i>Error al cargar los detalles del producto<br>");
        out.println("<small>" + e.getMessage() + "</small>");
        out.println("</div>");
        e.printStackTrace();
    } finally {
        if (conn != null) {
            try { 
                conn.close(); 
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
%>