# Paso 8 — Objetivo 4: RDP endurecido

Se exigió NLA y TLS, y el derecho a entrar por RDP quedó solo para el grupo GG-Admins-RDP.

[← Volver al índice](../README.md)

### 1. Grupo GG-Admins-RDP creado.

![Grupo GG-Admins-RDP creado.](01_DC01_grupo_GG-Admins-RDP.png)

### 2. GPO RDP-Endurecido: NLA y TLS obligatorios.

![GPO RDP-Endurecido: NLA y TLS obligatorios.](02_DC01_GPO_RDP-Endurecido_NLA_TLS.png)

### 3. GPO: derecho de inicio de sesión por RDP solo para GG-Admins-RDP.

![GPO: derecho de inicio de sesión por RDP solo para GG-Admins-RDP.](03_DC01_GPO_derecho_RDP_solo_GG-Admins-RDP.png)

### 4. Verificación en DC01: NLA = 1 y el derecho asignado al grupo.

![Verificación en DC01: NLA = 1 y el derecho asignado al grupo.](04_DC01_NLA_1_derecho_RDP_GG-Admins-RDP.png)

### 5. RDP desde HOST-SALTO con Remmina y NLA: entra.

![RDP desde HOST-SALTO con Remmina y NLA: entra.](05_HOST-SALTO_Remmina_RDP_NLA_DC01_OK.png)

### 6. admin2 es Domain Admin pero no está en GG-Admins-RDP.

![admin2 es Domain Admin pero no está en GG-Admins-RDP.](06_DC01_admin2_DomainAdmins_sin_GG-Admins-RDP.png)

### 7. RDP con admin2 desde HOST-SALTO: rechazado.

![RDP con admin2 desde HOST-SALTO: rechazado.](07_HOST-SALTO_RDP_admin2_RECHAZADO.png)
