<%@ page import="java.sql.*, com.itextpdf.text.*, com.itextpdf.text.pdf.*, java.io.*, java.text.SimpleDateFormat" %>
<%
    Connection conn = null;
    try {
        // Obtener ID del ajuste
        String id = request.getParameter("id");
        if (id == null || id.trim().isEmpty()) {
            // Redirigir a la página principal con mensaje de error
            response.sendRedirect("ajusteinventario.jsp?mensaje=ID no especificado&tipo=danger");
            return;
        }
        
        // Conexión a la base de datos
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");
        
        // Consultar el ajuste
        String sql = "SELECT * FROM ajustes_inventario WHERE id = ?";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(id));
        ResultSet rs = pstmt.executeQuery();
        
        if (!rs.next()) {
            // Redirigir si no se encuentra el ajuste
            response.sendRedirect("ajusteinventario.jsp?mensaje=Ajuste no encontrado&tipo=danger");
            return;
        }
        
        // Configurar encabezados para descarga de PDF
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=ajuste_" + id + ".pdf");
        
        // Crear documento PDF
        Document document = new Document(PageSize.A4);
        PdfWriter writer = PdfWriter.getInstance(document, response.getOutputStream());
        document.open();
        
        // Configurar márgenes
        document.setMargins(50, 50, 50, 50);
        
        // ========== ENCABEZADO ==========
        Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, BaseColor.BLUE);
        Font subHeaderFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.DARK_GRAY);
        Font normalFont = FontFactory.getFont(FontFactory.HELVETICA, 10);
        Font boldFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10);
        
        // Título principal
        Paragraph title = new Paragraph("COMPROBANTE DE AJUSTE DE INVENTARIO", headerFont);
        title.setAlignment(Element.ALIGN_CENTER);
        title.setSpacingAfter(15);
        document.add(title);
        
        // Subtítulo
        Paragraph subtitle = new Paragraph("SYSLED - Sistema de Gestión", subHeaderFont);
        subtitle.setAlignment(Element.ALIGN_CENTER);
        subtitle.setSpacingAfter(30);
        document.add(subtitle);
        
        // ========== INFORMACIÓN DEL AJUSTE ==========
        PdfPTable infoTable = new PdfPTable(2);
        infoTable.setWidthPercentage(100);
        infoTable.setSpacingBefore(10);
        infoTable.setSpacingAfter(20);
        
        // Obtener datos
        String idAjuste = rs.getString("id");
        String fechaAjuste = rs.getString("fecha_ajuste");
        String nombreProducto = rs.getString("nombre_producto");
        String codigoProducto = rs.getString("codigo_producto");
        String tipoAjuste = rs.getString("tipo_ajuste");
        String cantidad = rs.getString("cantidad");
        String stockAnterior = rs.getString("stock_anterior");
        String stockNuevo = rs.getString("stock_nuevo");
        String usuario = rs.getString("usuario_nombre");
        String motivo = rs.getString("motivo");
        
        // Formatear fecha
        String fechaFormateada = fechaAjuste;
        if (fechaAjuste != null && !fechaAjuste.isEmpty()) {
            try {
                if (fechaAjuste.contains(".")) {
                    fechaAjuste = fechaAjuste.substring(0, fechaAjuste.indexOf('.'));
                }
                SimpleDateFormat sdfIn = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                SimpleDateFormat sdfOut = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss");
                java.util.Date fecha = sdfIn.parse(fechaAjuste);
                fechaFormateada = sdfOut.format(fecha);
            } catch (Exception e) {
                // Si hay error, mantener el formato original
            }
        }
        
        // Métodos auxiliares definidos aquí mismo
        // Agregar filas a la tabla
        infoTable.addCell(createLabelCell("N° de Ajuste:", boldFont));
        infoTable.addCell(createValueCell(idAjuste, normalFont));
        
        infoTable.addCell(createLabelCell("Fecha y Hora:", boldFont));
        infoTable.addCell(createValueCell(fechaFormateada, normalFont));
        
        infoTable.addCell(createLabelCell("Producto:", boldFont));
        infoTable.addCell(createValueCell(nombreProducto, normalFont));
        
        infoTable.addCell(createLabelCell("Código:", boldFont));
        infoTable.addCell(createValueCell(codigoProducto, normalFont));
        
        // Tipo de ajuste con color
        String tipoTexto = tipoAjuste;
        BaseColor tipoColor = BaseColor.BLACK;
        
        if ("ENTRADA".equalsIgnoreCase(tipoAjuste)) {
            tipoTexto = "ENTRADA (+)";
            tipoColor = new BaseColor(0, 128, 0);
        } else if ("SALIDA".equalsIgnoreCase(tipoAjuste)) {
            tipoTexto = "SALIDA (-)";
            tipoColor = new BaseColor(220, 0, 0);
        } else if ("AJUSTE".equalsIgnoreCase(tipoAjuste)) {
            tipoTexto = "AJUSTE (=)";
            tipoColor = new BaseColor(255, 140, 0);
        }
        
        Font tipoFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, tipoColor);
        infoTable.addCell(createLabelCell("Tipo de Movimiento:", boldFont));
        infoTable.addCell(createValueCell(tipoTexto, tipoFont));
        
        infoTable.addCell(createLabelCell("Cantidad Ajustada:", boldFont));
        infoTable.addCell(createValueCell(cantidad, normalFont));
        
        infoTable.addCell(createLabelCell("Stock Anterior:", boldFont));
        infoTable.addCell(createValueCell(stockAnterior, normalFont));
        
        infoTable.addCell(createLabelCell("Stock Nuevo:", boldFont));
        infoTable.addCell(createValueCell(stockNuevo, normalFont));
        
        // Calcular diferencia
        int diferencia = 0;
        try {
            int anterior = Integer.parseInt(stockAnterior);
            int nuevo = Integer.parseInt(stockNuevo);
            diferencia = nuevo - anterior;
        } catch (NumberFormatException e) {
            diferencia = 0;
        }
        
        String diferenciaTexto = diferencia > 0 ? "+" + diferencia : String.valueOf(diferencia);
        BaseColor difColor = diferencia > 0 ? new BaseColor(0, 128, 0) : 
                            diferencia < 0 ? new BaseColor(220, 0, 0) : BaseColor.ORANGE;
        Font difFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10, difColor);
        
        infoTable.addCell(createLabelCell("Diferencia:", boldFont));
        infoTable.addCell(createValueCell(diferenciaTexto, difFont));
        
        infoTable.addCell(createLabelCell("Usuario:", boldFont));
        infoTable.addCell(createValueCell(usuario != null ? usuario : "Sistema", normalFont));
        
        infoTable.addCell(createLabelCell("Motivo:", boldFont));
        infoTable.addCell(createValueCell(motivo != null ? motivo : "No especificado", normalFont));
        
        document.add(infoTable);
        
        // ========== FIRMAS ==========
        Paragraph firmaTitulo = new Paragraph("\n\nFIRMAS AUTORIZADAS", 
            FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, BaseColor.DARK_GRAY));
        firmaTitulo.setAlignment(Element.ALIGN_CENTER);
        firmaTitulo.setSpacingAfter(20);
        document.add(firmaTitulo);
        
        PdfPTable firmaTable = new PdfPTable(3);
        firmaTable.setWidthPercentage(100);
        
        // Encabezados
        firmaTable.addCell(createFirmaHeaderCell("RESPONSABLE DE INVENTARIO"));
        firmaTable.addCell(createFirmaHeaderCell(""));
        firmaTable.addCell(createFirmaHeaderCell("AUTORIZADO POR"));
        
        // Líneas
        firmaTable.addCell(createLineCell());
        firmaTable.addCell(createLineCell());
        firmaTable.addCell(createLineCell());
        
        // Nombres
        firmaTable.addCell(createNameCell(usuario != null ? usuario : "Responsable"));
        firmaTable.addCell(createNameCell(""));
        firmaTable.addCell(createNameCell("Gerencia"));
        
        document.add(firmaTable);
        
        // ========== PIE DE PÁGINA ==========
        Paragraph footer = new Paragraph("\n\nDocumento generado el " + 
            new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()), 
            FontFactory.getFont(FontFactory.HELVETICA, 8, BaseColor.GRAY));
        footer.setAlignment(Element.ALIGN_CENTER);
        footer.setSpacingBefore(30);
        document.add(footer);
        
        // Cerrar documento
        document.close();
        
        // Cerrar recursos
        rs.close();
        pstmt.close();
        
    } catch (Exception e) {
        e.printStackTrace();
        // Manejar error - redirigir a la página principal
        response.sendRedirect("ajusteinventario.jsp?mensaje=Error al generar PDF: " + 
            java.net.URLEncoder.encode(e.getMessage(), "UTF-8") + "&tipo=danger");
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { }
        }
    }
