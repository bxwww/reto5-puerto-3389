# Paso 7 — Objetivo 3: firewall de Windows por GPO

Se creó la GPO FW-Servidores-Denegacion-por-defecto: bloquea todo lo entrante en los tres perfiles, no permite reglas locales y solo deja RDP desde 10.10.30.0/24.

[← Volver al índice](../README.md)

### 1. Problema: las tarjetas de DC01 estaban en perfil Public.

![Problema: las tarjetas de DC01 estaban en perfil Public.](01_DC01_perfiles_red_Public.png)

### 2. Aun con NLA ajustado, el perfil seguía en Public.

![Aun con NLA ajustado, el perfil seguía en Public.](02_DC01_NLA_timeout_sigue_Public.png)

### 3. Solucionado: las tarjetas pasan a perfil DomainAuthenticated.

![Solucionado: las tarjetas pasan a perfil DomainAuthenticated.](03_DC01_perfiles_DomainAuthenticated.png)

### 4. DNS correcto y GPO creada y vinculada.

![DNS correcto y GPO creada y vinculada.](04_DC01_DNS_ok_GPO_creada_vinculada.png)

### 5. GPO: los tres perfiles en Block y la regla de RDP.

![GPO: los tres perfiles en Block y la regla de RDP.](05_DC01_GPO_perfiles_Block_regla_RDP.png)

### 6. gpupdate aplicado: el ActiveStore muestra Block y la regla de RDP.

![gpupdate aplicado: el ActiveStore muestra Block y la regla de RDP.](06_DC01_gpupdate_ActiveStore_Block_RDP.png)

### 7. Nmap desde HOST-SALTO a DC01: solo el 3389 abierto.

![Nmap desde HOST-SALTO a DC01: solo el 3389 abierto.](07_HOST-SALTO_nmap_DC01_solo_3389_open.png)

### 8. Exportación de la GPO en HTML y backup.

![Exportación de la GPO en HTML y backup.](08_DC01_exportacion_GPO_html_backup.png)
