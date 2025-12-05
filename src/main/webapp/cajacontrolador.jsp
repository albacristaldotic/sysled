<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
String accion = request.getParameter("accion");

if("estado".equals(accion)){
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM cajas WHERE estado='abierta' LIMIT 1");
    ResultSet rs = ps.executeQuery();
    if(rs.next()){
        out.println("<h5>Caja: "+rs.getString("nombre")+"</h5>");
        out.println("<p><b>Saldo actual:</b> "+rs.getDouble("saldo_actual")+"</p>");
        out.println("<p><b>Estado:</b> "+rs.getString("estado")+"</p>");
    } else {
        out.println("<div class='alert alert-warning'>No hay caja abierta</div>");
    }
    rs.close(); ps.close();
}

else if("movimientos".equals(accion)){
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM caja_movimientos ORDER BY created_at DESC LIMIT 20");
    ResultSet rs = ps.executeQuery();
    while(rs.next()){
        out.println("<tr>");
        out.println("<td>"+rs.getInt("id")+"</td>");
        out.println("<td>"+rs.getString("tipo")+"</td>");
        out.println("<td>"+rs.getDouble("monto")+"</td>");
        out.println("<td>"+rs.getString("concepto")+"</td>");
        out.println("<td>"+rs.getDouble("saldo_anterior")+"</td>");
        out.println("<td>"+rs.getDouble("saldo_posterior")+"</td>");
        out.println("<td>"+rs.getTimestamp("created_at")+"</td>");
        out.println("</tr>");
    }
    rs.close(); ps.close();
}

else if("apertura".equals(accion)){
    // abrir caja (ejemplo rápido, podés adaptarlo a tu login)
    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO caja_movimientos(caja_id,tipo,monto,concepto,saldo_anterior,saldo_posterior,user_id,created_at) " +
        "VALUES(1,'apertura',0,'Apertura manual',0,0,1,now())");
    ps.executeUpdate();
    ps.close();
    conn.prepareStatement("UPDATE cajas SET estado='abierta', fecha_apertura=now() WHERE id=1").executeUpdate();
}

else if("cierre".equals(accion)){
    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO caja_movimientos(caja_id,tipo,monto,concepto,saldo_anterior,saldo_posterior,user_id,created_at) " +
        "VALUES(1,'cierre',0,'Cierre de caja',(SELECT saldo_actual FROM cajas WHERE id=1),(SELECT saldo_actual FROM cajas WHERE id=1),1,now())");
    ps.executeUpdate();
    ps.close();
    conn.prepareStatement("UPDATE cajas SET estado='cerrada', fecha_cierre=now() WHERE id=1").executeUpdate();
}

else if("movimiento".equals(accion)){
    String tipo = request.getParameter("tipo");
    double monto = Double.parseDouble(request.getParameter("monto"));
    String concepto = request.getParameter("concepto");

    double saldoAnterior=0, saldoPosterior=0;
    Statement st = conn.createStatement();
    ResultSet rs = st.executeQuery("SELECT saldo_actual FROM cajas WHERE id=1");
    if(rs.next()) saldoAnterior = rs.getDouble(1);
    rs.close();

    if("ingreso".equals(tipo)) saldoPosterior = saldoAnterior + monto;
    else saldoPosterior = saldoAnterior - monto;

    PreparedStatement ps = conn.prepareStatement(
        "INSERT INTO caja_movimientos(caja_id,tipo,monto,concepto,saldo_anterior,saldo_posterior,user_id,created_at) " +
        "VALUES(1,?,?,?,?,?,?,now())");
    ps.setString(1,tipo);
    ps.setDouble(2,monto);
    ps.setString(3,concepto);
    ps.setDouble(4,saldoAnterior);
    ps.setDouble(5,saldoPosterior);
    ps.setInt(6,1); // user_id fijo por ahora
    ps.executeUpdate();
    ps.close();

    PreparedStatement ps2 = conn.prepareStatement("UPDATE cajas SET saldo_actual=? WHERE id=1");
    ps2.setDouble(1,saldoPosterior);
    ps2.executeUpdate();
    ps2.close();
}
%>
