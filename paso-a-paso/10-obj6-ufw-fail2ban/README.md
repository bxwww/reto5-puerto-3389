# Paso 10 — Objetivo 6: UFW y fail2ban

UFW quedó con denegación por defecto y fail2ban bloquea en UFW la IP que falle 3 veces por SSH. Aquí también se descubrió que Docker se salta UFW.

[← Volver al índice](../README.md)

### 1. UFW inactivo al inicio.

![UFW inactivo al inicio.](01_ufw_status_antes_inactive.png)

### 2. Política por defecto: denegar entrantes y permitir salientes.

![Política por defecto: denegar entrantes y permitir salientes.](02_ufw_default_deny_in_allow_out.png)

### 3. SSH limitado (limit) solo desde Administración.

![SSH limitado (limit) solo desde Administración.](03_ufw_limit_ssh_admin.png)

### 4. Web (80) permitida desde la red de usuarios.

![Web (80) permitida desde la red de usuarios.](04_ufw_allow_web_usuarios.png)

### 5. Registro (logging) de UFW activado.

![Registro (logging) de UFW activado.](05_ufw_logging_enable.png)

### 6. UFW activo con sus reglas.

![UFW activo con sus reglas.](06_ufw_status_despues_active.png)

### 7. fail2ban instalado.

![fail2ban instalado.](07_fail2ban_instalado.png)

### 8. Configuración jail.local (banaction = ufw).

![Configuración jail.local (banaction = ufw).](08_jail_local.png)

### 9. fail2ban activo con la jaula sshd.

![fail2ban activo con la jaula sshd.](09_fail2ban_activo_jail_sshd.png)

### 10. Prueba: HOST-SALTO baneado tras 3 intentos fallidos.

![Prueba: HOST-SALTO baneado tras 3 intentos fallidos.](10_prueba_baneo_host_salto.png)

### 11. El ban aparece en UFW; luego se desbloquea con unbanip.

![El ban aparece en UFW; luego se desbloquea con unbanip.](11_ban_en_ufw_y_unbanip.png)

### 12. Contenedores de Docker en ejecución.

![Contenedores de Docker en ejecución.](12_docker_contenedores_up.png)

### 13. Hallazgo: con UFW en deny, Nmap sigue viendo 80, 8080 y 3306 (Docker se salta UFW).

![Hallazgo: con UFW en deny, Nmap sigue viendo 80, 8080 y 3306 (Docker se salta UFW).](13_nmap_docker_salta_ufw.png)

### 14. Exportación de las reglas de UFW.

![Exportación de las reglas de UFW.](14_export_reglas_ufw.png)

### 15. Snapshot del objetivo 6.

![Snapshot del objetivo 6.](15_snapshot_objetivo6.png)
