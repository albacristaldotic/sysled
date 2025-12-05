package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CajaCierreServlet")
public class CajaCierreServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        Connection conn = (Connection) getServletContext().getAttribute("conn");

        String cajaIdStr = request.getParameter("caja_id");
        String observaciones = request.getParameter("observaciones");
        String userIdStr = request.getParameter("user_id");

        if (conn == null) {
            out.print("{\"status\":\"error\",\"message\":\"Sin conexión a la base de datos\"}");
            return;
        }

        try {
            int cajaId = Integer.parseInt(cajaIdStr);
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

            double saldoActual = rs.getDouble("saldo_actual");

            // Insertar movimiento de cierre
            String insertMov = "INSERT INTO caja_movimientos (caja_id, tipo, monto, concepto, saldo_anterior, saldo_posterior, user_id, created_at) "
                    + "VALUES (?, 'cierre', 0, ?, ?, ?, ?, NOW())";
            PreparedStatement movStmt = conn.prepareStatement(insertMov);
            movStmt.setInt(1, cajaId);
            movStmt.setString(2, "Cierre de caja - " + observaciones);
            movStmt.setDouble(3, saldoActual);
            movStmt.setDouble(4, saldoActual);
            movStmt.setInt(5, userId);
            movStmt.executeUpdate();

            // Actualizar estado de la caja
            String updateCaja = "UPDATE cajas SET estado = 'cerrada', fecha_cierre = NOW(), updated_at = NOW() WHERE id = ?";
            PreparedStatement updateStmt = conn.prepareStatement(updateCaja);
            updateStmt.setInt(1, cajaId);
            updateStmt.executeUpdate();

            out.print("{\"status\":\"success\",\"message\":\"Caja cerrada correctamente\"}");

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}
