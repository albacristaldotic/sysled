<%@ page contentType="application/pdf" %>
<%@ page import="java.io.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.*" %>
<%@ page import="com.itextpdf.text.*" %>
<%@ page import="com.itextpdf.text.pdf.*" %>
<%
    String idCompra = request.getParameter("id");
    
    if (idCompra == null || idCompra.isEmpty()) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID de compra no especificado");
        return;
    }
    
    response.setContentType("application/pdf");
    response.setHeader("Content-Disposition", "inline; filename=compra_" + idCompra + "_" + 
        new SimpleDateFormat("yyyyMMdd").format(new Date()) + ".pdf");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    Document document = new Document(PageSize.A4);
    ByteArrayOutputStream baos = new ByteArrayOutputStream();
    
    try {
        // Configurar conexión
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection(
            "jdbc:postgresql://localhost:5432/casa_led_abm", 
            "postgres", 
            "123"
        );

        // Crear PDF
        PdfWriter.getInstance(document, baos);
        document.open();

        // Fuentes
        Font titleFont = new Font(Font.FontFamily.HELVETICA, 16, Font.BOLD, BaseColor.BLUE);
        Font headerFont = new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, BaseColor.WHITE);
        Font normalFont = new Font(Font.FontFamily.HELVETICA, 9, Font.NORMAL);
        Font boldFont = new Font(Font.FontFamily.HELVETICA, 9, Font.BOLD);

        // Título
        Paragraph title = new Paragraph("COMPROBANTE DE COMPRA - CASA LED", titleFont);
        title.setAlignment(Element.ALIGN_CENTER);
        title.setSpacingAfter(20);
        document.add(title);

        // Obtener datos de la compra
        String sqlCompra = "SELECT c.*, p.nombre as proveedor_nombre, " +
                          "p.ruc as proveedor_ruc, p.direccion as proveedor_direccion " +
                          "FROM compras c " +
                          "INNER JOIN proveedores p ON c.idproveedor = p.id " +
                          "WHERE c.id = ?";
        
        pstmt = conn.prepareStatement(sqlCompra);
        pstmt.setInt(1, Integer.parseInt(idCompra));
        rs = pstmt.executeQuery();
        
        if (!rs.next()) {
            document.add(new Paragraph("Compra no encontrada"));
            document.close();
            return;
        }
        
        // Información de la compra
        PdfPTable infoTable = new PdfPTable(2);
        infoTable.setWidthPercentage(100);
        infoTable.setSpacingBefore(10f);
        
        infoTable.addCell(new Phrase("ID Compra:", boldFont));
        infoTable.addCell(new Phrase(idCompra, normalFont));
        
        infoTable.addCell(new Phrase("Fecha:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("fecha"), normalFont));
        
        infoTable.addCell(new Phrase("Proveedor:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("proveedor_nombre"), normalFont));
        
        infoTable.addCell(new Phrase("RUC:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("proveedor_ruc") != null ? 
            rs.getString("proveedor_ruc") : "Sin RUC", normalFont));
        
        infoTable.addCell(new Phrase("Factura:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("factura") != null ? 
            rs.getString("factura") : "Sin factura", normalFont));
        
        infoTable.addCell(new Phrase("Estado:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("estado"), normalFont));
        
        infoTable.addCell(new Phrase("Método Pago:", boldFont));
        infoTable.addCell(new Phrase(rs.getString("metodo_pago"), normalFont));
        
        document.add(infoTable);
        
        document.add(new Paragraph(" "));
        
        // Obtener detalles de la compra
        String sqlDetalles = "SELECT dc.*, pr.nombre as producto_nombre " +
                            "FROM detallecompras dc " +
                            "INNER JOIN productos pr ON dc.idproducto = pr.id " +
                            "WHERE dc.idcompra = ? " +
                            "ORDER BY pr.nombre";
        
        pstmt = conn.prepareStatement(sqlDetalles);
        pstmt.setInt(1, Integer.parseInt(idCompra));
        rs = pstmt.executeQuery();
        
        // Crear tabla de detalles
        PdfPTable detallesTable = new PdfPTable(6);
        detallesTable.setWidthPercentage(100);
        detallesTable.setSpacingBefore(10f);
        
        String[] headers = {"Producto", "Cantidad", "Precio", "Subtotal", "IVA %", "IVA Monto"};
        for (String header : headers) {
            PdfPCell cell = new PdfPCell(new Phrase(header, headerFont));
            cell.setBackgroundColor(new BaseColor(19, 74, 139));
            cell.setHorizontalAlignment(Element.ALIGN_CENTER);
            detallesTable.addCell(cell);
        }
        
        while (rs.next()) {
            detallesTable.addCell(new Phrase(rs.getString("producto_nombre"), normalFont));
            detallesTable.addCell(new Phrase(String.valueOf(rs.getInt("cantidad")), normalFont));
            detallesTable.addCell(new Phrase(String.format("%,.0f", rs.getDouble("precio")), normalFont));
            detallesTable.addCell(new Phrase(String.format("%,.0f", rs.getDouble("subtotal")), normalFont));
            detallesTable.addCell(new Phrase(String.format("%.0f%%", rs.getDouble("iva_porcentaje")), normalFont));
            detallesTable.addCell(new Phrase(String.format("%,.0f", rs.getDouble("iva_monto")), normalFont));
        }
        
        document.add(detallesTable);
        
        // Totales
        document.add(new Paragraph(" "));
        
        PdfPTable totalesTable = new PdfPTable(2);
        totalesTable.setWidthPercentage(50);
        totalesTable.setHorizontalAlignment(Element.ALIGN_RIGHT);
        
        // Obtener totales nuevamente
        pstmt = conn.prepareStatement("SELECT subtotal, iva, total_sin_iva FROM compras WHERE id = ?");
        pstmt.setInt(1, Integer.parseInt(idCompra));
        rs = pstmt.executeQuery();
        rs.next();
        
        totalesTable.addCell(new Phrase("Subtotal:", boldFont));
        totalesTable.addCell(new Phrase(String.format("Gs. %,.0f", rs.getDouble("subtotal")), normalFont));
        
        totalesTable.addCell(new Phrase("IVA:", boldFont));
        totalesTable.addCell(new Phrase(String.format("Gs. %,.0f", rs.getDouble("iva")), normalFont));
        
        totalesTable.addCell(new Phrase("TOTAL:", new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD, BaseColor.RED)));
        totalesTable.addCell(new Phrase(String.format("Gs. %,.0f", rs.getDouble("total_sin_iva")), 
            new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD, BaseColor.RED)));
        
        document.add(totalesTable);
        
        // Pie de página
        document.add(new Paragraph(" "));
        document.add(new Paragraph(" "));
        Paragraph footer = new Paragraph(
            "Comprobante generado el: " + 
            new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new Date()) + 
            " | Sistema SYSLED", 
            new Font(Font.FontFamily.HELVETICA, 8, Font.ITALIC)
        );
        footer.setAlignment(Element.ALIGN_CENTER);
        document.add(footer);

        document.close();

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException e) { }
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) { }
        try { if (conn != null) conn.close(); } catch (SQLException e) { }
    }

    // Enviar PDF al navegador
    try {
        response.setContentLength(baos.size());
        ServletOutputStream out = response.getOutputStream();
        baos.writeTo(out);
        out.flush();
    } catch (IOException e) {
        e.printStackTrace();
    }
%>