# Paso 9 — Objetivo 5: SSH endurecido

SSH quedó solo con llaves, sin root, solo para el grupo ssh-admins y con algoritmos seguros.

[← Volver al índice](../README.md)

### 1. HOST-SALTO: llave creada, copiada con ssh-copy-id y acceso con llave.

![HOST-SALTO: llave creada, copiada con ssh-copy-id y acceso con llave.](01_HOST-SALTO_ssh-copy-id_login_con_clave.png)

### 2. SRV-LNX01: el registro muestra Accepted publickey.

![SRV-LNX01: el registro muestra Accepted publickey.](02_SRV-LNX01_auth_log_Accepted_publickey.png)

### 3. Grupo ssh-admins con el usuario usradmin.

![Grupo ssh-admins con el usuario usradmin.](03_SRV-LNX01_grupo_ssh-admins_usradmin.png)

### 4. Archivo 01-hardening.conf completo y sintaxis correcta.

![Archivo 01-hardening.conf completo y sintaxis correcta.](04_SRV-LNX01_01-hardening_kex_completo_SINTAXIS_OK.png)

### 5. Configuración efectiva de SSH (sshd -T) después.

![Configuración efectiva de SSH (sshd -T) después.](05_SRV-LNX01_sshd-T_despues.png)

### 6. Pruebas: llave OK; contraseña y root denegados.

![Pruebas: llave OK; contraseña y root denegados.](06_HOST-SALTO_pruebas_clave_OK_password_y_root_denegados.png)

### 7. ssh-audit después: sin fallos ni avisos.

![ssh-audit después: sin fallos ni avisos.](07_HOST-SALTO_ssh-audit_despues_sin_fail_ni_warn.png)
