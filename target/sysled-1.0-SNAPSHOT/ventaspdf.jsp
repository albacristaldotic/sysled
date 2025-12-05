<%@ page contentType="application/pdf" %>
<%@ page import="net.sf.jasperreports.engine.*" %>
<%@ page import="net.sf.jasperreports.engine.util.JRLoader" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="javax.naming.*" %>
<%@ page import="javax.sql.DataSource" %>
<%
    String idVenta = request.getParameter("id");
    Connection conn = null;
    
    try {
        if (idVenta == null || idVenta.trim().isEmpty()) {
            throw new Exception("El parámetro 'id' es requerido");
        }
        
        response.setHeader("Content-Disposition", "inline; filename=factura_venta_" + idVenta + ".pdf");
        
        // Usar tu conexión existente
        Context initContext = new InitialContext();
        Context envContext = (Context) initContext.lookup("java:/comp/env");
        DataSource ds = (DataSource) envContext.lookup("jdbc/postgres");
        conn = ds.getConnection();
        
        String reportPath = application.getRealPath("/reportes/prueba.jasper");
        
        // Verificar si el archivo del reporte existe
        java.io.File reportFile = new java.io.File(reportPath);
        if (!reportFile.exists()) {
            throw new Exception("El archivo de reporte no existe: " + reportPath);
        }
        
        JasperReport jasperReport = (JasperReport) JRLoader.loadObjectFromFile(reportPath);
        
        // Pasar el parámetro que espera el reporte
        // Si no sabes el nombre del parámetro, prueba con estos comunes:
        Map<String, Object> parameters = new HashMap<>();
        parameters.put("id", Integer.parseInt(idVenta));
        parameters.put("cod", Integer.parseInt(idVenta));
        parameters.put("id_venta", Integer.parseInt(idVenta));
        parameters.put("venta_id", Integer.parseInt(idVenta));
        
        JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
        JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
        
    } catch (NamingException e) {
        // Fallback a conexión directa si no hay pool configurado
        try {
            String driver = "org.postgresql.Driver";
            String url = "jdbc:postgresql://localhost:5432/casa_led_abm";
            String usuario = "postgres";
            String clave = "123";
            
            Class.forName(driver);
            conn = DriverManager.getConnection(url, usuario, clave);
            
            String reportPath = application.getRealPath("/reportes/prueba.jasper");
            JasperReport jasperReport = (JasperReport) JRLoader.loadObjectFromFile(reportPath);
            
            Map<String, Object> parameters = new HashMap<>();
            parameters.put("id", Integer.parseInt(idVenta));
            parameters.put("cod", Integer.parseInt(idVenta));
            parameters.put("id_venta", Integer.parseInt(idVenta));
            parameters.put("venta_id", Integer.parseInt(idVenta));
            
            JasperPrint jasperPrint = JasperFillManager.fillReport(jasperReport, parameters, conn);
            JasperExportManager.exportReportToPdfStream(jasperPrint, response.getOutputStream());
            
        } catch (Exception fallbackException) {
            response.setContentType("text/html");
            out.println("<h3>Error al generar factura de venta: " + fallbackException.getMessage() + "</h3>");
            fallbackException.printStackTrace();
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.setContentType("text/html");
        out.println("<h3>Error al generar factura de venta: " + e.getMessage() + "</h3>");
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
%>