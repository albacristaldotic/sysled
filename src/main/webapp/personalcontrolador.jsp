<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ include file="conexion.jsp" %>

<%
    String accion = request.getParameter("accion");

    if (accion == null) {
        out.print("Acción no especificada.");
        return;
    }

    try {
        if ("listar".equals(accion)) {
            Statement st = conn.createStatement();
            ResultSet rs = st.executeQuery("SELECT * FROM personales ORDER BY id");

            while (rs.next()) {
                int id = rs.getInt("id");
                String nombre = rs.getString("nombre");
                String apellido = rs.getString("apellido");
                String ci = rs.getString("ci");
                String correo = rs.getString("correo");
                String telefono = rs.getString("telefono");
                String cargo = rs.getString("cargo") != null ? rs.getString("cargo") : "";

%>
<tr>
    <td><%= id %></td>
    <td><%= nombre %></td>
    <td><%= apellido %></td>
    <td><%= ci %></td>
    <td><%= correo %></td>
    <td><%= telefono %></td>
    <td><%= cargo %></td>
    <td>
        <div class="btn-group btn-group-sm" role="group">
            <button class="btn btn-outline-primary btn-action"
                    onclick="editarPersonal('<%= id %>', '<%= nombre %>', '<%= apellido %>', '<%= ci %>', '<%= correo %>', '<%= telefono %>', '<%= cargo %>')"
                    title="Editar">
                <i class="fas fa-edit"></i>
            </button>
            <button class="btn btn-outline-info btn-action" 
                    onclick="imprimirPersonal(<%= id %>)" 
                    title="Imprimir Ficha">
                <i class="fas fa-print"></i>
            </button>
            <button class="btn btn-outline-danger btn-action" 
                    onclick="eliminarPersonal(<%= id %>)"
                    title="Eliminar">
                <i class="fas fa-trash"></i>
            </button>
        </div>
    </td>
</tr>
<%
            }
            rs.close();
            st.close();

        } else if ("guardar".equals(accion)) {
            String nombre = request.getParameter("nombre");
            String apellido = request.getParameter("apellido");
            String ci = request.getParameter("ci");
            String correo = request.getParameter("correo");
            String telefono = request.getParameter("telefono");
            String cargo = request.getParameter("cargo");

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO personales(nombre, apellido, ci, correo, telefono, cargo) VALUES (?, ?, ?, ?, ?, ?)"
            );
            ps.setString(1, nombre);
            ps.setString(2, apellido);
            ps.setString(3, ci);
            ps.setString(4, correo);
            ps.setString(5, telefono);
            ps.setString(6, cargo);
            ps.executeUpdate();
            ps.close();

            out.print("<div class='alert alert-success'>Personal registrado correctamente.</div>");

        } else if ("editar".equals(accion)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String nombre = request.getParameter("nombre");
            String apellido = request.getParameter("apellido");
            String ci = request.getParameter("ci");
            String correo = request.getParameter("correo");
            String telefono = request.getParameter("telefono");
            String cargo = request.getParameter("cargo");

            PreparedStatement ps = conn.prepareStatement(
                "UPDATE personales SET nombre=?, apellido=?, ci=?, correo=?, telefono=?, cargo=? WHERE id=?"
            );
            ps.setString(1, nombre);
            ps.setString(2, apellido);
            ps.setString(3, ci);
            ps.setString(4, correo);
            ps.setString(5, telefono);
            ps.setString(6, cargo);
            ps.setInt(7, id);
            ps.executeUpdate();
            ps.close();

            out.print("<div class='alert alert-success'>Personal actualizado correctamente.</div>");

        } else if ("eliminar".equals(accion)) {
            int id = Integer.parseInt(request.getParameter("id"));

            PreparedStatement ps = conn.prepareStatement("DELETE FROM personales WHERE id = ?");
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            out.print("<div class='alert alert-success'>Personal eliminado correctamente.</div>");

        } else {
            out.print("Acción no reconocida.");
        }

    } catch (Exception e) {
        out.print("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }
%>