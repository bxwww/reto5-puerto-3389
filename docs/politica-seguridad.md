# Política de administración remota segura y control de exposición de red
**Organización:** ContactoPanamá BPO — Panamá Pacífico
**Responsable:** Luis Batista, Gerente de Infraestructura
**Versión:** 1.0 — diciembre 2026
**Marcos de referencia:** ISO/IEC 27001:2022 (Anexo A 5.15, 8.2, 8.5, 8.8, 8.9, 8.15, 8.16, 8.20, 8.21, 8.22, 8.24); NIST SP 800-53 Rev. 5 (AC-6, AC-7, AC-8, AC-12, AC-17, AU-2, AU-12, CM-6, CM-7, IA-2, IA-5, RA-5, SC-7, SC-8); CIS Controls v8 (4, 5, 6, 8, 12, 13)

## 1. Propósito
Permitir que el personal técnico administre los servidores a distancia sin que ningún servicio de administración quede expuesto a internet. Es la respuesta al incidente en el que el RDP abierto a internet recibió 1,2 millones de intentos de acceso y una sesión exitosa con la cuenta admin2.

## 2. Alcance
- Servidores Windows (controlador de dominio DC01) y Linux (SRV-LNX01).
- Sus servicios en contenedores.
- El host de salto.
- Todas las personas que los administran.

## 3. Roles y responsabilidades
| Rol | Responsabilidad |
|---|---|
| Gerente de Infraestructura | Aprueba esta política, las excepciones y los cambios de la matriz de flujos. |
| Administradores de sistemas | Aplican y mantienen los controles. Ejecutan las verificaciones periódicas y atienden las alertas. |
| Miembros de GG-Admins-RDP / ssh-admins | Usan el acceso remoto solo desde el host de salto, con cuentas nominales. Protegen sus credenciales y claves. |

## 4. Normas
### 4.1 Exposición y segmentación (ISO 8.20, 8.22 · NIST SC-7)
1. Ningún servicio de administración (RDP, SSH, WinRM, SMB) se publica hacia internet. Los servidores deben ser **invisibles** desde la red externa.
2. La red se divide en tres segmentos: **Usuarios**, **Servidores** y **Administración**. Solo se permiten los flujos de la matriz de flujos aprobada (`docs/matriz-flujos.md`). Todo lo demás se deniega.
3. Cada servidor tiene un firewall de host con **denegación por defecto**:
   - En Windows, el firewall se gestiona de forma centralizada por GPO, y las reglas locales quedan deshabilitadas (`AllowLocalFirewallRules = False`).
   - En Linux se usa UFW, activo desde el arranque.
4. Queda prohibido desactivar el firewall "porque da problemas". Cualquier apertura se tramita como excepción (sección 5).

### 4.2 Administración remota (ISO 5.15, 8.2, 8.5 · NIST AC-17, AC-6)
1. La administración remota solo se hace **desde el host de salto** en la red de Administración (10.10.30.0/24).
2. **RDP:**
   - Requiere NLA y TLS.
   - Solo los miembros del grupo **GG-Admins-RDP** tienen el derecho de iniciar sesión por Escritorio remoto. Pertenecer a Domain Admins no da acceso RDP por sí solo.
3. **SSH:**
   - Autenticación **solo con clave pública**.
   - Sin inicio de sesión de root.
   - Acceso limitado al grupo **ssh-admins**.
   - Solo algoritmos criptográficos verificados con ssh-audit, sin fallos ni avisos.
   - Las sesiones inactivas se cierran.
4. Las claves privadas de SSH se protegen con frase de paso y no se comparten ni se copian a otros equipos.
5. Los intentos fallidos se bloquean automáticamente: fail2ban bloquea la IP por 1 hora tras 3 fallos en 10 minutos, y UFW limita la tasa de conexiones a SSH.

### 4.3 Servicios y contenedores (ISO 8.9 · NIST CM-7)
1. Se deshabilitan los servicios que no tengan un responsable y un uso justificado.
2. Los contenedores:
   - Se ejecutan con Docker **sin privilegios de root** (modo rootless).
   - Solo publican el puerto del proxy web, ligado a la IP de la red de Servidores.
   - Las bases de datos nunca publican puertos fuera de la red interna de Docker.
3. Como Docker puede saltarse el firewall del host, cada cambio en `docker-compose.yml` se verifica con `check-exposure.sh` antes de darlo por terminado.

### 4.4 Registro y monitoreo (ISO 8.15, 8.16 · NIST AU-2, AU-12)
1. Se registran:
   - Los paquetes bloqueados por el firewall (GPO y UFW).
   - Los inicios de sesión SSH con `LogLevel VERBOSE`.
   - Los cambios en cuentas, `sudoers` y la configuración de SSH (auditd).
2. Se muestra un aviso legal antes de autenticarse (banner).

### 4.5 Verificación periódica (ISO 8.8 · NIST RA-5)
1. **Cada mes**, y después de cada cambio, se ejecutan `Test-OpenPorts.ps1` (Windows) y `check-exposure.sh` (Linux). El resultado esperado es **0 hallazgos**.
2. **Cada trimestre** se repiten:
   - El escaneo Nmap desde la red externa y desde Administración.
   - ssh-audit.
   - Lynis.

   El índice de Lynis no debe bajar de **88**.

## 5. Excepciones
- Toda excepción se registra con la siguiente información:
  - Qué se abre.
  - Desde qué origen.
  - El motivo.
  - El responsable.
  - La fecha de vencimiento.
- La aprueba el Gerente de Infraestructura.
- Las excepciones vigentes se listan en `srv-lnx01/lynis/MEJORA_LYNIS.md`. Entre ellas está SSH en el puerto 22, solo desde Administración.

## 6. Cumplimiento
El incumplimiento de esta política se trata según el reglamento interno. Cualquier exposición detectada se corrige en un plazo máximo de 24 horas.

## 7. Revisión
Esta política se revisa una vez al año o después de cualquier incidente de seguridad.

**Mejora pendiente recomendada:** agregar autenticación multifactor al acceso remoto, con TOTP para SSH o RD Gateway con MFA (riesgo residual R3 de la matriz de riesgos).
