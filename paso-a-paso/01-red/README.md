# Paso 1 — Red del laboratorio (objetivo 2: segmentación)

Se configuraron las IP fijas de cada VM en sus redes de VMware: Servidores (VMnet3, 10.10.20.0/24), Administración (VMnet4, 10.10.30.0/24) y NAT (internet simulado). No hay router: cada servidor tiene una tarjeta en cada red que necesita y HOST-SALTO solo está en Administración.

[← Volver al índice](../README.md)

### 1. DC01 antes: la segunda tarjeta tenía una IP automática (APIPA 169.254.x) y un gateway sobrante.

![DC01 antes: la segunda tarjeta tenía una IP automática (APIPA 169.254.x) y un gateway sobrante.](01_DC01_ipconfig_antes_APIPA.jpg)

### 2. SRV-LNX01: interfaces ens33 (Servidores), ens37 (NAT) y ens38 (Administración).

![SRV-LNX01: interfaces ens33 (Servidores), ens37 (NAT) y ens38 (Administración).](02_SRV-LNX01_ip_a.jpg)

### 3. DC01 corregido: 10.10.20.10 y 10.10.30.11, sin gateway.

![DC01 corregido: 10.10.20.10 y 10.10.30.11, sin gateway.](03_DC01_ipconfig_corregido.png)

### 4. SRV-LNX01: IP de cada interfaz y una sola ruta por defecto, por NAT.

![SRV-LNX01: IP de cada interfaz y una sola ruta por defecto, por NAT.](04_SRV-LNX01_ip_a_ip_route.png)

### 5. HOST-SALTO con 10.10.30.10: el ping a DC01 (10.10.30.11) y a SRV-LNX01 (10.10.30.12) responde.

![HOST-SALTO con 10.10.30.10: el ping a DC01 (10.10.30.11) y a SRV-LNX01 (10.10.30.12) responde.](05_HOST-SALTO_ip_a_ping_vmnet4.jpg)

### 6. HOST-SALTO no llega a la red de Servidores (10.10.20.10): las redes están aisladas.

![HOST-SALTO no llega a la red de Servidores (10.10.20.10): las redes están aisladas.](06_HOST-SALTO_ping_vmnet3_falla.jpg)

### 7. HOST-SALTO todavía tenía un gateway que había que quitar.

![HOST-SALTO todavía tenía un gateway que había que quitar.](07_HOST-SALTO_ip_route_antes.jpg)

### 8. Configuración de la conexión de HOST-SALTO con nmcli.

![Configuración de la conexión de HOST-SALTO con nmcli.](08_HOST-SALTO_completo_ip_route_nmcli.jpg)

### 9. HOST-SALTO sin gateway: solo conoce la red 10.10.30.0/24.

![HOST-SALTO sin gateway: solo conoce la red 10.10.30.0/24.](09_HOST-SALTO_sin_gateway_ip_route.jpg)
