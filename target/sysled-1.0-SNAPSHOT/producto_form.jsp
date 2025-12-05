<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<jsp:include page="conexion.jsp" />

<%
int id = 0;
String nombre = "", descripcion = "", codigo = "", categoria = "";
double precio = 0.0;
int cantidad = 0;

if (request.getParameter("id") != null) {
    id = Integer.parseInt(request.getParameter("id"));
    try {
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM productos WHERE id = ?");
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            nombre = rs.getString("nombre");
            descripcion = rs.getString("descripcion");
            codigo = rs.getString("codigo");
            precio = rs.getDouble("precio");
            cantidad = rs.getInt("cantidad");
            categoria = rs.getString("categoria");
        }
        rs.close();
        ps.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error cargando producto: " + e.getMessage() + "</div>");
    }
}

List<String> categoriasDisponibles = new ArrayList<>();
try {
    Statement st = conn.createStatement();
    ResultSet rs = st.executeQuery("SELECT DISTINCT categoria FROM productos ORDER BY categoria");
    while (rs.next()) {
        categoriasDisponibles.add(rs.getString("categoria"));
    }
    rs.close();
    st.close();
} catch (Exception e) {
    out.println("<div class='alert alert-danger'>Error cargando categorías: " + e.getMessage() + "</div>");
}
%>

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title><%= id == 0 ? "Agregar Producto" : "Editar Producto" %> - CASA LED</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
  <style>
    body {
      display: flex;
      min-height: 100vh;
      background-color: #f4f6f9;
    }
    main {
      flex-grow: 1;
      margin-left: 220px;
      padding: 20px;
    }
    .card {
      border-radius: 10px;
      box-shadow: 0 0 15px rgba(0, 0, 0, 0.1);
    }
    .required-label::after {
      content: " *";
      color: #dc3545;
    }
    .gs-symbol {
      color: #28a745;
      font-weight: bold;
    }
    @media (max-width: 768px) {
      main {
        margin-left: 0;
      }
    }
  </style>
</head>
<body>

  <jsp:include page="sidebar.jsp" />
  
  <main>
    <jsp:include page="navbar.jsp" />
    
    <div class="container-fluid">
      <div class="card">
        <div class="card-header bg-primary text-white">
          <h5 class="mb-0"><i class="fas fa-box me-2"></i><%= id == 0 ? "Agregar Nuevo Producto" : "Editar Producto #" + id %></h5>
        </div>
        <div class="card-body">
          <form method="post" action="producto_save.jsp" id="productoForm">
            <input type="hidden" name="id" value="<%= id %>">
            
            <div class="row mb-3">
              <div class="col-md-6">
                <label for="nombre" class="form-label required-label">Nombre</label>
                <input type="text" class="form-control" id="nombre" name="nombre" value="<%= nombre %>" required>
              </div>
              <div class="col-md-6">
                <label for="codigo" class="form-label required-label">Código</label>
                <input type="text" class="form-control" id="codigo" name="codigo" value="<%= codigo %>" required>
                <div class="form-text text-danger" id="codigoHelp"></div>
              </div>
            </div>

            <div class="row mb-3">
              <div class="col-md-12">
                <label for="descripcion" class="form-label">Descripción</label>
                <textarea class="form-control" id="descripcion" name="descripcion" rows="2"><%= descripcion %></textarea>
              </div>
            </div>

            <div class="row mb-3">
              <div class="col-md-4">
                <label for="precio" class="form-label required-label">Precio</label>
                <div class="input-group">
                  <span class="input-group-text">Gs.</span>
                  <input type="number" class="form-control" name="precio" id="precio" min="0" step="100" value="<%= (int)precio %>" required>
                </div>
              </div>
              <div class="col-md-4">
                <label for="cantidad" class="form-label required-label">Cantidad</label>
                <input type="number" class="form-control" name="cantidad" id="cantidad" min="0" value="<%= cantidad %>" required>
              </div>
              <div class="col-md-4">
                <label for="categoria" class="form-label required-label">Categoría</label>
                <select class="form-select" name="categoria" id="categoria" required>
                  <option value="">Seleccione una categoría...</option>
                  <% for (String cat : categoriasDisponibles) { %>
                    <option value="<%= cat %>" <%= cat.equals(categoria) ? "selected" : "" %>><%= cat %></option>
                  <% } %>
                  <option value="[NUEVA CATEGORÍA]">-- Agregar nueva categoría --</option>
                </select>
                <input type="text" class="form-control mt-2" id="nuevaCategoria" name="nuevaCategoria" placeholder="Nueva categoría" style="display: none;">
              </div>
            </div>

            <div class="d-flex justify-content-end gap-2 mt-4">
              <a href="productos.jsp" class="btn btn-secondary">
                <i class="fas fa-arrow-left me-2"></i>Cancelar
              </a>
              <button type="submit" class="btn btn-success">
                <i class="fas fa-save me-2"></i><%= id == 0 ? "Guardar" : "Actualizar" %>
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  </main>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
  <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
  <script>
    $(function() {
      $('#categoria').change(function() {
        if ($(this).val() === '[NUEVA CATEGORÍA]') {
          $('#nuevaCategoria').show().focus();
        } else {
          $('#nuevaCategoria').hide().val('');
        }
      });

      $('#codigo').on('blur', function() {
        const codigo = $(this).val();
        const id = $('input[name="id"]').val();
        if (codigo.trim() !== '') {
          $.get('producto_validar.jsp', {
            campo: 'codigo',
            valor: codigo,
            id: id
          }, function(res) {
            if (res.trim() !== '') {
              $('#codigoHelp').text(res);
              $('#codigo').addClass('is-invalid');
            } else {
              $('#codigoHelp').text('');
              $('#codigo').removeClass('is-invalid');
            }
          });
        }
      });

      $('#productoForm').submit(function(e) {
        if ($('#categoria').val() === '[NUEVA CATEGORÍA]') {
          const nueva = $('#nuevaCategoria').val().trim();
          if (nueva === '') {
            alert('Debe ingresar un nombre para la nueva categoría.');
            $('#nuevaCategoria').focus();
            e.preventDefault();
            return false;
          }
          $('#categoria').append(`<option value="${nueva}" selected>${nueva}</option>`);
        }

        if ($('#codigo').hasClass('is-invalid')) {
          alert('Corrija el código del producto.');
          e.preventDefault();
        }
      });
    });
  </script>
</body>
</html>
