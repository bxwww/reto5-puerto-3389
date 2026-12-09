# Matriz de flujos de red y segmentación — Reto 5 "Puerto 3389"

## Segmentación (VMware, sin router)

| VM | VMnet3 Servidores 10.10.20.0/24 | VMnet4 Administración 10.10.30.0/24 | VMnet8 NAT |
|---|---|---|---|
| DC01 (Windows Server 2022, AD contactopanama.local) | 10.10.20.10 | 10.10.30.11 | — |
| SRV-LNX01 (Ubuntu 24.04 + Docker Compose) | 10.10.20.20 (ens33) | 10.10.30.12 (ens38) | 172.16.41.139 DHCP (ens37) |
| HOST-SALTO (host de salto) | — | 10.10.30.10 | — |

- VMnet2 Usuarios (10.10.10.0/24) está definida en la matriz pero no tiene VMs. ATK01 es opcional y no se usó.
- Solo SRV-LNX01 tiene puerta de enlace (172.16.41.2), y la usa para actualizaciones.

```
                 [ Internet / NAT VMnet8 ]
                            |  (solo salida de SRV-LNX01)
+---------------------------+-------------------------------+
|  VMnet3 Servidores 10.10.20.0/24                          |
|   DC01 .10                 SRV-LNX01 .20 (proxy :80)      |
+------------+-----------------------+----------------------+
             |                       |
+------------+-----------------------+----------------------+
|  VMnet4 Administración 10.10.30.0/24                      |
|   DC01 .11 (RDP 3389)  SRV-LNX01 .12 (SSH 22)  HOST-SALTO .10 |
+-----------------------------------------------------------+
   Docker en SRV-LNX01:  proxy --[frontend]-- app --[backend, internal]-- db
```

## Matriz de flujos permitidos

| # | Origen | Destino | Servicio | Decisión | Control que lo aplica |
|---|---|---|---|---|---|
| 1 | Administración 10.10.30.0/24 | DC01 | RDP 3389 (NLA) | Permitir | GPO FW-Servidores-Denegacion-por-defecto, regla "RDP - solo desde Administracion (VMnet4)" |
| 2 | Administración 10.10.30.0/24 | SRV-LNX01 | SSH 22 | Permitir | UFW `limit in on ens38 from 10.10.30.0/24 port 22` |
| 3 | Usuarios 10.10.10.0/24 | SRV-LNX01 | Web 80 (proxy) | Permitir | UFW `allow from 10.10.10.0/24 port 80` + proxy publicado solo en 10.10.20.20:80 |
| 4 | Servidores | NAT | Salida para actualizaciones | Permitir | UFW `default allow outgoing` |
| 5 | Proxy | App | Red interna Docker `frontend` | Permitir | docker-compose `networks` |
| 6 | App | BD | Red interna Docker `backend` (`internal: true`) | Permitir | docker-compose `networks` |
| 7 | Internet/NAT | Servidores | Cualquiera | Denegar (invisible) | UFW `default deny incoming`; nmap NAT: 65 535 puertos filtered |
| 8 | Cualquiera | BD 3306 | — | Denegar | BD sin `ports:`; solo en red `backend` |
| 9 | Todo lo demás | — | — | Denegar | GPO entrada Block + AllowLocalFirewallRules False; UFW deny |

Nota: el flujo 3 está definido, pero no se puede probar desde un equipo de usuarios porque VMnet2 no tiene VMs.
