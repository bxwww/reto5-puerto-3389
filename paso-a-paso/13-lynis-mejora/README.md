# Paso 13 — Mejora de Lynis de 65 a 88

Se aplicaron las sugerencias de Lynis por bloques y se volvió a medir después de cada uno. El detalle está en srv-lnx01/lynis/MEJORA_LYNIS.md.

[← Volver al índice](../README.md)

### 1. Sugerencias de Lynis con índice 65.

![Sugerencias de Lynis con índice 65.](01_lynis_sugerencias_despues_65.png)

### 2. Bloque A: actualizaciones, paquetes y servicios de auditoría.

![Bloque A: actualizaciones, paquetes y servicios de auditoría.](02_bloqueA_paquetes_servicios.png)

### 3. Bloque B: login.defs y caducidad de contraseñas (chage).

![Bloque B: login.defs y caducidad de contraseñas (chage).](03_bloqueB_login_defs_chage.png)

### 4. Bloques C y D: módulos bloqueados, banner legal y sin volcados de memoria.

![Bloques C y D: módulos bloqueados, banner legal y sin volcados de memoria.](04_bloqueCD_modprobe_banner_core.png)

### 5. Bloque E: parámetros del kernel (sysctl).

![Bloque E: parámetros del kernel (sysctl).](05_bloqueE_sysctl.png)

### 6. Reinicio: los contenedores vuelven solos (restart policy).

![Reinicio: los contenedores vuelven solos (restart policy).](06_reinicio_compose_restart_policy.png)

### 7. Lynis: índice 82.

![Lynis: índice 82.](07_lynis_index_82.png)

### 8. Detalle de lo pendiente con 82.

![Detalle de lo pendiente con 82.](08_detalle_pendientes_82.png)

### 9. Reglas de auditd cargadas.

![Reglas de auditd cargadas.](09_auditd_reglas_cargadas.png)

### 10. Tras reiniciar: sysctl aplicado, Postfix solo local y Docker en marcha.

![Tras reiniciar: sysctl aplicado, Postfix solo local y Docker en marcha.](10_tras_reinicio_sysctl_postfix_docker.png)

### 11. Lynis: índice 84.

![Lynis: índice 84.](11_lynis_index_84.png)

### 12. Detalle de SSH-7408 y nombre de dominio (FQDN).

![Detalle de SSH-7408 y nombre de dominio (FQDN).](12_ssh7408_detalle_y_dominio.png)

### 13. Lynis: índice 85.

![Lynis: índice 85.](13_lynis_index_85.png)

### 14. /tmp separado (tmp.mount) y rondas de cifrado de PAM.

![/tmp separado (tmp.mount) y rondas de cifrado de PAM.](14_tmp_mount_pam_rounds.png)

### 15. Lynis: índice 85 tras el cambio de /tmp.

![Lynis: índice 85 tras el cambio de /tmp.](15_lynis_index_85_tras_tmp.png)

### 16. Pruebas que aún dan puntos parciales.

![Pruebas que aún dan puntos parciales.](16_pruebas_con_puntos_parciales.png)

### 17. Lynis final: índice 88.

![Lynis final: índice 88.](17_lynis_index_88_final.png)

### 18. Snapshot con Lynis 88.

![Snapshot con Lynis 88.](18_snapshot_lynis88.png)
