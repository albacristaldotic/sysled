package Servlets;


import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JasperCompileManager;

public class reportcompiler {
    public static void main(String[] args) {
        try {
            System.out.println("Compilando reportes...");
            
            // Compilar reporte principal
            JasperCompileManager.compileReportToFile(
                "src/main/webapp/reportes/prueba.jrxml",
                "src/main/webapp/reportes/prueba.jasper"
            );
            System.out.println("✓ prueba.jasper creado");
            
            // Compilar subreporte
            JasperCompileManager.compileReportToFile(
                "src/main/webapp/reportes/detalleventa.jrxml",
                "src/main/webapp/reportes/detalleventa.jasper"
            );
            System.out.println("✓ detalleventa.jasper creado");
            
            System.out.println("¡LISTO! Ahora probá el servlet nuevamente.");
            
        } catch (JRException e) {
            System.err.println("Error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}