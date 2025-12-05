<%-- 
    Document   : personal_list_ajax
    Created on : 10/06/2025, 05:52:18 PM
    Author     : User
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<jsp:include page="conexion.jsp" />

<%
  Connection conn = (Connection) request.getAttribute("conn");

  if (conn == null) {
    out.print("<tr><td colspan='6'>No hay conexión a la base de datos</td></tr>");
  } else {
    Statement st = conn.createStatement();
    ResultSet rs = st.executeQuery("SELECT id, nombre, email, telefono, documento FROM personales ORDER BY id");
    while(rs.next()) {
%>
<tr>
  <td><%= rs.getInt("id") %></td>
  <td><%= rs.getString("nombre") %></td>
  <td><%= rs.getString("email") != null ? rs.getString("email") : "" %></td>
  <td><%= rs.getString("telefono") != null ? rs.getString("telefono") : "" %></td>
  <td><%= rs.getString("documento") != null ? rs.getString("documento") : "" %></td>
  <td>
    <a href="personal_form.jsp?id=<%= rs.getInt("id") %>" class="btn btn-primary btn-sm">Editar</a>
    <button class="btn btn-danger btn-sm" onclick="eliminarPersonal(<%= rs.getInt("id") %>)">Eliminar</button>
  </td>
</tr>
<%
    }
    rs.close();
    st.close();
  }
%>
