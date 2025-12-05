package Servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import net.sf.jasperreports.engine.JasperCompileManager;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;

@WebServlet("/GenerarFactura")
public class GenerarFactura extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idVenta = request.getParameter("id");
        if (idVenta == null) idVenta = "23";

        Connection conn = null;
        try {
            // Conexión a la base de datos
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                    "jdbc:postgresql://localhost:5432/casa_led_abm",
                    "postgres", "123");

            // Parámetros
            Map<String, Object> params = new HashMap<>();
            params.put("cod", Integer.parseInt(idVenta));
            params.put("SUBREPORT_DIR", getServletContext().getRealPath("/reportes/") + "/");

            // Rutas de los reportes .jrxml
            String mainReportJRXML = getServletContext().getRealPath("/reportes/prueba.jrxml");
            String subReportJRXML = getServletContext().getRealPath("/reportes/detalleventa.jrxml");

            // ✅ Compilar subreporte primero, luego el principal
            String subReportJASPER = subReportJRXML.replace(".jrxml", ".jasper");
            JasperCompileManager.compileReportToFile(subReportJRXML, subReportJASPER);

            String mainReportJASPER = mainReportJRXML.replace(".jrxml", ".jasper");
            JasperCompileManager.compileReportToFile(mainReportJRXML, mainReportJASPER);

            // Llenar el reporte principal
            JasperPrint jasperPrint = JasperFillManager.fillReport(mainReportJASPER, params, conn);

            // Enviar PDF al navegador
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=factura_" + idVenta + ".pdf");
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Error al generar factura: " + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }
    }
}
