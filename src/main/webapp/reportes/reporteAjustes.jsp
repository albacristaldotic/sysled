<%@ page import="java.sql.*, com.itextpdf.text.*, com.itextpdf.text.pdf.*, java.io.*, java.text.SimpleDateFormat, java.util.*" %>
<%
    Connection conn = null;
    try {
        // Obtener parámetros de filtro
        String fechaInicio = request.getParameter("fecha_inicio");
        String fechaFin = request.getParameter("fecha_fin");
        String tipoAjuste = request.getParameter("tipo_ajuste");
        String producto = request.getParameter("producto");
        
        // Conexión a la base de datos
        Class.forName("org.postgresql.Driver");
        conn = DriverManager.getConnection("jdbc:postgresql://localhost:5432/casa_led_abm", "postgres", "123");
        
        // Construir consulta con filtros
        StringBuilder sql = new StringBuilder(
            "SELECT ai.*, p.nombre as producto_nombre_completo " +
            "FROM ajustes_inventario ai " +
            "LEFT JOIN productos p ON ai.producto_id = p.id " +
            "WHERE 1=1"
        );
        
        // Usar ArrayList simple en lugar de List<Object>
        ArrayList params = new ArrayList();
        
        if (fechaInicio != null && !fechaInicio.isEmpty()) {
            sql.append(" AND DATE(ai.fecha_ajuste) >= ?");
            params.add(fechaInicio);
        }
        
        if (fechaFin != null && !fechaFin.isEmpty()) {
            sql.append(" AND DATE(ai.fecha_ajuste) <= ?");
            params.add(fechaFin);
        }
        
        if (tipoAjuste != null && !tipoAjuste.isEmpty() && !"TODOS".equals(tipoAjuste)) {
            sql.append(" AND ai.tipo_ajuste = ?");
            params.add(tipoAjuste);
        }
        
        if (producto != null && !producto.isEmpty() && !"TODOS".equals(producto)) {
            sql.append(" AND (ai.nombre_producto ILIKE ? OR ai.codigo_producto ILIKE ?)");
            params.add("%" + producto + "%");
            params.add("%" + producto + "%");
        }
        
        sql.append(" ORDER BY ai.fecha_ajuste DESC");
        
        PreparedStatement pstmt = conn.prepareStatement(sql.toString());
        for (int i = 0; i < params.size(); i++) {
            pstmt.setObject(i + 1, params.get(i));
        }
        
        ResultSet rs = pstmt.executeQuery();
        
        // Configurar encabezados para descarga de PDF
        response.setContentType("application/pdf");
        
        // Generar nombre de archivo con fecha
        String fechaActual = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new java.util.Date());
        String filename = "reporte_ajustes_" + fechaActual + ".pdf";
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
        
        // Crear documento PDF (horizontal para más espacio)
        Document document = new Document(PageSize.A4.rotate());
        PdfWriter writer = PdfWriter.getInstance(document, response.getOutputStream());
        document.open();
        
        // Configurar márgenes
        document.setMargins(30, 30, 40, 30);
        
        // ========== FUENTES ==========
        Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, BaseColor.BLUE);
        Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.DARK_GRAY);
        Font normalFont = FontFactory.getFont(FontFactory.HELVETICA, 9);
        Font boldFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9);
        Font smallFont = FontFactory.getFont(FontFactory.HELVETICA, 8);
        Font footerFont = FontFactory.getFont(FontFactory.HELVETICA, 8, BaseColor.GRAY);
        
        // ========== ENCABEZADO ==========
        Paragraph title = new Paragraph("REPORTE DE AJUSTES DE INVENTARIO", titleFont);
        title.setAlignment(Element.ALIGN_CENTER);
        title.setSpacingAfter(5);
        document.add(title);
        
        Paragraph subtitle = new Paragraph("SYSLED - Sistema de Gestión", headerFont);
        subtitle.setAlignment(Element.ALIGN_CENTER);
        subtitle.setSpacingAfter(20);
        document.add(subtitle);
        
        // ========== INFORMACIÓN DEL REPORTE ==========
        Paragraph info = new Paragraph();
        info.add(new Chunk("Fecha de generación: ", boldFont));
        info.add(new Chunk(new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new java.util.Date()), normalFont));
        
        // Información de filtros aplicados
        boolean tieneFiltros = false;
        StringBuilder filtrosInfo = new StringBuilder();
        
        if (fechaInicio != null && !fechaInicio.isEmpty()) {
            filtrosInfo.append(" | Desde: ").append(fechaInicio);
            tieneFiltros = true;
        }
        
        if (fechaFin != null && !fechaFin.isEmpty()) {
            filtrosInfo.append(" | Hasta: ").append(fechaFin);
            tieneFiltros = true;
        }
        
        if (tipoAjuste != null && !tipoAjuste.isEmpty() && !"TODOS".equals(tipoAjuste)) {
            filtrosInfo.append(" | Tipo: ").append(tipoAjuste);
            tieneFiltros = true;
        }
        
        if (producto != null && !producto.isEmpty() && !"TODOS".equals(producto)) {
            filtrosInfo.append(" | Producto: ").append(producto);
            tieneFiltros = true;
        }
        
        if (tieneFiltros) {
            info.add(new Chunk(filtrosInfo.toString(), smallFont));
        } else {
            info.add(new Chunk(" | Filtros: Todos los registros", smallFont));
        }
        
        info.setSpacingAfter(20);
        document.add(info);
        
        // Contadores para estadísticas
        int totalRegistros = 0;
        int totalEntradas = 0;
        int totalSalidas = 0;
        int totalAjustes = 0;
        int totalCantidadEntradas = 0;
        int totalCantidadSalidas = 0;
        
        // Usar ArrayList simple en lugar de List<Map>
        ArrayList ajustesList = new ArrayList();
        
        while (rs.next()) {
            totalRegistros++;
            
            // Crear HashMap para almacenar los datos del ajuste
            HashMap ajuste = new HashMap();
            ajuste.put("id", rs.getString("id"));
            ajuste.put("fecha", rs.getString("fecha_ajuste"));
            ajuste.put("codigo", rs.getString("codigo_producto"));
            ajuste.put("producto", rs.getString("nombre_producto"));
            ajuste.put("tipo", rs.getString("tipo_ajuste"));
            ajuste.put("cantidad", rs.getString("cantidad"));
            ajuste.put("stock_anterior", rs.getString("stock_anterior"));
            ajuste.put("stock_nuevo", rs.getString("stock_nuevo"));
            ajuste.put("diferencia", rs.getString("diferencia"));
            ajuste.put("usuario", rs.getString("usuario_nombre"));
            ajuste.put("motivo", rs.getString("motivo"));
            
            ajustesList.add(ajuste);
            
            // Estadísticas
            String tipo = rs.getString("tipo_ajuste");
            int cantidad = rs.getInt("cantidad");
            
            if ("ENTRADA".equals(tipo)) {
                totalEntradas++;
                totalCantidadEntradas += cantidad;
            } else if ("SALIDA".equals(tipo)) {
                totalSalidas++;
                totalCantidadSalidas += cantidad;
            } else if ("AJUSTE".equals(tipo)) {
                totalAjustes++;
            }
        }
        
        // ========== ESTADÍSTICAS ==========
        if (totalRegistros > 0) {
            PdfPTable statsTable = new PdfPTable(5);
            statsTable.setWidthPercentage(100);
            statsTable.setSpacingBefore(10);
            statsTable.setSpacingAfter(15);
            
            // Configurar anchos de columnas
            float[] columnWidths = {1f, 1f, 1f, 1f, 1f};
            statsTable.setWidths(columnWidths);
            
            // Encabezados de estadísticas
            addStatCell(statsTable, "TOTAL REGISTROS", String.valueOf(totalRegistros), 
                       new BaseColor(52, 152, 219), boldFont, normalFont);
            
            addStatCell(statsTable, "ENTRADAS", String.valueOf(totalEntradas), 
                       new BaseColor(46, 204, 113), boldFont, normalFont);
            
            addStatCell(statsTable, "SALIDAS", String.valueOf(totalSalidas), 
                       new BaseColor(231, 76, 60), boldFont, normalFont);
            
            addStatCell(statsTable, "AJUSTES", String.valueOf(totalAjustes), 
                       new BaseColor(241, 196, 15), boldFont, normalFont);
            
            int balanceNeto = totalCantidadEntradas - totalCantidadSalidas;
            String balanceText = (balanceNeto > 0 ? "+" : "") + balanceNeto;
            addStatCell(statsTable, "BALANCE NETO", balanceText, 
                       new BaseColor(155, 89, 182), boldFont, normalFont);
            
            document.add(statsTable);
        }
        
        // ========== TABLA DE DETALLES ==========
        if (ajustesList.isEmpty()) {
            Paragraph noData = new Paragraph("No se encontraron ajustes para los filtros seleccionados.", 
                                           FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.RED));
            noData.setAlignment(Element.ALIGN_CENTER);
            noData.setSpacingBefore(50);
            document.add(noData);
        } else {
            PdfPTable table = new PdfPTable(9); // 9 columnas
            table.setWidthPercentage(100);
            table.setSpacingBefore(10);
            
            // Configurar anchos de columnas
            float[] detailWidths = {0.7f, 1.2f, 1.5f, 1f, 0.8f, 0.8f, 0.8f, 1.2f, 1.5f};
            table.setWidths(detailWidths);
            
            // Encabezados de la tabla
            String[] headers = {"ID", "Fecha", "Producto", "Tipo", "Cantidad", "Ant.", "Nuevo", "Usuario", "Motivo"};
            
            for (String header : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(header, boldFont));
                cell.setBackgroundColor(new BaseColor(19, 74, 139)); // Azul del proyecto SYSLED
                cell.setHorizontalAlignment(Element.ALIGN_CENTER);
                cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
                cell.setPadding(5);
                cell.setBorderWidth(0.5f);
                cell.setBorderColor(BaseColor.WHITE);
                cell.setPhrase(new Phrase(header, FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, BaseColor.WHITE)));
                table.addCell(cell);
            }
            
            // Formateador de fecha
            SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd/MM/yyyy");
            SimpleDateFormat sdfDisplayTime = new SimpleDateFormat("HH:mm");
            
            // Agregar datos
            boolean oddRow = true;
            BaseColor oddRowColor = new BaseColor(248, 249, 250); // Gris claro
            BaseColor evenRowColor = BaseColor.WHITE;
            
            // Iterar sobre la lista de ajustes
            for (int i = 0; i < ajustesList.size(); i++) {
                HashMap ajuste = (HashMap) ajustesList.get(i);
                BaseColor rowColor = oddRow ? oddRowColor : evenRowColor;
                oddRow = !oddRow;
                
                // Obtener valores del HashMap
                String id = (String) ajuste.get("id");
                String fechaStr = (String) ajuste.get("fecha");
                String codigo = (String) ajuste.get("codigo");
                String productoNombre = (String) ajuste.get("producto");
                String tipo = (String) ajuste.get("tipo");
                String cantidad = (String) ajuste.get("cantidad");
                String stockAnterior = (String) ajuste.get("stock_anterior");
                String stockNuevo = (String) ajuste.get("stock_nuevo");
                String usuario = (String) ajuste.get("usuario");
                String motivo = (String) ajuste.get("motivo");
                
                // ID
                addTableCell(table, id, normalFont, rowColor, Element.ALIGN_CENTER);
                
                // Fecha
                String fechaFormateada = "";
                try {
                    if (fechaStr != null && !fechaStr.isEmpty()) {
                        if (fechaStr.contains(".")) {
                            fechaStr = fechaStr.substring(0, fechaStr.indexOf('.'));
                        }
                        SimpleDateFormat sdfIn = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                        java.util.Date fecha = sdfIn.parse(fechaStr);
                        fechaFormateada = sdfDisplay.format(fecha) + "\n" + sdfDisplayTime.format(fecha);
                    }
                } catch (Exception e) {
                    fechaFormateada = fechaStr;
                }
                addTableCell(table, fechaFormateada, smallFont, rowColor, Element.ALIGN_CENTER);
                
                // Producto
                String productoInfo = codigo + "\n" + truncateText(productoNombre, 20);
                addTableCell(table, productoInfo, smallFont, rowColor, Element.ALIGN_LEFT);
                
                // Tipo con color
                BaseColor tipoColor;
                if ("ENTRADA".equals(tipo)) {
                    tipoColor = new BaseColor(46, 204, 113);
                } else if ("SALIDA".equals(tipo)) {
                    tipoColor = new BaseColor(231, 76, 60);
                } else {
                    tipoColor = new BaseColor(241, 196, 15);
                }
                
                Font tipoFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 8, tipoColor);
                addTableCell(table, tipo, tipoFont, rowColor, Element.ALIGN_CENTER);
                
                // Cantidad
                addTableCell(table, cantidad, normalFont, rowColor, Element.ALIGN_CENTER);
                
                // Stock Anterior
                addTableCell(table, stockAnterior, normalFont, rowColor, Element.ALIGN_CENTER);
                
                // Stock Nuevo
                addTableCell(table, stockNuevo, normalFont, rowColor, Element.ALIGN_CENTER);
                
                // Usuario
                addTableCell(table, usuario, smallFont, rowColor, Element.ALIGN_CENTER);
                
                // Motivo (truncar si es muy largo)
                if (motivo != null && motivo.length() > 25) {
                    motivo = motivo.substring(0, 25) + "...";
                }
                addTableCell(table, motivo != null ? motivo : "-", smallFont, rowColor, Element.ALIGN_LEFT);
            }
            
            document.add(table);
            
            // ========== RESUMEN FINAL ==========
            if (totalRegistros > 0) {
                Paragraph summaryTitle = new Paragraph("\nRESUMEN ESTADÍSTICO", 
                    FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, BaseColor.DARK_GRAY));
                summaryTitle.setSpacingBefore(20);
                document.add(summaryTitle);
                
                PdfPTable summaryTable = new PdfPTable(2);
                summaryTable.setWidthPercentage(50);
                summaryTable.setHorizontalAlignment(Element.ALIGN_LEFT);
                summaryTable.setSpacingBefore(10);
                
                addSummaryRow(summaryTable, "Total de registros:", String.valueOf(totalRegistros), boldFont, normalFont);
                addSummaryRow(summaryTable, "Entradas:", totalEntradas + " (" + totalCantidadEntradas + " unidades)", boldFont, normalFont);
                addSummaryRow(summaryTable, "Salidas:", totalSalidas + " (" + totalCantidadSalidas + " unidades)", boldFont, normalFont);
                addSummaryRow(summaryTable, "Ajustes stock:", String.valueOf(totalAjustes), boldFont, normalFont);
                
                int balanceNeto = totalCantidadEntradas - totalCantidadSalidas;
                String balanceSign = (balanceNeto > 0) ? "+" : "";
                BaseColor balanceColor;
                if (balanceNeto > 0) {
                    balanceColor = new BaseColor(46, 204, 113);
                } else if (balanceNeto < 0) {
                    balanceColor = new BaseColor(231, 76, 60);
                } else {
                    balanceColor = BaseColor.BLACK;
                }
                
                Font balanceFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, balanceColor);
                addSummaryRow(summaryTable, "Balance neto:", balanceSign + balanceNeto + " unidades", 
                            boldFont, balanceFont);
                
                document.add(summaryTable);
            }
        }
        
        // ========== PIE DE PÁGINA ==========
        Paragraph footer = new Paragraph("\n\nDocumento generado automáticamente por SYSLED - Página 1", footerFont);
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
        response.sendRedirect("ajusteinventario.jsp?mensaje=Error al generar reporte: " + 
            java.net.URLEncoder.encode(e.getMessage(), "UTF-8") + "&tipo=danger");
    } finally {
        if (conn != null) {
            try { conn.close(); } catch (SQLException e) { }
        }
    }
