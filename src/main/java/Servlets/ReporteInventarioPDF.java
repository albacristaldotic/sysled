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
import net.sf.jasperreports.engine.export.JRPdfExporter;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;

@WebServlet("/ReporteInventarioPDF")
public class ReporteInventarioPDF extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Connection conn = null;
        try {
            System.out.println("=== INICIANDO REPORTE INVENTARIO ===");

            // 1. Conexión a PostgreSQL
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                    "jdbc:postgresql://localhost:5432/casa_led_abm",
                    "postgres", "123");
            System.out.println("✓ Conexión a BD exitosa");

            // 2. Revisar si viene parámetro "id"
            String id = request.getParameter("id");
            System.out.println("Parámetro ID recibido: " + id);

            String jrxmlPath;
            Map<String, Object> parameters = new HashMap<>();

            if (id != null && !id.isEmpty()) {
                // --- Reporte individual ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reporteinventarioindivdual.jrxml");
                System.out.println("✓ Reporte INDIVIDUAL seleccionado");
                System.out.println("Ruta JRXML: " + jrxmlPath);

                // PARÁMETRO CORRECTO: debe ser "id_producto" (como en el JRXML)
                parameters.put("id_producto", Integer.parseInt(id));
                System.out.println("✓ Parámetro enviado: id_producto = " + id);

                // Indicar al navegador que es PDF y mostrar inline
                response.setContentType("application/pdf");
                response.setHeader("Content-Disposition", "inline; filename=reporteinventario_" + id + ".pdf");
            } else {
                // --- Reporte general ---
                jrxmlPath = getServletContext().getRealPath("/reportes/reporteinventario.jrxml");
                System.out.println("✓ Reporte GENERAL seleccionado");

                response.setContentType("application/pdf");
                response.setHeader("Content-Disposition", "inline; filename=reporteinventario.pdf");
            }

            // Verificar si el archivo existe
            java.io.File file = new java.io.File(jrxmlPath);
            System.out.println("¿Archivo JRXML existe? " + file.exists());
            if (!file.exists()) {
                throw new Exception("Archivo JRXML no encontrado: " + jrxmlPath);
            }

            // 3. Compilar el JRXML
            System.out.println("Compilando JRXML...");
            JasperReport jasperReport = JasperCompileManager.compileReport(jrxmlPath);
            System.out.println("✓ JRXML compilado exitosamente");

            // 4. Llenar el reporte
            System.out.println("Llenando reporte con parámetros: " + parameters);
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
            System.out.println("✓ Reporte llenado exitosamente");

            // 5. Exportar a PDF
            System.out.println("Exportando a PDF...");
            JRPdfExporter exporter = new JRPdfExporter();
            exporter.setExporterInput(new SimpleExporterInput(jasperPrint));
            exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(response.getOutputStream()));
            exporter.exportReport();
            System.out.println("✓ PDF generado exitosamente");
            System.out.println("=== REPORTE FINALIZADO ===");

        } catch (Exception e) {
            System.out.println("✗ ERROR: " + e.getMessage());
            e.printStackTrace();
            response.setContentType("text/html");
            response.getWriter().println("<h3>Error al generar el reporte:</h3>");
            response.getWriter().println("<pre>" + e.getMessage() + "</pre>");
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException ex) { 
                System.out.println("Error cerrando conexión: " + ex.getMessage()); 
            }
        }
    }
}