<%@ page contentType="application/pdf" %>
<%@ page import="net.sf.jasperreports.engine.*" %>
<%@ page import="net.sf.jasperreports.engine.util.JRLoader" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    String idCompra = request.getParameter("id");
    Connection conn = null;
    
    try {
        if (idCompra == null || idCompra.trim().isEmpty()) {
            throw new Exception("El parámetro 'id' es requerido");
        }
        
        response.setHeader("Content-Disposition", "inline; filename=factura_compra_" + idCompra + ".pdf");
        
        String driver = "org.postgresql.Driver";
        String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
        String usuario = "postgres";
        String clave = "123";
        
        Class.forName(driver);
        conn = DriverManager.getConnection(url, usuario, clave);
        
        String reportPath = application.getRealPath("/reportes/compra.jasper");
        JasperReport jasperReport = (JasperReport) JRLoader.loadObjectFromFile(reportPath);
        
        // Pasar como "cod" que es lo que espera el reporte
        Map<String, Object> parameters = new HashMap<>();
        parameters.put("cod", Integer.parseInt(idCompra));
        
        JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
        JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
        
    } catch (Exception e) {
        e.printStackTrace();
        response.setContentType("text/html");
        out.println("<h3>Error al generar factura: " + e.getMessage() + "</h3>");
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
%>