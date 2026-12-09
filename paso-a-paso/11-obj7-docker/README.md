# Paso 11 — Objetivo 7: Docker sin exponer la base de datos

Se quitaron los puertos publicados de la aplicación y la base de datos, la web quedó ligada a 10.10.20.20:80, se separaron redes frontend y backend (interna) y Docker pasó a modo rootless.

[← Volver al índice](../README.md)

### 1. docker-compose.yml sin los puertos 8080 y 3306.

![docker-compose.yml sin los puertos 8080 y 3306.](01_compose_sin_puertos_8080_3306.png)

### 2. Redes frontend y backend definidas; configuración válida.

![Redes frontend y backend definidas; configuración válida.](02_compose_redes_config_ok.png)

### 3. docker ps después: solo el proxy publicado en 10.10.20.20:80.

![docker ps después: solo el proxy publicado en 10.10.20.20:80.](03_docker_ps_despues.png)

### 4. Aislamiento de redes comprobado; la web funciona.

![Aislamiento de redes comprobado; la web funciona.](04_redes_aislamiento_web_ok.png)

### 5. Nmap desde Administración, antes y después.

![Nmap desde Administración, antes y después.](05_nmap_admin_antes_vs_despues.png)

### 6. Nmap desde internet (NAT), antes y después.

![Nmap desde internet (NAT), antes y después.](06_nmap_NAT_antes_vs_despues.png)

### 7. Snapshot del objetivo 7.

![Snapshot del objetivo 7.](07_snapshot_objetivo7.png)

### 8. El instalador de Docker rootless pide un perfil de AppArmor.

![El instalador de Docker rootless pide un perfil de AppArmor.](08_rootless_instalador_pide_apparmor.png)

### 9. Perfil de AppArmor para rootlesskit.

![Perfil de AppArmor para rootlesskit.](09_perfil_apparmor_rootlesskit.png)

### 10. Docker rootless instalado.

![Docker rootless instalado.](10_docker_rootless_instalado.png)

### 11. docker compose up sin sudo.

![docker compose up sin sudo.](11_compose_up_sin_sudo.png)

### 12. dockerd corriendo como usradmin, no como root.

![dockerd corriendo como usradmin, no como root.](12_dockerd_usradmin_rootless.png)

### 13. Nmap desde Administración con Docker rootless.

![Nmap desde Administración con Docker rootless.](13_nmap_admin_con_rootless.png)

### 14. Snapshot con Docker rootless.

![Snapshot con Docker rootless.](14_snapshot_docker_rootless.png)
