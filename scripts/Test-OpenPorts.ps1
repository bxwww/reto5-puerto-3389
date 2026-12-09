<#
.SYNOPSIS
    Test-OpenPorts.ps1 - Reto 5 "Puerto 3389" (ContactoPanama) - DC01
.DESCRIPTION
    Revisa la superficie de exposicion de red de un servidor Windows:
      1. Estado EFECTIVO del Firewall de Windows (ActiveStore = local + GPO).
      2. Reglas de entrada habilitadas que permiten trafico (Allow).
      3. Puertos TCP en escucha y el proceso que los abre (Get-NetTCPConnection).
      4. (Opcional) Prueba de puertos remotos contra la matriz de flujos.
    Solo LEE el sistema: es idempotente y se puede ejecutar las veces que se quiera.
.PARAMETER Targets
    Pruebas remotas con formato "host:puerto:esperado", donde esperado es Open o Closed.
    Por defecto prueba SRV-LNX01 (10.10.20.20) desde la red de servidores.
.PARAMETER TimeoutMs
    Tiempo maximo de espera por puerto (por defecto 1000 ms).
.PARAMETER OutDir
    Carpeta donde guardar los resultados en CSV y JSON (por defecto C:\Evidencias).
.EXAMPLE
    .\Test-OpenPorts.ps1
.EXAMPLE
    .\Test-OpenPorts.ps1 -Targets "10.10.20.20:22:Closed","10.10.20.20:3306:Closed" -OutDir C:\Temp
.NOTES
    Codigo de salida: 0 = sin hallazgos, 1 = hay hallazgos.
#>
[CmdletBinding()]
param(
    [string[]]$Targets = @(
        '10.10.20.20:22:Closed',    # SSH solo desde Administracion (fila 2 de la matriz)
        '10.10.20.20:80:Closed',    # Web solo desde Usuarios 10.10.10.0/24 (fila 3)
        '10.10.20.20:3306:Closed',  # BD nunca expuesta (fila 8)
        '10.10.20.20:8080:Closed'   # App solo por el proxy (filas 5 y 9)
    ),
    [int]$TimeoutMs = 1000,
    [string]$OutDir = 'C:\Evidencias'
)

$resultados = New-Object System.Collections.Generic.List[object]
function Add-Resultado([string]$Control, [string]$Estado, [string]$Detalle) {
    $resultados.Add([pscustomobject]@{
        Equipo  = $env:COMPUTERNAME
        Control = $Control
        Estado  = $Estado      # OK | ALERTA | INFO
        Detalle = $Detalle
    })
}

# --- 1. Firewall efectivo (local + GPO) ---------------------------------------
$perfiles = Get-NetFirewallProfile -PolicyStore ActiveStore
foreach ($p in $perfiles) {
    if ($p.Enabled -eq 'True' -and $p.DefaultInboundAction -eq 'Block') {
        Add-Resultado 'Firewall' 'OK' "$($p.Name): activo, entrada Block, salida $($p.DefaultOutboundAction), reglas locales: $($p.AllowLocalFirewallRules)"
    } else {
        Add-Resultado 'Firewall' 'ALERTA' "$($p.Name): Enabled=$($p.Enabled) Inbound=$($p.DefaultInboundAction)"
    }
}
# Si la GPO pone AllowLocalFirewallRules = False en todos los perfiles,
# las reglas creadas localmente en el equipo NO se aplican (solo cuentan las de la GPO).
$localIgnoradas = @($perfiles | Where-Object { $_.AllowLocalFirewallRules -ne 'False' }).Count -eq 0

# --- 2. Reglas de entrada Allow habilitadas en el almacen efectivo -------------
$reglas = Get-NetFirewallRule -PolicyStore ActiveStore -Direction Inbound -Action Allow -Enabled True -ErrorAction SilentlyContinue
$ignoradas = 0
foreach ($r in $reglas) {
    if ($localIgnoradas -and $r.PolicyStoreSourceType -eq 'Local') { $ignoradas++; continue }
    $puertos = ($r | Get-NetFirewallPortFilter).LocalPort -join ','
    $origen  = ($r | Get-NetFirewallAddressFilter).RemoteAddress -join ','
    $estado  = if ($origen -eq 'Any') { 'ALERTA' } else { 'OK' }
    Add-Resultado 'ReglaAllow' $estado "$($r.DisplayName) | puertos: $puertos | origen: $origen | origen de la regla: $($r.PolicyStoreSourceType)"
}
if ($ignoradas -gt 0) {
    Add-Resultado 'ReglaAllow' 'INFO' "$ignoradas reglas locales Allow ignoradas: la GPO tiene AllowLocalFirewallRules = False"
}
if (-not $reglas) { Add-Resultado 'ReglaAllow' 'INFO' 'No hay reglas de entrada Allow habilitadas' }

# --- 3. Puertos en escucha (lo que el firewall debe proteger) -----------------
Get-NetTCPConnection -State Listen |
    Where-Object { $_.LocalAddress -notin @('127.0.0.1', '::1') } |
    Sort-Object LocalPort -Unique |
    ForEach-Object {
        $proc = (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName
        Add-Resultado 'Escucha' 'INFO' "$($_.LocalAddress):$($_.LocalPort) ($proc)"
    }

# --- 4. Pruebas remotas contra la matriz --------------------------------------
foreach ($t in $Targets) {
    $h, $port, $esperado = $t -split ':'
    $abierto = $false
    $cli = New-Object System.Net.Sockets.TcpClient
    try {
        $ar = $cli.BeginConnect($h, [int]$port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne($TimeoutMs) -and $cli.Connected) { $abierto = $true }
    } catch { $abierto = $false } finally { $cli.Close() }
    $real = if ($abierto) { 'Open' } else { 'Closed' }
    $estado = if ($real -eq $esperado) { 'OK' } else { 'ALERTA' }
    Add-Resultado 'Remoto' $estado "${h}:$port esperado $esperado, real $real"
}

# --- Salida -------------------------------------------------------------------
$resultados | Format-Table Control, Estado, Detalle -AutoSize -Wrap
$hallazgos = @($resultados | Where-Object Estado -eq 'ALERTA').Count
Write-Host "Hallazgos (ALERTA): $hallazgos"

if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir | Out-Null }
$base = Join-Path $OutDir ("Test-OpenPorts_{0}_{1}" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd_HHmm'))
$resultados | Export-Csv "$base.csv" -NoTypeInformation -Encoding UTF8
$resultados | ConvertTo-Json -Depth 3 | Out-File "$base.json" -Encoding UTF8
Write-Host "Resultados guardados en $base.csv y $base.json"

if ($hallazgos -gt 0) { exit 1 } else { exit 0 }
