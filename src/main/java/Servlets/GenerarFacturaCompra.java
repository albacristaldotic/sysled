package Servlets;


import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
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
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.util.JRLoader;

@WebServlet("/GenerarFacturaCompra")
public class GenerarFacturaCompra extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Usar el parámetro "cod" en lugar de "id"
        String idCompra = request.getParameter("cod");
        
        if (idCompra == null || idCompra.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID de compra no especificado");
            return;
        }
        
        Connection conn = null;
        try {
            conn = (Connection) getServletContext().getAttribute("conn");
            if (conn == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "No hay conexión a la base de datos");
                return;
            }
            
            // Ruta de reportes
            String reportPath = getServletContext().getRealPath("/WEB-INF/reportes/");
            String compiledPath = getServletContext().getRealPath("/WEB-INF/reportes/compilados/");
            
            // Crear directorio si no existe
            new File(compiledPath).mkdirs();
            
            // Compilar reportes
            String mainReportSource = reportPath + "/compras.jrxml";
            String compiledMainReport = compiledPath + "/compras.jasper";
            
            JasperReport jasperReport;
            if (!new File(compiledMainReport).exists()) {
                jasperReport = JasperCompileManager.compileReport(mainReportSource);
                JasperCompileManager.compileReportToFile(mainReportSource, compiledMainReport);
            } else {
                jasperReport = (JasperReport) JRLoader.loadObjectFromFile(compiledMainReport);
            }
            
            // Parámetros - usar "cod" en lugar de "ID_COMPRA"
            Map<String, Object> parameters = new HashMap<>();
            parameters.put("cod", Integer.parseInt(idCompra));  // ← Cambio aquí
            parameters.put("SUBREPORT_DIR", compiledPath + "/");
            
            // Generar PDF
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
            
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=compra_" + idCompra + ".pdf");
            
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("text/html");
            PrintWriter out = response.getWriter();
            out.println("<html><body>");
            out.println("<h3>Error al generar el reporte</h3>");
            out.println("<p>" + e.getMessage() + "</p>");
            out.println("<button onclick='window.close()'>Cerrar</button>");
            out.println("</body></html>");
        }
    }
}