%>

<%!
    // ========== MÉTODOS AUXILIARES ==========
    
    /**
     * Agrega una celda de estadística
     */
    private void addStatCell(PdfPTable table, String title, String value, 
                            BaseColor color, Font titleFont, Font valueFont) {
        PdfPCell cell = new PdfPCell();
        cell.setBorderWidth(0.5f);
        cell.setBorderColor(BaseColor.WHITE);
        cell.setBackgroundColor(color);
        cell.setPadding(8);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        
        Paragraph p = new Paragraph();
        p.add(new Chunk(title + "\n", titleFont));
        p.add(new Chunk(value, valueFont));
        p.setAlignment(Element.ALIGN_CENTER);
        
        cell.addElement(p);
        table.addCell(cell);
    }
    
    /**
     * Agrega una celda a la tabla principal
     */
    private void addTableCell(PdfPTable table, String text, Font font, 
                             BaseColor backgroundColor, int alignment) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "", font));
        cell.setHorizontalAlignment(alignment);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        cell.setPadding(4);
        cell.setBorderWidth(0.5f);
        cell.setBorderColor(BaseColor.LIGHT_GRAY);
        cell.setBackgroundColor(backgroundColor);
        cell.setMinimumHeight(20);
        table.addCell(cell);
    }
    
    /**
     * Agrega una fila al resumen
     */
    private void addSummaryRow(PdfPTable table, String label, String value, 
                              Font labelFont, Font valueFont) {
        PdfPCell labelCell = new PdfPCell(new Phrase(label, labelFont));
        labelCell.setBorderWidth(0.5f);
        labelCell.setPadding(5);
        labelCell.setBackgroundColor(new BaseColor(240, 240, 240));
        
        PdfPCell valueCell = new PdfPCell(new Phrase(value, valueFont));
        valueCell.setBorderWidth(0.5f);
        valueCell.setPadding(5);
        valueCell.setHorizontalAlignment(Element.ALIGN_RIGHT);
        
        table.addCell(labelCell);
        table.addCell(valueCell);
    }
    
    /**
     * Trunca texto si es muy largo
     */
    private String truncateText(String text, int maxLength) {
        if (text == null) return "";
        if (text.length() <= maxLength) return text;
        return text.substring(0, maxLength) + "...";
    }
%>