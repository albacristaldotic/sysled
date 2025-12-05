<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - SYSLED</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --primary-color: #134A8B;
            --secondary-color: #3498db;
            --accent-color: #3498db;
            --light-bg: #f8f9fa;
            --dark-text: #2c3e50;
        }
        
        body {
            background: linear-gradient(135deg, var(--primary-color) 0%, var(--secondary-color) 100%);
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            overflow: hidden;
        }
        
        .login-container {
            position: relative;
            width: 100%;
            max-width: 400px;
            z-index: 2;
        }
        
        .login-card {
            background-color: white;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.15);
            overflow: hidden;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        
        .login-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
        }
        
        .login-header {
            background-color: var(--primary-color);
            color: white;
            padding: 25px;
            text-align: center;
            position: relative;
        }
        
        .login-header::after {
            content: '';
            position: absolute;
            bottom: -20px;
            left: 50%;
            transform: translateX(-50%);
            width: 40px;
            height: 40px;
            background-color: var(--primary-color);
            border-radius: 50%;
            z-index: -1;
        }
        
        .login-logo {
            font-size: 2.5rem;
            margin-bottom: 10px;
        }
        
        .login-body {
            padding: 30px 25px 25px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-label {
            font-weight: 500;
            margin-bottom: 8px;
            color: var(--dark-text);
            display: flex;
            align-items: center;
        }
        
        .form-control {
            padding: 12px 15px;
            border-radius: 8px;
            border: 1px solid #ddd;
            transition: all 0.3s;
        }
        
        .form-control:focus {
            border-color: var(--secondary-color);
            box-shadow: 0 0 0 0.2rem rgba(52, 152, 219, 0.25);
        }
        
        .btn-login {
            background-color: var(--primary-color);
            border: none;
            color: white;
            padding: 12px;
            border-radius: 8px;
            width: 100%;
            font-weight: 600;
            transition: background-color 0.3s;
            margin-top: 10px;
        }
        
        .btn-login:hover {
            background-color: #0d3a6e;
        }
        
        .btn-register {
            background-color: var(--accent-color);
            border: none;
            color: white;
            padding: 12px;
            border-radius: 8px;
            width: 100%;
            font-weight: 600;
            transition: background-color 0.3s;
            margin-top: 10px;
        }
        
        .btn-register:hover {
            background-color: #2980b9;
        }
        
        .alert {
            padding: 10px 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: none;
        }
        
        .floating-shapes {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            z-index: 1;
        }
        
        .shape {
            position: absolute;
            background-color: rgba(255, 255, 255, 0.1);
            border-radius: 50%;
        }
        
        .shape-1 {
            width: 250px;
            height: 250px;
            top: -100px;
            right: -100px;
        }
        
        .shape-2 {
            width: 150px;
            height: 150px;
            bottom: -50px;
            left: -50px;
        }
        
        .shape-3 {
            width: 80px;
            height: 80px;
            top: 50%;
            left: 30%;
        }
        
        .password-toggle {
            cursor: pointer;
            transition: color 0.3s;
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            z-index: 3;
            color: #6c757d;
            background: none;
            border: none;
            padding: 5px;
        }
        
        .password-toggle:hover {
            color: var(--secondary-color);
        }
        
        .password-container {
            position: relative;
        }
        
        .password-container input {
            padding-right: 45px !important;
        }
        
        /* SOLUCIÓN DEFINITIVA: Eliminar completamente el ojo nativo */
        input[type="password"] {
            -webkit-text-security: disc !important;
        }
        
        /* Ocultar el ojo nativo de Chrome */
        input::-webkit-credentials-auto-fill-button {
            visibility: hidden;
            display: none !important;
            pointer-events: none;
            position: absolute;
            right: -1000px;
        }
        
        /* Para otros navegadores */
        input[type="password"]::-ms-reveal,
        input[type="password"]::-ms-clear {
            display: none;
        }
        
        .login-footer {
            text-align: center;
            margin-top: 20px;
            padding-top: 20px;
            border-top: 1px solid #eee;
        }
        
        @media (max-width: 576px) {
            .login-container {
                padding: 0 15px;
            }
            
            .login-card {
                border-radius: 10px;
            }
            
            .login-header {
                padding: 20px;
            }
            
            .login-body {
                padding: 25px 20px 20px;
            }
        }
    </style>
</head>
<body>
    <div class="floating-shapes">
        <div class="shape shape-1"></div>
        <div class="shape shape-2"></div>
        <div class="shape shape-3"></div>
    </div>
    
    <div class="login-container">
        <div class="login-card">
            <div class="login-header">
                <div class="login-logo">
                    <i class="fas fa-lightbulb"></i>
                </div>
                <h3>SYSLED</h3>
                <p>Sistema de gestión</p>
            </div>
            
            <div class="login-body">
                <div class="alert alert-danger" id="errorAlert" role="alert">
                    <i class="fas fa-exclamation-circle me-2"></i>
                    <span id="errorMessage"></span>
                </div>
                
                <div class="alert alert-success" id="successAlert" role="alert" style="display: none;">
                    <i class="fas fa-check-circle me-2"></i>
                    <span id="successMessage"></span>
                </div>
                
                <form action="loginControlador.jsp" method="post" id="loginForm">
                    <div class="form-group">
                        <label for="username" class="form-label">
                            <i class="fas fa-user me-2"></i>Usuario
                        </label>
                        <input type="text" class="form-control" id="username" name="username" placeholder="Ingresa tu usuario" required autofocus>
                    </div>
                    
                    <div class="form-group">
                        <label for="password" class="form-label">
                            <i class="fas fa-lock me-2"></i>Contraseña
                        </label>
                        <div class="password-container">
                            <input type="text" class="form-control" id="password" name="password" placeholder="Ingresa tu contraseña" required autocomplete="off">
                            <button type="button" class="password-toggle" id="passwordToggle">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                    </div>
                    
                    <button type="submit" class="btn btn-login">
                        <i class="fas fa-sign-in-alt me-2"></i>Iniciar Sesión
                    </button>
                </form>
                
                <div class="login-footer">
                    <p class="mb-3">¿No tienes una cuenta?</p>
                    <button type="button" class="btn btn-register" id="btnRegistrarse">
                        <i class="fas fa-user-plus me-2"></i>Registrarse
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal de Registro -->
    <div class="modal fade" id="modalRegistro" tabindex="-1" aria-labelledby="modalRegistroLabel" aria-hidden="true">
        <div class="modal-dialog">
            <form id="formRegistro" class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="modalRegistroLabel">Registro de Usuario</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                  <div class="mb-3">
    <label for="reg_username" class="form-label">Nombre de Usuario <span class="text-danger">*</span></label>
    <input type="text" class="form-control" name="username" id="reg_username"
           required minlength="4" maxlength="50"
           title="Debe tener al menos 4 caracteres">
    <div class="form-text">Mínimo 4 caracteres</div>
</div>



                    <div class="mb-3">
                        <label for="reg_rol" class="form-label">Rol <span class="text-danger">*</span></label>
                        <select class="form-control" name="rol" id="reg_rol" required>
                            <option value="">Seleccione un rol</option>
                            <option value="admin">Administrador</option>
                            <option value="usuario">Usuario</option>
                        </select>
                    </div>

                    <div class="mb-3 password-container">
                        <label for="reg_password" class="form-label">Contraseña <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="password" id="reg_password" 
                               autocomplete="new-password" minlength="6" required autocomplete="off">
                        <button type="button" class="password-toggle toggle-reg-password">
                            <i class="fas fa-eye"></i>
                        </button>
                        <div class="form-text">Mínimo 6 caracteres</div>
                    </div>

                    <div class="mb-3 password-container">
                        <label for="reg_confirm_password" class="form-label">Confirmar Contraseña <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="confirm_password" id="reg_confirm_password" 
                               autocomplete="new-password" minlength="6" required autocomplete="off">
                        <button type="button" class="password-toggle toggle-reg-confirm-password">
                            <i class="fas fa-eye"></i>
                        </button>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-success">
                        <i class="fas fa-save me-1"></i> Registrar
                    </button>
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> Cancelar
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Cambiar todos los inputs a tipo password inicialmente
            const passwordInput = document.getElementById('password');
            const regPasswordInput = document.getElementById('reg_password');
            const regConfirmPasswordInput = document.getElementById('reg_confirm_password');
            
            // Inicialmente son tipo password (pero usando text para evitar el ojo nativo)
            passwordInput.type = 'password';
            regPasswordInput.type = 'password';
            regConfirmPasswordInput.type = 'password';
            
            // Mostrar/ocultar contraseña del login
            const passwordToggle = document.getElementById('passwordToggle');
            
            passwordToggle.addEventListener('click', function() {
                if (passwordInput.type === 'password') {
                    passwordInput.type = 'text';
                    passwordToggle.innerHTML = '<i class="fas fa-eye-slash"></i>';
                } else {
                    passwordInput.type = 'password';
                    passwordToggle.innerHTML = '<i class="fas fa-eye"></i>';
                }
            });
            
            // Toggle para contraseñas del modal de registro
            document.querySelectorAll('.toggle-reg-password, .toggle-reg-confirm-password').forEach(toggle => {
                toggle.addEventListener('click', function() {
                    const targetId = this.classList.contains('toggle-reg-password') ? 'reg_password' : 'reg_confirm_password';
                    const passwordInput = document.getElementById(targetId);
                    
                    if (passwordInput.type === 'password') {
                        passwordInput.type = 'text';
                        this.innerHTML = '<i class="fas fa-eye-slash"></i>';
                    } else {
                        passwordInput.type = 'password';
                        this.innerHTML = '<i class="fas fa-eye"></i>';
                    }
                });
            });
            
            // Validación del formulario de login
            const loginForm = document.getElementById('loginForm');
            const errorAlert = document.getElementById('errorAlert');
            const errorMessage = document.getElementById('errorMessage');
            const successAlert = document.getElementById('successAlert');
            const successMessage = document.getElementById('successMessage');
            
            loginForm.addEventListener('submit', function(e) {
                const username = document.getElementById('username').value.trim();
                const password = document.getElementById('password').value.trim();
                
                if (username === '' || password === '') {
                    e.preventDefault();
                    showError('Por favor, completa todos los campos');
                }
            });
            
            // Mostrar modal de registro
            document.getElementById('btnRegistrarse').addEventListener('click', function() {
                const modal = new bootstrap.Modal(document.getElementById('modalRegistro'));
                modal.show();
            });
            
            // Validación del formulario de registro
            document.getElementById('formRegistro').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const username = document.getElementById('reg_username').value.trim();
                const password = document.getElementById('reg_password').value;
                const confirmPassword = document.getElementById('reg_confirm_password').value;
                const rol = document.getElementById('reg_rol').value;
                
                // Validaciones
                if (!/^[a-zA-Z0-9_]{4,50}$/.test(username)) {
                    showError('Nombre de usuario inválido. Solo se permiten letras, números y guiones bajos (mínimo 4 caracteres).');
                    return;
                }
                
                if (password.length < 6) {
                    showError('La contraseña debe tener al menos 6 caracteres.');
                    return;
                }
                
                if (password !== confirmPassword) {
                    showError('Las contraseñas no coinciden.');
                    return;
                }
                
                if (!rol) {
                    showError('Debe seleccionar un rol.');
                    return;
                }
                
                // Enviar registro
                registrarUsuario(username, password, rol);
            });
            
            function registrarUsuario(username, password, rol) {
                const formData = new FormData();
                formData.append('campo', 'guardar');
                formData.append('username', username);
                formData.append('password', password);
                formData.append('rol', rol);
                formData.append('confirm_password', password);
                
                fetch('loginControlador.jsp', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.text())
                .then(data => {
                    if (data.includes('username_duplicado')) {
                        showError('El nombre de usuario ya está registrado.');
                    } else if (data.trim() === 'ok') {
                        // Cerrar modal y mostrar mensaje de éxito
                        bootstrap.Modal.getInstance(document.getElementById('modalRegistro')).hide();
                        showSuccess('Usuario registrado correctamente. Ahora puede iniciar sesión.');
                        document.getElementById('formRegistro').reset();
                    } else {
                        showError('Error al registrar usuario: ' + data);
                    }
                })
                .catch(error => {
                    showError('Error de conexión: ' + error);
                });
            }
            
            function showError(message) {
                errorMessage.textContent = message;
                errorAlert.style.display = 'block';
                successAlert.style.display = 'none';
                
                setTimeout(() => {
                    errorAlert.style.display = 'none';
                }, 5000);
            }
            
            function showSuccess(message) {
                successMessage.textContent = message;
                successAlert.style.display = 'block';
                errorAlert.style.display = 'none';
                
                setTimeout(() => {
                    successAlert.style.display = 'none';
                }, 5000);
            }
            
            // Verificar si hay parámetros de error o éxito en la URL
            const urlParams = new URLSearchParams(window.location.search);
            const errorParam = urlParams.get('error');
            const successParam = urlParams.get('success');
            
            if (errorParam) {
                showError(decodeURIComponent(errorParam));
            }
            
            if (successParam) {
                showSuccess(decodeURIComponent(successParam));
            }
        });
    </script>
</body>
</html>