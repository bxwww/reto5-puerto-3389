# Paso 2 — Controlador de dominio en DC01

Se instaló Active Directory Domain Services y se creó el dominio contactopanama.local. El DNS se dejó escuchando solo en la red de Servidores.

[← Volver al índice](../README.md)

### 1. Instalación del rol AD DS con Install-WindowsFeature.

![Instalación del rol AD DS con Install-WindowsFeature.](01_DC01_Install-WindowsFeature_ADDS.jpg)

### 2. Dominio creado (Get-ADDomain) y servicios de AD en ejecución.

![Dominio creado (Get-ADDomain) y servicios de AD en ejecución.](02_DC01_Get-ADDomain_servicios.png)

### 3. Registros DNS del controlador y configuración de red (ipconfig /all).

![Registros DNS del controlador y configuración de red (ipconfig /all).](03_DC01_DNS_registros_ipconfig_all.png)

### 4. Se quitó el registro DNS de la IP de Administración.

![Se quitó el registro DNS de la IP de Administración.](04_DC01_DNS_quitar_registro_admin.png)

### 5. Zona DNS limpia y controlador verificado con nltest.

![Zona DNS limpia y controlador verificado con nltest.](05_DC01_DNS_zona_limpia_nltest.jpg)

### 6. El DNS escucha solo en 10.10.20.10.

![El DNS escucha solo en 10.10.20.10.](06_DC01_DNS_escucha_solo_10.10.20.10.jpg)
