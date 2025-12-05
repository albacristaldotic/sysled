
<nav class="navbar navbar-expand-lg navbar-dark" style="background-color: #134A8B;">
  <div class="container-fluid">
    <a class="navbar-brand text-white" href="dashboard.jsp">Casa LED</a>

    <!-- Botón de colapso para móviles -->
    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarContent"
            aria-controls="navbarContent" aria-expanded="false" aria-label="Toggle navigation">
      <span class="navbar-toggler-icon"></span>
    </button>

    <!-- Contenido colapsable -->
    <div class="collapse navbar-collapse justify-content-end" id="navbarContent">
      <form class="d-flex" action="buscador.jsp" method="get">
        <input class="form-control me-2" type="search" name="q" placeholder="Buscar..." aria-label="Buscar" required>
        <button class="btn btn-outline-light" type="submit">Buscar</button>
      </form>
    </div>
  </div>
</nav>