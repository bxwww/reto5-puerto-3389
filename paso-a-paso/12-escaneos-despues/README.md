# Paso 12 — Escaneos después

Se repitieron los mismos escaneos del diagnóstico para medir el resultado.

[← Volver al índice](../README.md)

### 1. Nmap desde Administración: DC01 solo 3389 y SRV-LNX01 solo 22.

![Nmap desde Administración: DC01 solo 3389 y SRV-LNX01 solo 22.](01_nmap_despues_admin_VMnet4.png)

### 2. Nmap desde internet (NAT): los 65 535 puertos filtrados.

![Nmap desde internet (NAT): los 65 535 puertos filtrados.](02_nmap_despues_NAT_65535_filtered.png)

### 3. SRV-LNX01: puertos en escucha después (ss -tulnp).

![SRV-LNX01: puertos en escucha después (ss -tulnp).](03_SRV-LNX01_ss_tulpn_despues.png)

### 4. SRV-LNX01: estado final sin containerd de root.

![SRV-LNX01: estado final sin containerd de root.](04_SRV-LNX01_ss_final_sin_containerd_root.png)

### 5. DC01: puertos en escucha después.

![DC01: puertos en escucha después.](05_DC01_Get-NetTCPConnection_despues.png)

### 6. DC01: firewall efectivo (ActiveStore) en Block.

![DC01: firewall efectivo (ActiveStore) en Block.](06_DC01_firewall_activestore_block.png)

### 7. Lynis tras los 7 objetivos: índice 65.

![Lynis tras los 7 objetivos: índice 65.](07_SRV-LNX01_lynis_despues_index_65.png)
