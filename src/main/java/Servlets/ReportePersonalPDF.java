package Servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import net.sf.jasperreports.engine.JasperCompileManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;
import net.sf.jasperreports.engine.export.JRPdfExporter;

@WebServlet("/ReportePersonalPDF")
public class ReportePersonalPDF extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;
        try {
            // 1. Conexión a PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                "jdbc:postgresql://localhost:5432/casa_led_abm",
                "postgres", "123");

            // 2. Revisar si viene parámetro "id"
            String id = request.getParameter("id");

            String jrxmlPath;
            Map<String, Object> parameters = new HashMap<>();

            if (id != null && !id.isEmpty()) {
                // --- Reporte individual ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reportepersonalindividual.jrxml");
                // CORRECCIÓN: Usar el nombre correcto del parámetro que espera el JRXML
                parameters.put("id_personal", Integer.parseInt(id));
                response.setHeader("Content-Disposition", "inline; filename=reportepersonal_" + id + ".pdf");
            } else {
                // --- Reporte general ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reportepersonal.jrxml");
                response.setHeader("Content-Disposition", "inline; filename=reportepersonal.pdf");
            }

            // 3. Compilar el JRXML
            JasperReport jasperReport = JasperCompileManager.compileReport(jrxmlPath);

            // 4. Llenar el reporte
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);

            // 5. Exportar a PDF
            response.setContentType("application/pdf");

            JRPdfExporter exporter = new JRPdfExporter();
            exporter.setExporterInput(new SimpleExporterInput(jasperPrint));
            exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(response.getOutputStream()));
            exporter.exportReport();

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error al generar el reporte: " + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
    }
}