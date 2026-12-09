# Antes y después — Reto 5 "Puerto 3389"

Los mismos escaneos, antes del hardening (snapshot "Línea base insegura") y después (snapshot "Hardening final"), el 8 de diciembre de 2026. Las salidas completas en texto están en [`../escaneos/`](../escaneos/).

| Escaneo | Antes | Después |
|---|---|---|
| Nmap desde internet (NAT) a SRV-LNX01 | 4 puertos abiertos | **0 de 65 535** |
| Nmap desde Administración a DC01 | 25 puertos abiertos | **1 (RDP 3389)** |
| Nmap desde Administración a SRV-LNX01 | 4 puertos abiertos | **1 (SSH 22)** |
| ssh-audit a SRV-LNX01 | 6 fallos y 7 avisos | **0 y 0** |
| Lynis en SRV-LNX01 | índice 58 | **índice 88** |

## 1. Nmap desde internet (red NAT) a SRV-LNX01

**Antes:** 22 (SSH), 80 (nginx), 3306 (base de datos) y 8080 (Apache) abiertos.

![Nmap desde internet antes](01_nmap_internet_antes.png)

**Después:** los 65 535 puertos filtrados; ninguno responde.

![Nmap desde internet después](02_nmap_internet_despues.png)

## 2. Nmap desde la red de Administración (HOST-SALTO)

**Antes:** DC01 con 25 puertos abiertos y SRV-LNX01 con 22, 80, 3306 y 8080.

![Nmap desde Administración antes](03_nmap_administracion_antes.png)

**Después:** DC01 solo el 3389 (RDP) y SRV-LNX01 solo el 22 (SSH).

![Nmap desde Administración después](04_nmap_administracion_despues.png)

## 3. ssh-audit a SRV-LNX01

**Antes:** 6 fallos (rojo) y 7 avisos (amarillo) por algoritmos débiles.

![ssh-audit antes](05_ssh-audit_antes.png)

**Después:** sin fallos ni avisos.

![ssh-audit después](06_ssh-audit_despues.png)

## 4. Lynis en SRV-LNX01

**Antes:** índice de hardening 58.

![Lynis antes](07_lynis_antes.png)

**Después:** índice de hardening 88.

![Lynis después](08_lynis_despues.png)
