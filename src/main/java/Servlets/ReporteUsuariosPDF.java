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

@WebServlet("/ReporteUsuariosPDF")
public class ReporteUsuariosPDF extends HttpServlet {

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
            System.out.println("ID recibido: " + id);

            String jrxmlPath;
            Map<String, Object> parameters = new HashMap<>();

            // Ruta base de tu proyecto
           String basePath = "C:/Users/User/Documents/NetBeansProjects/sysled/src/main/webapp/reportes" + java.io.File.separator;


            if (id != null && !id.isEmpty()) {
                // --- Reporte individual ---
                jrxmlPath = basePath + "reporteusuarioindividual.jrxml";
                System.out.println("Ruta JRXML individual: " + jrxmlPath);
                
                int usuarioId = Integer.parseInt(id);
                parameters.put("id_usuario", usuarioId);
                System.out.println("Parámetro id_usuario: " + usuarioId);
                response.setHeader("Content-Disposition", "inline; filename=reporteusuario_" + id + ".pdf");
            } else {
                // --- Reporte general ---
                jrxmlPath = basePath + "reporteusuarios.jrxml";
                System.out.println("Ruta JRXML general: " + jrxmlPath);
                response.setHeader("Content-Disposition", "inline; filename=reporteusuarios.pdf");
            }

            // Verificar que el archivo existe
            java.io.File file = new java.io.File(jrxmlPath);
            if (!file.exists()) {
                System.out.println("ERROR: El archivo JRXML no existe: " + jrxmlPath);
                response.getWriter().println("Error: Archivo JRXML no encontrado: " + jrxmlPath);
                return;
            }

            // 3. Compilar el JRXML
            JasperReport jasperReport = JasperCompileManager.compileReport(jrxmlPath);
            System.out.println("JRXML compilado exitosamente");

            // 4. Llenar el reporte
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
            System.out.println("Reporte llenado, número de páginas: " + jasperPrint.getPages().size());

            // 5. Exportar a PDF
            response.setContentType("application/pdf");

            JRPdfExporter exporter = new JRPdfExporter();
            exporter.setExporterInput(new SimpleExporterInput(jasperPrint));
            exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(response.getOutputStream()));
            exporter.exportReport();

            System.out.println("PDF generado exitosamente");

        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("ERROR en servlet: " + e.getMessage());
            response.getWriter().println("Error al generar el reporte: " + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
    }
}