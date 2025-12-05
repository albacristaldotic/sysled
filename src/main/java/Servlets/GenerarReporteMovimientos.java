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

@WebServlet("/GenerarReporteMovimientos")
public class GenerarReporteMovimientos extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idMovimiento = request.getParameter("id");
        String tipoReporte = request.getParameter("tipo");
        
        Connection conn = null;
        try {
            // Conexión a la base de datos
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                    "jdbc:postgresql://localhost:5432/casa_led_abm",
                    "postgres", "123");

            // Parámetros
            Map<String, Object> params = new HashMap<>();
            String reportesPath = getServletContext().getRealPath("/reportes/");
            params.put("SUBREPORT_DIR", reportesPath + "/");

            String reporteJRXML;
            String reporteJASPER;
            String nombreArchivo;
            
            System.out.println("=== INICIANDO GENERACIÓN DE REPORTE ===");
            System.out.println("Tipo de reporte: " + tipoReporte);
            System.out.println("ID Movimiento: " + idMovimiento);

            if ("individual".equals(tipoReporte) && idMovimiento != null) {
                // Reporte individual de movimiento - usa el parámetro "cod"
                params.put("cod", Integer.parseInt(idMovimiento));  // CAMBIO IMPORTANTE: "cod" en lugar de "movimiento_id"
                reporteJRXML = reportesPath + "reportemovimientoindividual.jrxml";
                reporteJASPER = reportesPath + "reportemovimientoindividual.jasper";
                nombreArchivo = "movimiento_" + idMovimiento + ".pdf";
                System.out.println("Reporte individual - ID: " + idMovimiento);
                System.out.println("Parámetro cod: " + params.get("cod"));
            } else {
                // Reporte general de movimientos
                reporteJRXML = reportesPath + "reportemovimiento.jrxml";
                reporteJASPER = reportesPath + "reportemovimiento.jasper";
                nombreArchivo = "reporte_movimientos_general.pdf";
                System.out.println("Reporte general");
            }

            // Verificar archivos
            java.io.File archivoJasper = new java.io.File(reporteJASPER);
            java.io.File archivoJrxml = new java.io.File(reporteJRXML);
            
            System.out.println("¿Existe .jasper? " + archivoJasper.exists());
            System.out.println("¿Existe .jrxml? " + archivoJrxml.exists());

            String reportePath;
            if (archivoJasper.exists()) {
                reportePath = reporteJASPER;
                System.out.println("Usando archivo .jasper existente");
            } else if (archivoJrxml.exists()) {
                System.out.println("Compilando desde .jrxml...");
                JasperCompileManager.compileReportToFile(reporteJRXML, reporteJASPER);
                reportePath = reporteJASPER;
                System.out.println("Compilación exitosa");
            } else {
                throw new Exception("No se encontró ningún archivo de reporte");
            }

            System.out.println("Ruta final del reporte: " + reportePath);
            System.out.println("Parámetros: " + params);

            // Llenar el reporte
            System.out.println("Llenando reporte con datos...");
            JasperPrint jasperPrint = JasperFillManager.fillReport(reportePath, params, conn);
            System.out.println("Reporte llenado exitosamente");
            System.out.println("Número de páginas: " + (jasperPrint != null ? jasperPrint.getPages().size() : 0));

            // Enviar PDF al navegador
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=" + nombreArchivo);
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
            System.out.println("PDF enviado al navegador");

        } catch (Exception e) {
            e.printStackTrace();
            System.out.println("ERROR: " + e.getMessage());
            response.sendError(500, "Error al generar reporte: " + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }
    }
}