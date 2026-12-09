# Paso 3 — Docker y la aplicación web en SRV-LNX01

Se instaló Docker y se levantó el stack del caso con Docker Compose: Nginx (proxy), WordPress (aplicación) y MariaDB (base de datos).

[← Volver al índice](../README.md)

### 1. Docker instalado en SRV-LNX01.

![Docker instalado en SRV-LNX01.](01_SRV-LNX01_docker_instalado.jpg)

### 2. Al inicio SSH aceptaba contraseña desde HOST-SALTO (estado inseguro del caso).

![Al inicio SSH aceptaba contraseña desde HOST-SALTO (estado inseguro del caso).](02_HOST-SALTO_ssh_password_SRV-LNX01.png)

### 3. Archivos del stack y docker-compose.yml válido.

![Archivos del stack y docker-compose.yml válido.](03_SRV-LNX01_archivos_stack_compose_ok.png)

### 4. docker-compose.yml corregido y validado.

![docker-compose.yml corregido y validado.](04_SRV-LNX01_compose_corregido_ok.png)

### 5. Stack levantado: contenedores en ejecución y la web responde con curl.

![Stack levantado: contenedores en ejecución y la web responde con curl.](05_SRV-LNX01_stack_up_ps_curl.png)
