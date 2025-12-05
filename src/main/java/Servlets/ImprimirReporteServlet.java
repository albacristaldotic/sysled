package Servlets;

import java.io.IOException;
import java.sql.Connection;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.ServletOutputStream;

import net.sf.jasperreports.engine.*;
import net.sf.jasperreports.engine.export.JRPdfExporter;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;

@WebServlet("/ImprimirReporteServlet")
public class ImprimirReporteServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idVenta = request.getParameter("idVenta");
        Connection conn = (Connection) getServletContext().getAttribute("conn");
        
        try {
            // Ruta al archivo JRXML
            String reportPath = getServletContext().getRealPath("/reportes/prueba.jrxml");
            
            JasperReport jasperReport = JasperCompileManager.compileReport(reportPath);
            
            // Parámetros para el reporte
            Map<String, Object> parameters = new HashMap<>();
            parameters.put("idVenta", Integer.parseInt(idVenta));
            
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
            
            // Generar PDF
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=reporte_venta.pdf");
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error al generar reporte: " + e.getMessage());
        }
    }
}
