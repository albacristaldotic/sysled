package Servlets;

import java.io.IOException;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import net.sf.jasperreports.engine.*;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;
import net.sf.jasperreports.engine.export.JRPdfExporter;

@WebServlet("/ReporteProveedoresPDF")
public class ReporteProveedoresPDF extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;

        try {
            // 1️⃣ Conexión a PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                "jdbc:postgresql://localhost:5432/casa_led_abm",
                "postgres", "123"
            );

            // 2️⃣ Obtener parámetro "id"
            String id = request.getParameter("id");

            String jrxmlPath;
            Map<String, Object> parameters = new HashMap<>();

            if (id != null && !id.isEmpty()) {
                // --- Reporte individual ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reporteproveedorindividual.jrxml");
                parameters.put("id_proveedor", Integer.parseInt(id));
                response.setHeader("Content-Disposition", "inline; filename=reporteproveedor_" + id + ".pdf");
            } else {
                // --- Reporte general ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reporteproveedor.jrxml");
                response.setHeader("Content-Disposition", "inline; filename=reporteproveedores.pdf");
            }

            // 3️⃣ Compilar el JRXML
            JasperReport jasperReport = JasperCompileManager.compileReport(jrxmlPath);

            // 4️⃣ Llenar el reporte
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);

            // 5️⃣ Exportar a PDF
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
