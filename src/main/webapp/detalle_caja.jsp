<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal, java.text.SimpleDateFormat" %>
<%
// Usar tu conexión pool existente
Connection conn = (Connection) application.getAttribute("conn");
if (conn == null) {
    response.sendRedirect("conexion.jsp");
    return;
}

String cajaIdStr = request.getParameter("id");
if (cajaIdStr == null) {
    response.sendRedirect("cajas.jsp");
    return;
}

int cajaId = Integer.parseInt(cajaIdStr);
Integer userId = (Integer) session.getAttribute("user_id");

if (userId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// Procesar acciones
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");
    
    try {
        if ("venta".equals(action)) {
            BigDecimal monto = new BigDecimal(request.getParameter("monto"));
            
            // Usar transacción
            conn.setAutoCommit(false);
            
            // 1. Obtener saldo actual
            String sqlSaldo = "SELECT saldo_actual FROM cajas WHERE id = ? AND estado = 'abierta'";
            PreparedStatement pstmt = conn.prepareStatement(sqlSaldo);
            pstmt.setInt(1, cajaId);
            ResultSet rs = pstmt.executeQuery();
            
            if (!rs.next()) {
                session.setAttribute("error", "Caja no encontrada o cerrada");
                response.sendRedirect("detalle_caja.jsp?id=" + cajaId);
                return;
            }
            
            BigDecimal saldoAnterior = rs.getBigDecimal("saldo_actual");
            BigDecimal nuevoSaldo = saldoAnterior.add(monto);
            rs.close();
            pstmt.close();
            
            // 2. Actualizar caja
            String sqlUpdate = "UPDATE cajas SET saldo_actual = ?, total_ventas = total_ventas + ?, updated_at = NOW() " +
                             "WHERE id = ?";
            pstmt = conn.prepareStatement(sqlUpdate);
            pstmt.setBigDecimal(1, nuevoSaldo);
            pstmt.setBigDecimal(2, monto);
            pstmt.setInt(3, cajaId);
            pstmt.executeUpdate();
            pstmt.close();
            
            // 3. Registrar movimiento
            String sqlMov = "INSERT INTO caja_movimientos (caja_id, tipo, monto, concepto, " +
                           "saldo_anterior, saldo_posterior, user_id) " +
                           "VALUES (?, 'ingreso', ?, 'Venta registrada', ?, ?, ?)";
            pstmt = conn.prepareStatement(sqlMov);
            pstmt.setInt(1, cajaId);
            pstmt.setBigDecimal(2, monto);
            pstmt.setBigDecimal(3, saldoAnterior);
            pstmt.setBigDecimal(4, nuevoSaldo);
            pstmt.setInt(5, userId);
            pstmt.executeUpdate();
            pstmt.close();
            
            conn.commit();
            session.setAttribute("success", "Venta registrada correctamente");
            
        } else if ("retirar".equals(action)) {
            BigDecimal monto = new BigDecimal(request.getParameter("monto"));
            String concepto = request.getParameter("concepto");
            
            // Usar transacción
            conn.setAutoCommit(false);
            
            // 1. Obtener saldo actual
            String sqlSaldo = "SELECT saldo_actual FROM cajas WHERE id = ? AND estado = 'abierta'";
            PreparedStatement pstmt = conn.prepareStatement(sqlSaldo);
            pstmt.setInt(1, cajaId);
            ResultSet rs = pstmt.executeQuery();
            
            if (!rs.next()) {
                session.setAttribute("error", "Caja no encontrada o cerrada");
                response.sendRedirect("detalle_caja.jsp?id=" + cajaId);
                return;
            }
            
            BigDecimal saldoAnterior = rs.getBigDecimal("saldo_actual");
            if (saldoAnterior.compareTo(monto) < 0) {
                session.setAttribute("error", "Saldo insuficiente");
                response.sendRedirect("detalle_caja.jsp?id=" + cajaId);
                return;
            }
            
            BigDecimal nuevoSaldo = saldoAnterior.subtract(monto);
            rs.close();
            pstmt.close();
            
            // 2. Actualizar caja
            String sqlUpdate = "UPDATE cajas SET saldo_actual = ?, updated_at = NOW() WHERE id = ?";
            pstmt = conn.prepareStatement(sqlUpdate);
            pstmt.setBigDecimal(1, nuevoSaldo);
            pstmt.setInt(2, cajaId);
            pstmt.executeUpdate();
            pstmt.close();
            
            // 3. Registrar movimiento
            String sqlMov = "INSERT INTO caja_movimientos (caja_id, tipo, monto, concepto, " +
                           "saldo_anterior, saldo_posterior, user_id) " +
                           "VALUES (?, 'egreso', ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sqlMov);
            pstmt.setInt(1, cajaId);
            pstmt.setBigDecimal(2, monto);
            pstmt.setString(3, concepto);
            pstmt.setBigDecimal(4, saldoAnterior);
            pstmt.setBigDecimal(5, nuevoSaldo);
            pstmt.setInt(6, userId);
            pstmt.executeUpdate();
            pstmt.close();
            
            conn.commit();
            session.setAttribute("success", "Efectivo retirado correctamente");
        }
        
    } catch (Exception e) {
        try { conn.rollback(); } catch (SQLException ex) {}
        session.setAttribute("error", "Error: " + e.getMessage());
    } finally {
        try { conn.setAutoCommit(true); } catch (SQLException ex) {}
    }
    response.sendRedirect("detalle_caja.jsp?id=" + cajaId);
    return;
}

