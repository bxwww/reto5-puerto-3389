# Matriz de riesgos y mapeo a MITRE ATT&CK — ContactoPanamá BPO (Reto 5)

**Escenario de partida (historia del reto):**
- RDP 3389 del servidor abierto directamente a internet, sin NLA.
- SSH 22 del servidor Linux con usuario y contraseña.
- Firewall de Windows apagado "porque daba problemas".
- 1,2 millones de intentos de inicio de sesión en un fin de semana, y una sesión RDP exitosa desde el extranjero con la cuenta **admin2**.

**Escala:**
- **Probabilidad (P)** e **Impacto (I)** van de 1 a 5.
- **Riesgo = P × I.** Bajo: 1–6. Medio: 8–12. Alto: 15–25.
- El riesgo **inherente** se evalúa en la línea base insegura (snapshot "Línea base insegura"). El **residual** se evalúa con los controles aplicados (snapshot "Hardening final").

## 1. Matriz de riesgos

| ID | Riesgo / amenaza | Técnica ATT&CK | P | I | Inherente | Controles aplicados (ver matriz control ↔ evidencia) | P | I | Residual |
|---|---|---|---|---|---|---|---|---|---|
| R1 | RDP de DC01 expuesto a internet, sin NLA y con el firewall apagado | T1133 External Remote Services; T1021.001 Remote Desktop Protocol | 5 | 5 | **25 Alto** | C1, C2, C3, C4: GPO de denegación por defecto, RDP solo desde 10.10.30.0/24 por el host de salto, NLA + TLS | 1 | 5 | **5 Bajo** |
| R2 | Fuerza bruta / *password spraying* contra RDP y SSH (1,2 M intentos) | T1110.001 Password Guessing; T1110.003 Password Spraying | 5 | 4 | **20 Alto** | C3, C6, C8, C9: servicios invisibles desde NAT, SSH solo con clave, fail2ban (3 intentos → ban 1 h) y UFW `limit` | 1 | 4 | **4 Bajo** |
| R3 | Uso de una cuenta válida comprometida (admin2, Domain Admin) para entrar por RDP | T1078.002 Valid Accounts: Domain Accounts | 4 | 5 | **20 Alto** | C4, C5: derecho de inicio por RDP solo para GG-Admins-RDP (admin2 rechazado) y solo desde la red de administración | 2 | 5 | **10 Medio** |
| R4 | SSH con contraseña y acceso de root | T1021.004 SSH; T1078.003 Local Accounts | 4 | 5 | **20 Alto** | C6, C7: `PasswordAuthentication no`, `PermitRootLogin no`, `AllowGroups ssh-admins`, algoritmos fuertes (ssh-audit 0 fallos) | 1 | 5 | **5 Bajo** |
| R5 | Descubrimiento de servicios por una superficie amplia (25 puertos en DC01, 4 en SRV-LNX01) | T1046 Network Service Discovery | 5 | 3 | **15 Alto** | C1, C8, C10, C11: denegación por defecto y servicios innecesarios deshabilitados | 2 | 2 | **4 Bajo** |
| R6 | Base de datos MariaDB 3306 y app 8080 publicadas fuera de Docker | T1190 Exploit Public-Facing Application | 4 | 5 | **20 Alto** | C12: sin `ports:` en app/db, red `backend` con `internal: true`, solo el proxy en 10.10.20.20:80 | 1 | 5 | **5 Bajo** |
| R7 | Docker publica puertos con sus propias reglas de iptables y salta UFW | T1046 Network Service Discovery; T1190 | 4 | 4 | **16 Alto** | C12, C13, C15: publicación ligada a 10.10.20.20, Docker rootless (sin reglas iptables de root) y `check-exposure.sh` que alerta si algo queda en 0.0.0.0 | 1 | 4 | **4 Bajo** |
| R8 | Movimiento lateral hacia DC01 por SMB, WinRM o RPC | T1021.002 SMB/Windows Admin Shares; T1021.006 Windows Remote Management | 3 | 5 | **15 Alto** | C1, C2: entrada Block en los 3 perfiles y `AllowLocalFirewallRules = False` (103 reglas locales Allow ignoradas) | 1 | 5 | **5 Bajo** |
| R9 | Escape de un contenedor comprometido hacia el host | T1611 Escape to Host | 3 | 5 | **15 Alto** | C13: Docker rootless (dockerd como usradmin), perfil AppArmor acotado a rootlesskit, redes internas | 1 | 4 | **4 Bajo** |
| R10 | Firewall desactivado o modificado y falta de registro | T1562.004 Impair Defenses: Disable or Modify System Firewall | 4 | 4 | **16 Alto** | C1, C2, C8, C14: firewall impuesto por GPO, UFW activo al arranque con logging, auditd vigila sudoers y sshd_config | 2 | 3 | **6 Bajo** |

### Riesgo residual que se acepta y recomendaciones
- **R3 queda en Medio.** Un miembro de GG-Admins-RDP con la contraseña robada todavía podría entrar desde la red de administración. Se recomienda MFA (TOTP para SSH o RD Gateway con MFA), que es la extensión opcional del reto, y una política de bloqueo de cuentas en AD.
- **Excepciones de hardening documentadas** (ver `srv-lnx01/lynis/MEJORA_LYNIS.md`): GRUB sin contraseña, sin particiones separadas para /home y /var, SSH en el puerto 22 porque así lo exige la matriz de flujos, sin servidor de logs remoto.
- **DC01 bloquea toda entrada salvo RDP desde administración.** En el laboratorio no hay clientes del dominio (VMnet2 sin VMs). En producción habría que abrir por GPO, desde la red de usuarios, solo los puertos de AD que se necesiten (DNS, Kerberos, LDAP, SMB).

## 2. Resumen del mapeo de técnicas
| Táctica ATT&CK | Técnicas del escenario | Mitigaciones ATT&CK aplicadas |
|---|---|---|
| Initial Access | T1133, T1190, T1078.002 | M1035 Limit Access to Resource Over Network, M1030 Network Segmentation, M1026 Privileged Account Management |
| Credential Access | T1110.001, T1110.003 | M1036 Account Use Policies (fail2ban), M1027 Password Policies, M1032 MFA (pendiente, recomendación) |
| Lateral Movement | T1021.001, T1021.002, T1021.004, T1021.006 | M1037 Filter Network Traffic, M1042 Disable or Remove Feature or Program, M1018 User Account Management |
| Discovery | T1046 | M1037, M1030, M1042 |
| Privilege Escalation | T1611 | M1048 Application Isolation and Sandboxing, M1026 |
| Defense Evasion | T1562.004 | M1022 Restrict File and Directory Permissions, M1047 Audit, M1028 Operating System Configuration |
