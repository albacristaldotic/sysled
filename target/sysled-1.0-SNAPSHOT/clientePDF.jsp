<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="com.itextpdf.text.*" %>
<%@ page import="com.itextpdf.text.pdf.*" %>
<%@ page import="java.io.*" %>
<%@ include file="conexion.jsp" %>
<%
    response.setContentType("application/pdf");
    response.setHeader("Content-Disposition", "inline; filename=cliente.pdf");

    Document document = new Document(PageSize.A4);
    try {
        OutputStream outStream = response.getOutputStream();
        PdfWriter writer = PdfWriter.getInstance(document, outStream);
        document.open();

        // ===== Colores corporativos =====
        BaseColor colorPrimario = new BaseColor(0x13, 0x4A, 0x8B); // #134A8B
        BaseColor colorSecundario = new BaseColor(0x0f, 0x3a, 0x6e); // #0f3a6e

        // ===== Logo (opcional) =====
        try {
            String rutaLogo = application.getRealPath("/") + "img/logo.png"; // Debe existir en /img/
            Image logo = Image.getInstance(rutaLogo);
            logo.scaleToFit(80, 80);
            logo.setAlignment(Image.ALIGN_LEFT);
            document.add(logo);
        } catch (Exception ex) {
            // si no hay logo, no pasa nada
        }

        // ===== Título =====
        Paragraph titulo = new Paragraph("CASA LED - Ficha de Cliente", 
                FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, colorPrimario));
        titulo.setAlignment(Element.ALIGN_CENTER);
        document.add(titulo);

        document.add(new Paragraph(" ")); // espacio

        // ===== Fecha =====
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
        Paragraph fecha = new Paragraph("Fecha de impresión: " + sdf.format(new Date()), 
                FontFactory.getFont(FontFactory.HELVETICA, 10, BaseColor.GRAY));
        fecha.setAlignment(Element.ALIGN_RIGHT);
        document.add(fecha);

        document.add(new Paragraph(" ")); // espacio

        // ===== Datos del cliente =====
        int idCliente = Integer.parseInt(request.getParameter("id"));
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM clientes WHERE id=?");
        ps.setInt(1, idCliente);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            PdfPTable tabla = new PdfPTable(2); // 2 columnas
            tabla.setWidthPercentage(100);
            tabla.setSpacingBefore(10f);

            // Encabezados de la tabla
            PdfPCell celdaTitulo = new PdfPCell(new Phrase("Datos del Cliente", 
                FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.WHITE)));
            celdaTitulo.setColspan(2);
            celdaTitulo.setBackgroundColor(colorPrimario);
            celdaTitulo.setHorizontalAlignment(Element.ALIGN_CENTER);
            celdaTitulo.setPadding(8f);
            tabla.addCell(celdaTitulo);

            // Filas con estilo
            Font fuenteEtiqueta = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, colorSecundario);
            Font fuenteDato = FontFactory.getFont(FontFactory.HELVETICA, 11, BaseColor.BLACK);

            tabla.addCell(new PdfPCell(new Phrase("ID:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(String.valueOf(rs.getInt("id")), fuenteDato)));

            tabla.addCell(new PdfPCell(new Phrase("Nombre:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(rs.getString("nombre"), fuenteDato)));

            tabla.addCell(new PdfPCell(new Phrase("Documento:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(rs.getString("documento"), fuenteDato)));

            tabla.addCell(new PdfPCell(new Phrase("Email:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(rs.getString("email"), fuenteDato)));

            tabla.addCell(new PdfPCell(new Phrase("Teléfono:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(rs.getString("telefono"), fuenteDato)));

            tabla.addCell(new PdfPCell(new Phrase("Dirección:", fuenteEtiqueta)));
            tabla.addCell(new PdfPCell(new Phrase(rs.getString("direccion"), fuenteDato)));

            document.add(tabla);
        }

        // ===== Pie de página =====
        Paragraph pie = new Paragraph("Sistema CASA LED - Módulo Clientes", 
                FontFactory.getFont(FontFactory.HELVETICA_OBLIQUE, 10, BaseColor.GRAY));
        pie.setAlignment(Element.ALIGN_CENTER);
        pie.setSpacingBefore(20);
        document.add(pie);

        document.close();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (conn != null) conn.close();
    }
%>
