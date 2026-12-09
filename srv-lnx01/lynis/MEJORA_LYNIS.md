# Mejora medible de cumplimiento - SRV-LNX01 (Lynis 3.0.9)

| Medicion | Hardening index |
|---|---|
| Antes (8 dic, linea base) | 58 |
| Tras objetivos 1-7 (red, SSH, UFW, Docker) | 65 |
| Final (8 dic 20:45) | **88** (+30 puntos) |

## Controles aplicados (sugerencias de Lynis)
- PKGS-7392: apt upgrade (95 paquetes, kernel 6.8.0-155)
- DEB-0280/0810/0811, PKGS-7370/7394: libpam-tmpdir, apt-listbugs, apt-listchanges, debsums, apt-show-versions
- ACCT-9622/9626/9628/9630: acct, sysstat, auditd + reglas (/etc/audit/rules.d/hardening.rules)
- AUTH-9262: libpam-pwquality ; AUTH-9230/9286/9328: login.defs (SHA_CRYPT rounds, PASS_MAX 90, PASS_MIN 1, UMASK 027) ; AUTH-9282: chage -M 90 usradmin
- FINT-4350/4315/4402: aide + aide-common + grupo sha512 ; HRDN-7230: rkhunter
- KRNL-5820: core dumps (limits.conf hard/soft core 0, coredump.conf.d) ; apport deshabilitado
- KRNL-6000: /etc/sysctl.d/zz-hardening.conf (20 claves) + log_martians en /etc/ufw/sysctl.conf
- USB-1000, NETW-3200, FILE-6430: /etc/modprobe.d/hardening.conf (usb-storage, dccp, sctp, rds, tipc, cramfs, freevxfs, hfs, hfsplus, jffs2, udf)
- BANN-7126/7130: /etc/issue, /etc/issue.net + Banner en sshd
- FILE-7524: permisos crontab, sshd_config, cron.*
- HRDN-7222: chmod o-rx x86_64-linux-gnu-as
- FILE-6310 (/tmp): tmp.mount (tmpfs nosuid,nodev)
- SSH-7408: ClientAliveCountMax 2
- SHLL-6220: TMOUT=900
- NAME-4028: FQDN srv-lnx01.contactopanama.local

## Excepciones documentadas (no aplicadas)
| Control | Motivo |
|---|---|
| BOOT-5122 clave GRUB | Riesgo de impedir el arranque desatendido del servidor |
| FILE-6310/6374 /home y /var separadas | Requiere reparticionar/reinstalar |
| KRNL-6000 kernel.modules_disabled=1 | Impide cargar modulos (UFW/Docker) |
| LOGG-2154 log remoto | No hay servidor de logs en el laboratorio |
| SSH-7408 Port 22 | La matriz de flujos define SSH en 22 |
| AUTH-9229 | Lynis 3.0.9 no reconoce yescrypt (mas fuerte que SHA512) |
| FILE-6344 hidepid /proc | Puede romper servicios de systemd |
| MALW-3280 antivirus, USB-2000/3000 USBGuard | Coste/riesgo de bloquear dispositivos de la VM |
| HRDN-7220 compilador | binutils es dependencia de rkhunter |
