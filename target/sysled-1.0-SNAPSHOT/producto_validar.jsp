<%@ page import="java.sql.*" %>
<jsp:include page="conexion.jsp" />
<%
  String campo = request.getParameter("campo");
  String valor = request.getParameter("valor");
  String idStr = request.getParameter("id");
  int id = 0;
  if (idStr != null && !idStr.isEmpty()) {
    id = Integer.parseInt(idStr);
  }
  
  String mensaje = "";
  
  if ("codigo".equals(campo) && valor != null && !valor.trim().isEmpty()) {
    try {
      String sql = "SELECT COUNT(*) FROM productos WHERE codigo = ? AND id <> ?";
      PreparedStatement ps = conn.prepareStatement(sql);
      ps.setString(1, valor.trim());
      ps.setInt(2, id);
      ResultSet rs = ps.executeQuery();
      if (rs.next()) {
        int count = rs.getInt(1);
        if (count > 0) {
          mensaje = "El código ya está registrado para otro producto.";
        }
      }
      rs.close();
      ps.close();
    } catch (Exception e) {
      mensaje = "Error validando código: " + e.getMessage();
    }
  }
  out.print(mensaje);
%>
