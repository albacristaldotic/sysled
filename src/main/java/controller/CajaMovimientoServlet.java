package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CajaMovimientoServlet")
public class CajaMovimientoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = (Connection) getServletContext().getAttribute("conn");

        String cajaIdStr = request.getParameter("caja_id");
        String tipo = request.getParameter("tipo"); // ingreso o egreso
        String montoStr = request.getParameter("monto");
        String concepto = request.getParameter("concepto");
        String userIdStr = request.getParameter("user_id");

        if (conn == null) {
            out.print("{\"status\":\"error\",\"message\":\"Sin conexión a la base de datos\"}");
            return;
        }

        try {
            int cajaId = Integer.parseInt(cajaIdStr);
            double monto = Double.parseDouble(montoStr);
            int userId = Integer.parseInt(userIdStr);

            // Obtener saldo actual
            String getSaldo = "SELECT saldo_actual FROM cajas WHERE id = ?";
            PreparedStatement saldoStmt = conn.prepareStatement(getSaldo);
            saldoStmt.setInt(1, cajaId);
            ResultSet rs = saldoStmt.executeQuery();

            if (!rs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"Caja no encontrada\"}");
                return;
            }

            double saldoAnterior = rs.getDouble("saldo_actual");
            double saldoPosterior = tipo.equals("ingreso") ? saldoAnterior + monto : saldoAnterior - monto;

            // Insertar movimiento
            String insertMov = "INSERT INTO caja_movimientos (caja_id, tipo, monto, concepto, saldo_anterior, saldo_posterior, user_id, created_at) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, NOW())";
            PreparedStatement movStmt = conn.prepareStatement(insertMov);
            movStmt.setInt(1, cajaId);
            movStmt.setString(2, tipo);
            movStmt.setDouble(3, monto);
            movStmt.setString(4, concepto);
            movStmt.setDouble(5, saldoAnterior);
            movStmt.setDouble(6, saldoPosterior);
            movStmt.setInt(7, userId);
            movStmt.executeUpdate();

            // Actualizar caja
            String updateCaja = "UPDATE cajas SET saldo_actual = ?, total_ventas = total_ventas + ?, updated_at = NOW() WHERE id = ?";
            PreparedStatement updateStmt = conn.prepareStatement(updateCaja);
            updateStmt.setDouble(1, saldoPosterior);
            updateStmt.setDouble(2, tipo.equals("ingreso") ? monto : 0);
            updateStmt.setInt(3, cajaId);
            updateStmt.executeUpdate();

            out.print("{\"status\":\"success\",\"message\":\"Movimiento registrado correctamente\"}");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}