// Obtener datos de la caja
Map<String, Object> caja = new HashMap<>();
List<Map<String, Object>> movimientos = new ArrayList<>();
SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");

try {
    // Obtener caja
    String sqlCaja = "SELECT c.*, u.nombre as user_name FROM cajas c " +
                    "LEFT JOIN usuarios u ON c.user_id = u.id WHERE c.id = ?";
    PreparedStatement pstmt = conn.prepareStatement(sqlCaja);
    pstmt.setInt(1, cajaId);
    ResultSet rs = pstmt.executeQuery();
    
    if (rs.next()) {
        caja.put("id", rs.getInt("id"));
        caja.put("nombre", rs.getString("nombre"));
        caja.put("estado", rs.getString("estado"));
        caja.put("saldo_inicial", rs.getBigDecimal("saldo_inicial"));
        caja.put("saldo_actual", rs.getBigDecimal("saldo_actual"));
        caja.put("total_ventas", rs.getBigDecimal("total_ventas"));
        caja.put("user_name", rs.getString("user_name"));
        caja.put("fecha_apertura", rs.getTimestamp("fecha_apertura"));
        caja.put("fecha_cierre", rs.getTimestamp("fecha_cierre"));
        caja.put("observaciones", rs.getString("observaciones"));
    } else {
        session.setAttribute("error", "Caja no encontrada");
        response.sendRedirect("cajas.jsp");
        return;
    }
    rs.close();
    pstmt.close();
    
    // Obtener movimientos
    String sqlMov = "SELECT cm.*, u.nombre as user_name FROM caja_movimientos cm " +
                   "LEFT JOIN usuarios u ON cm.user_id = u.id " +
                   "WHERE cm.caja_id = ? ORDER BY cm.created_at DESC";
    pstmt = conn.prepareStatement(sqlMov);
    pstmt.setInt(1, cajaId);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> mov = new HashMap<>();
        mov.put("fecha", rs.getTimestamp("created_at"));
        mov.put("tipo", rs.getString("tipo"));
        mov.put("monto", rs.getBigDecimal("monto"));
        mov.put("concepto", rs.getString("concepto"));
        mov.put("user_name", rs.getString("user_name"));
        mov.put("saldo_anterior", rs.getBigDecimal("saldo_anterior"));
        mov.put("saldo_posterior", rs.getBigDecimal("saldo_posterior"));
        movimientos.add(mov);
    }
    rs.close();
    pstmt.close();
    
} catch (Exception e) {
    session.setAttribute("error", "Error al cargar datos: " + e.getMessage());
}
%>
<!DOCTYPE html>
<html>
<head>
    <title>Detalle de Caja - <%= caja.get("nombre") %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .badge-success { background-color: #28a745; }
        .badge-secondary { background-color: #6c757d; }
        .badge-danger { background-color: #dc3545; }
    </style>
</head>
<body>
<div class="container mt-4">
    <h1>Detalle de Caja: <%= caja.get("nombre") %></h1>
    
    <%-- Mensajes --%>
    <% if (session.getAttribute("success") != null) { %>
        <div class="alert alert-success"><%= session.getAttribute("success") %></div>
        <% session.removeAttribute("success"); %>
    <% } %>
    <% if (session.getAttribute("error") != null) { %>
        <div class="alert alert-danger"><%= session.getAttribute("error") %></div>
        <% session.removeAttribute("error"); %>
    <% } %>

    <div class="row">
        <div class="col-md-6">
            <div class="card">
                <div class="card-header">Información General</div>
                <div class="card-body">
                    <p><strong>Estado:</strong> 
                        <span class="badge <%= "abierta".equals(caja.get("estado")) ? "badge-success" : "badge-secondary" %>">
                            <%= caja.get("estado") %>
                        </span>
                    </p>
                    <p><strong>Funcionario:</strong> <%= caja.get("user_name") %></p>
                    <p><strong>Saldo Inicial:</strong> $<%= String.format("%,.2f", caja.get("saldo_inicial")) %></p>
                    <p><strong>Saldo Actual:</strong> $<%= String.format("%,.2f", caja.get("saldo_actual")) %></p>
                    <p><strong>Total Ventas:</strong> $<%= String.format("%,.2f", caja.get("total_ventas")) %></p>
                    <p><strong>Fecha Apertura:</strong> 
                        <% if (caja.get("fecha_apertura") != null) { %>
                            <%= sdf.format(caja.get("fecha_apertura")) %>
                        <% } %>
                    </p>
                    <% if (caja.get("fecha_cierre") != null) { %>
                        <p><strong>Fecha Cierre:</strong> <%= sdf.format(caja.get("fecha_cierre")) %></p>
                    <% } %>
                    <% if (caja.get("observaciones") != null) { %>
                        <p><strong>Observaciones:</strong> <%= caja.get("observaciones") %></p>
                    <% } %>
                </div>
            </div>
        </div>
        
        <div class="col-md-6">
            <% if ("abierta".equals(caja.get("estado"))) { %>
                <div class="card">
                    <div class="card-header">Acciones</div>
                    <div class="card-body">
                        <form action="detalle_caja.jsp?id=<%= cajaId %>" method="post" class="mb-3">
                            <input type="hidden" name="action" value="venta">
                            <div class="mb-3">
                                <label class="form-label">Agregar Venta</label>
                                <input type="number" step="0.01" name="monto" class="form-control" 
                                       placeholder="Monto" required min="0.01">
                            </div>
                            <button type="submit" class="btn btn-success">Registrar Venta</button>
                        </form>
                        
                        <form action="detalle_caja.jsp?id=<%= cajaId %>" method="post">
                            <input type="hidden" name="action" value="retirar">
                            <div class="mb-3">
                                <label class="form-label">Retirar Efectivo</label>
                                <input type="number" step="0.01" name="monto" class="form-control" 
                                       placeholder="Monto" required min="0.01">
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Concepto</label>
                                <input type="text" name="concepto" class="form-control" 
                                       placeholder="Motivo del retiro" required>
                            </div>
                            <button type="submit" class="btn btn-warning">Retirar Efectivo</button>
                        </form>
                    </div>
                </div>
            <% } %>
        </div>
    </div>
    
    <%-- Tabla de movimientos --%>
    <div class="card mt-4">
        <div class="card-header">
            <h5>Movimientos de Caja</h5>
        </div>
        <div class="card-body">
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>Fecha</th>
                        <th>Tipo</th>
                        <th>Monto</th>
                        <th>Concepto</th>
                        <th>Usuario</th>
                        <th>Saldo Anterior</th>
                        <th>Saldo Posterior</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Map<String, Object> mov : movimientos) { %>
                    <tr>
                        <td><%= sdf.format(mov.get("fecha")) %></td>
                        <td>
                            <span class="badge <%= "ingreso".equals(mov.get("tipo")) ? "badge-success" : "badge-danger" %>">
                                <%= mov.get("tipo") %>
                            </span>
                        </td>
                        <td>$<%= String.format("%,.2f", mov.get("monto")) %></td>
                        <td><%= mov.get("concepto") %></td>
                        <td><%= mov.get("user_name") %></td>
                        <td>$<%= String.format("%,.2f", mov.get("saldo_anterior")) %></td>
                        <td>$<%= String.format("%,.2f", mov.get("saldo_posterior")) %></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
    
    <a href="cajas.jsp" class="btn btn-secondary mt-3">Volver a Lista</a>
</div>
</body>
</html>