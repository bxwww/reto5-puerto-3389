# Reto 5 — "Puerto 3389": firewalls de host y administración remota segura

Proyecto Final de **Seguridad de Sistemas Operativos** (ITSE) — Grupo 5 · ContactoPanamá.
Laboratorio: DC01 (Windows Server 2022, AD `contactopanama.local`), SRV-LNX01 (Ubuntu 24.04 + Docker Compose) y HOST-SALTO (host de salto), sobre VMware Workstation.

## Estructura

| Carpeta | Contenido |
|---|---|
| `docs/` | Matriz de flujos y segmentación, matriz de riesgos con ATT&CK y matriz control ↔ configuración ↔ evidencia |
| `scripts/` | **`Test-OpenPorts.ps1`** (PowerShell, DC01) y **`check-exposure.sh`** (Bash, SRV-LNX01) |
| `dc01/gpo/` | Exportación de la GPO **FW-Servidores-Denegacion-por-defecto** (backup y reporte HTML) |
| `dc01/derechos_usuario.cfg` | Derechos de usuario (`SeRemoteInteractiveLogonRight = GG-Admins-RDP`) |
| `srv-lnx01/ssh/01-hardening.conf` | `sshd_config` endurecido (drop-in) |
| `srv-lnx01/ufw/` | Exportación de reglas UFW (`ufw status verbose` y `user.rules`) |
| `srv-lnx01/fail2ban/jail.local` | Jaula sshd con `banaction = ufw` |
| `srv-lnx01/stack/` | `docker-compose.antes.yml` (inseguro) y `docker-compose.yml` (endurecido) |
| `srv-lnx01/docker-rootless/` | Pasos y perfil AppArmor de Docker sin root (núcleo común) |
| `srv-lnx01/lynis/MEJORA_LYNIS.md` | Mejora de cumplimiento 58 → 88 y excepciones documentadas |
| `escaneos/antes`, `escaneos/despues` | Nmap, ssh-audit, Lynis y salidas de los scripts |

## Resultados antes / después

| Medición | Antes | Después |
|---|---|---|
| DC01: puertos visibles desde Administración (nmap -p-) | 25 | 1 (3389) |
| SRV-LNX01: puertos abiertos desde Administración | 4 (22, 80, 3306, 8080) | 1 (22) |
| SRV-LNX01: puertos abiertos desde NAT | 4 | 0 (65 535 filtered) |
| ssh-audit | 6 fail, 7 warn | 0 fail, 0 warn |
| Lynis hardening index | 58 | **88 (+30)** |
| `check-exposure.sh` / `Test-OpenPorts.ps1` | — | 0 hallazgos |

## Uso de los scripts

```bash
# SRV-LNX01 (como usuario con sudo; Docker rootless del mismo usuario)
sudo ./check-exposure.sh -p 22,80                 # tabla; código de salida 0 = sin hallazgos
sudo ./check-exposure.sh -o json -f salida.json   # JSON
```
```powershell
# DC01 (PowerShell como administrador)
.\Test-OpenPorts.ps1                                    # firewall efectivo, reglas, escucha y pruebas remotas
.\Test-OpenPorts.ps1 -Targets "10.10.20.20:22:Closed" -OutDir C:\Temp
```
Los dos scripts solo leen el sistema (son idempotentes), aceptan parámetros, generan salida estructurada (tabla y JSON/CSV) y devuelven el código de salida 1 cuando hay hallazgos.

> Nota: las contraseñas de `docker-compose.yml` son de laboratorio. Mover secretos a Docker secrets corresponde a otro reto y no forma parte de este.
