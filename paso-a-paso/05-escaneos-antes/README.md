# Paso 5 — Diagnóstico antes (objetivo 1)

Se midió la exposición inicial con ss, Get-NetTCPConnection, Nmap, ssh-audit y Lynis.

[← Volver al índice](../README.md)

### 1. SRV-LNX01: puertos en escucha con ss -tulnp.

![SRV-LNX01: puertos en escucha con ss -tulnp.](01_SRV-LNX01_ss_tulpn_antes.png)

### 2. DC01: puertos en escucha con Get-NetTCPConnection.

![DC01: puertos en escucha con Get-NetTCPConnection.](02_DC01_Get-NetTCPConnection_antes.png)

### 3. Nmap desde internet (NAT) a SRV-LNX01: 22, 80, 3306 y 8080 abiertos.

![Nmap desde internet (NAT) a SRV-LNX01: 22, 80, 3306 y 8080 abiertos.](03_FEDORA_nmap_antes_SRV-LNX01_NAT.png)

### 4. Nmap y ssh-audit instalados en HOST-SALTO; luego se le retiró la tarjeta NAT.

![Nmap y ssh-audit instalados en HOST-SALTO; luego se le retiró la tarjeta NAT.](04_HOST-SALTO_nmap_ssh-audit_instalados_NAT_retirada.png)

### 5. Nmap desde Administración: DC01 con 25 puertos y SRV-LNX01 con 4.

![Nmap desde Administración: DC01 con 25 puertos y SRV-LNX01 con 4.](05_HOST-SALTO_nmap_antes_admin_VMnet4.png)

### 6. ssh-audit a SRV-LNX01: fallos (rojo) y avisos (amarillo).

![ssh-audit a SRV-LNX01: fallos (rojo) y avisos (amarillo).](06_HOST-SALTO_ssh-audit_antes_parte1.png)

### 7. ssh-audit: recomendaciones de algoritmos a quitar.

![ssh-audit: recomendaciones de algoritmos a quitar.](07_HOST-SALTO_ssh-audit_antes_recomendaciones.png)

### 8. Lynis en SRV-LNX01: índice de hardening 58.

![Lynis en SRV-LNX01: índice de hardening 58.](08_SRV-LNX01_lynis_antes_hardening_index_58.png)

### 9. Lynis: advertencias y sugerencias iniciales.

![Lynis: advertencias y sugerencias iniciales.](09_SRV-LNX01_lynis_antes_warnings_suggestions.png)
