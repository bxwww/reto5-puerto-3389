# Paso 14 — Scripts de verificación

check-exposure.sh (Linux) y Test-OpenPorts.ps1 (Windows) revisan la exposición y terminan con código 0 si no hay hallazgos.

[← Volver al índice](../README.md)

### 1. check-exposure.sh en SRV-LNX01: 0 hallazgos.

![check-exposure.sh en SRV-LNX01: 0 hallazgos.](01_check-exposure_srv-lnx01_0_hallazgos.png)

### 2. Con -p 22 detecta el 80 como no autorizado (ALERTA) y exporta el resultado.

![Con -p 22 detecta el 80 como no autorizado (ALERTA) y exporta el resultado.](02_check-exposure_detecta_alerta_y_export.png)

### 3. Copia de resultados con scp desde HOST-SALTO; se ve el banner de SSH.

![Copia de resultados con scp desde HOST-SALTO; se ve el banner de SSH.](03_scp_hostsalto_banner_ssh.png)

### 4. Primera versión de Test-OpenPorts.ps1: falsos positivos por reglas locales.

![Primera versión de Test-OpenPorts.ps1: falsos positivos por reglas locales.](04_Test-OpenPorts_v1_falso_positivo_reglas_locales.png)

### 5. Test-OpenPorts.ps1 corregido en DC01: 0 hallazgos.

![Test-OpenPorts.ps1 corregido en DC01: 0 hallazgos.](05_Test-OpenPorts_DC01_0_hallazgos.png)

### 6. Evidencias de DC01 copiadas a la carpeta compartida.

![Evidencias de DC01 copiadas a la carpeta compartida.](06_DC01_evidencias_copiadas.png)
