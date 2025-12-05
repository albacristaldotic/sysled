package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CajaAperturaServlet")
public class CajaAperturaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = (Connection) getServletContext().getAttribute("conn");

        String nombreCaja = request.getParameter("nombre");
        String observaciones = request.getParameter("observaciones");
        String saldoInicialStr = request.getParameter("saldo_inicial");
        String userIdStr = request.getParameter("user_id");

        if (conn == null) {
            out.print("{\"status\":\"error\",\"message\":\"Sin conexión a la base de datos\"}");
            return;
        }

        try {
            double saldoInicial = Double.parseDouble(saldoInicialStr);
            int userId = Integer.parseInt(userIdStr);

            // Verificar si ya hay caja abierta para el usuario
            String checkQuery = "SELECT id FROM cajas WHERE user_id = ? AND estado = 'abierta'";
            PreparedStatement checkStmt = conn.prepareStatement(checkQuery);
            checkStmt.setInt(1, userId);
            ResultSet rs = checkStmt.executeQuery();

            if (rs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"El usuario ya tiene una caja abierta.\"}");
                return;
            }

            // Insertar nueva caja
            String insertCaja = "INSERT INTO cajas (nombre, estado, saldo_inicial, saldo_actual, total_ventas, user_id, fecha_apertura, observaciones, created_at, updated_at) "
                    + "VALUES (?, 'abierta', ?, ?, 0, ?, NOW(), ?, NOW(), NOW()) RETURNING id";

            PreparedStatement ps = conn.prepareStatement(insertCaja);
            ps.setString(1, nombreCaja);
            ps.setDouble(2, saldoInicial);
            ps.setDouble(3, saldoInicial);
            ps.setInt(4, userId);
            ps.setString(5, observaciones);

            ResultSet rsCaja = ps.executeQuery();
            int cajaId = 0;
            if (rsCaja.next()) {
                cajaId = rsCaja.getInt("id");
            }

            // Registrar movimiento de apertura
            String insertMov = "INSERT INTO caja_movimientos (caja_id, tipo, monto, concepto, saldo_anterior, saldo_posterior, user_id, created_at) "
                    + "VALUES (?, 'apertura', ?, ?, 0, ?, ?, NOW())";

            PreparedStatement movStmt = conn.prepareStatement(insertMov);
            movStmt.setInt(1, cajaId);
            movStmt.setDouble(2, saldoInicial);
            movStmt.setString(3, "Apertura de caja - Funcionario ID: " + userId + " - " + observaciones);
            movStmt.setDouble(4, saldoInicial);
            movStmt.setInt(5, userId);
            movStmt.executeUpdate();

            out.print("{\"status\":\"success\",\"message\":\"Caja abierta correctamente\",\"caja_id\":" + cajaId + "}");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}
