<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!-- NO HEAD, NO BODY, solo contenido central -->
<div id="categoriasContent" class="fade-in">
    <h2 class="mb-4">Gestión de Categorías</h2>

    <!-- Mensaje éxito -->
    <div id="mensaje" class="alert alert-success" style="display:none;"></div>

    <button class="btn btn-primary mb-3" data-toggle="modal" data-target="#modalCategoria" id="btnNuevo">
        <i class="fas fa-plus"></i> Nueva Categoría
    </button>

    <table class="table table-hover table-striped table-bordered">
        <thead class="table-dark">
            <tr>
                <th>ID</th>
                <th>Nombre</th>
                <th>Código</th>
                <th>Descripción</th>
                <th>Acciones</th>
            </tr>
        </thead>
        <tbody id="tablaCategorias"></tbody>
    </table>

    <!-- Modal -->
    <div class="modal fade" id="modalCategoria" tabindex="-1" role="dialog" aria-labelledby="modalCategoriaLabel" aria-hidden="true">
        <div class="modal-dialog" role="document">
            <form id="formCategoria" class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="modalCategoriaLabel">Categoría</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Cerrar">
                        <span aria-hidden="true">&times;</span>
                    </button>
                </div>
                <div class="modal-body">
                    <input type="hidden" id="campo" name="campo" value="guardar">
                    <input type="hidden" id="id" name="id" value="">

                    <div class="form-group">
                        <label for="nombre">Nombre <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="nombre" name="nombre" required maxlength="50">
                    </div>

                    <div class="form-group">
                        <label for="codigo">Código <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" id="codigo" name="codigo" required maxlength="20">
                    </div>

                    <div class="form-group">
                        <label for="descripcion">Descripción</label>
                        <textarea class="form-control" id="descripcion" name="descripcion" rows="3" maxlength="255"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" id="btnGuardar" class="btn btn-success">Guardar</button>
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cerrar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function listarCategorias() {
        $.post("categoriaControlador.jsp", { campo: "listar" }, function(data) {
            $("#tablaCategorias").html(data);
        });
    }

    function limpiarFormulario() {
        $("#formCategoria")[0].reset();
        $("#campo").val("guardar");
        $("#id").val("");
    }

    function mostrarMensaje(texto) {
        $("#mensaje").text(texto).fadeIn();
        setTimeout(() => { $("#mensaje").fadeOut(); }, 3000);
    }

    function editarCategoria(id, nombre, codigo, descripcion) {
        $("#campo").val("modificar");
        $("#id").val(id);
        $("#nombre").val(nombre);
        $("#codigo").val(codigo);
        $("#descripcion").val(descripcion);
        $("#modalCategoria").modal("show");
    }

    function eliminarCategoria(id) {
        if (confirm("¿Está seguro que desea eliminar esta categoría?")) {
            $.post("categoriaControlador.jsp", { campo: "eliminar", id: id }, function(res) {
                if (res.trim() === "ok") {
                    listarCategorias();
                    mostrarMensaje("Categoría eliminada exitosamente.");
                } else {
                    alert("Error al eliminar: " + res);
                }
            });
        }
    }

    $(document).ready(function() {
        listarCategorias();

        $("#btnNuevo").click(function() {
            limpiarFormulario();
            $("#modalCategoriaLabel").text("Nueva Categoría");
        });

        $("#btnGuardar").click(function() {
            let nombre = $("#nombre").val().trim();
            let codigo = $("#codigo").val().trim();
            let descripcion = $("#descripcion").val().trim();

            let regexNombre = /^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$/;
            let regexCodigo = /^[a-zA-Z0-9-_]+$/;

            if (!nombre) return alert("El nombre es obligatorio.");
            if (!regexNombre.test(nombre)) return alert("El nombre solo debe contener letras y espacios.");

            if (!codigo) return alert("El código es obligatorio.");
            if (!regexCodigo.test(codigo)) return alert("El código solo puede contener letras, números, guiones y guiones bajos.");

            if (descripcion.length > 0 && descripcion.length < 5) return alert("La descripción debe tener al menos 5 caracteres o estar vacía.");

            let datos = $("#formCategoria").serialize();

            $.post("categoriaControlador.jsp", datos, function(res) {
                if (res.includes("codigo_duplicado")) {
                    alert("El código ya está registrado.");
                } else if (res.includes("nombre_duplicado")) {
                    alert("El nombre ya está registrado.");
                } else if (res.trim() === "ok") {
                    $("#modalCategoria").modal("hide");
                    listarCategorias();
                    limpiarFormulario();
                    mostrarMensaje("Categoría guardada/modificada exitosamente.");
                } else {
                    alert("Error al guardar: " + res);
                }
            }).fail(function() {
                alert("Error en la conexión.");
            });
        });
    });
</script>