%>

<%!
    // ========== MÉTODOS AUXILIARES ==========
    
    private PdfPCell createLabelCell(String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBorderWidth(0.5f);
        cell.setBorderColor(BaseColor.LIGHT_GRAY);
        cell.setPadding(6);
        cell.setBackgroundColor(new BaseColor(248, 249, 250));
        return cell;
    }
    
    private PdfPCell createValueCell(String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "", font));
        cell.setBorderWidth(0.5f);
        cell.setBorderColor(BaseColor.LIGHT_GRAY);
        cell.setPadding(6);
        return cell;
    }
    
    private PdfPCell createFirmaHeaderCell(String text) {
        PdfPCell cell = new PdfPCell(new Paragraph(text, 
            FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, BaseColor.DARK_GRAY)));
        cell.setBorderWidth(0);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        cell.setPaddingBottom(10);
        return cell;
    }
    
    private PdfPCell createLineCell() {
        Paragraph p = new Paragraph("_________________________", 
            FontFactory.getFont(FontFactory.HELVETICA, 10, BaseColor.BLACK));
        p.setAlignment(Element.ALIGN_CENTER);
        
        PdfPCell cell = new PdfPCell(p);
        cell.setBorderWidth(0);
        cell.setPaddingTop(5);
        cell.setPaddingBottom(5);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        return cell;
    }
    
    private PdfPCell createNameCell(String name) {
        Paragraph p = new Paragraph(name, 
            FontFactory.getFont(FontFactory.HELVETICA, 9, BaseColor.DARK_GRAY));
        p.setAlignment(Element.ALIGN_CENTER);
        
        PdfPCell cell = new PdfPCell(p);
        cell.setBorderWidth(0);
        cell.setPaddingTop(5);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        return cell;
    }
%>