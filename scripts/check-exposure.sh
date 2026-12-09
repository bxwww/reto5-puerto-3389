#!/usr/bin/env bash
# =============================================================================
# check-exposure.sh  -  Reto 5 "Puerto 3389" (ContactoPanama) - SRV-LNX01
# Revisa la superficie de exposicion de red de un host Linux:
#   1. Puertos TCP/UDP en escucha fuera de loopback (ss)
#   2. Estado y politica por defecto de UFW
#   3. Puertos publicados por Docker (rootless) y si alguno es de base de datos
#   4. Configuracion efectiva de SSH (sshd -T)
# Solo LEE el sistema: es idempotente, se puede ejecutar las veces que se quiera.
#
# Uso:   sudo ./check-exposure.sh [-p "22,80"] [-u usuario_docker] [-o text|json] [-f archivo]
#   -p  puertos permitidos segun la matriz de flujos (por defecto 22,80)
#   -u  usuario que ejecuta Docker rootless (por defecto: $SUDO_USER)
#   -o  formato de salida: text (por defecto) o json
#   -f  guarda la salida tambien en un archivo
# Codigo de salida: 0 = sin hallazgos, 1 = hay hallazgos, 2 = error de uso
# =============================================================================
set -u

ALLOWED="22,80"
DUSER="${SUDO_USER:-$(id -un)}"
FORMAT="text"
OUTFILE=""
DB_PORTS="3306 5432 27017 6379 1433"

while getopts ":p:u:o:f:h" opt; do
  case "$opt" in
    p) ALLOWED="$OPTARG" ;;
    u) DUSER="$OPTARG" ;;
    o) FORMAT="$OPTARG" ;;
    f) OUTFILE="$OPTARG" ;;
    h) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "Opcion invalida. Use -h" >&2; exit 2 ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then
  echo "Ejecute con sudo (ss -p, ufw y sshd -T requieren root)." >&2
  exit 2
fi
case "$FORMAT" in text|json) ;; *) echo "Formato invalido: $FORMAT" >&2; exit 2 ;; esac

RESULTS=()   # cada elemento: control|estado|detalle
FINDINGS=0

add() {      # add CONTROL ESTADO DETALLE   (ESTADO = OK | ALERTA | INFO)
  RESULTS+=("$1|$2|$3")
  [ "$2" = "ALERTA" ] && FINDINGS=$((FINDINGS + 1))
}

is_allowed() { [[ ",$ALLOWED," == *",$1,"* ]]; }

# --- 1. Puertos en escucha fuera de loopback ---------------------------------
while read -r proto local proc; do
  addr="${local%:*}"; port="${local##*:}"
  case "$addr" in 127.*|"[::1]"|"::1"|*%lo) continue ;; esac
  # 68/udp es el cliente DHCP de la interfaz NAT, no es un servicio expuesto
  [ "$proto" = "udp" ] && [ "$port" = "68" ] && continue
  if is_allowed "$port"; then
    add "escucha" "OK" "$proto $addr:$port ($proc) permitido por la matriz"
  else
    add "escucha" "ALERTA" "$proto $addr:$port ($proc) NO esta en la matriz ($ALLOWED)"
  fi
done < <(ss -H -tulnp | awk '{p=$7; sub(/users:\(\("/,"",p); sub(/".*/,"",p); print $1, $5, p}')

# --- 2. UFW ------------------------------------------------------------------
if command -v ufw >/dev/null 2>&1; then
  UFW="$(ufw status verbose 2>/dev/null)"
  if grep -q "Status: active" <<<"$UFW"; then
    add "ufw" "OK" "UFW activo"
  else
    add "ufw" "ALERTA" "UFW inactivo"
  fi
  if grep -q "deny (incoming)" <<<"$UFW"; then
    add "ufw" "OK" "Politica de entrada por defecto: deny"
  else
    add "ufw" "ALERTA" "La politica de entrada por defecto no es deny"
  fi
else
  add "ufw" "ALERTA" "UFW no instalado"
fi

# --- 3. Docker (rootless del usuario indicado) -------------------------------
DUID="$(id -u "$DUSER" 2>/dev/null || echo "")"
SOCK="/run/user/$DUID/docker.sock"
if [ -n "$DUID" ] && [ -S "$SOCK" ]; then
  DPS="$(sudo -u "$DUSER" DOCKER_HOST="unix://$SOCK" docker ps --format '{{.Names}}|{{.Ports}}' 2>/dev/null)"
  add "docker" "INFO" "Docker rootless de $DUSER (uid $DUID) en ejecucion"
  while IFS='|' read -r name ports; do
    [ -z "$name" ] && continue
    if [ -z "$ports" ] || [[ "$ports" != *"->"* ]]; then
      add "docker" "OK" "$name no publica puertos al host"
      continue
    fi
    for map in ${ports//,/ }; do
      [[ "$map" != *"->"* ]] && continue
      hostpart="${map%%->*}"; cport="${map##*->}"; cport="${cport%%/*}"
      if [[ "$hostpart" == 0.0.0.0:* || "$hostpart" == "[::]:"* || "$hostpart" == :::* ]]; then
        add "docker" "ALERTA" "$name publica $hostpart en TODAS las interfaces"
      elif [[ " $DB_PORTS " == *" $cport "* ]]; then
        add "docker" "ALERTA" "$name publica un puerto de base de datos ($map)"
      else
        add "docker" "OK" "$name publica solo $hostpart"
      fi
    done
  done <<<"$DPS"
elif pgrep -x dockerd >/dev/null 2>&1; then
  add "docker" "ALERTA" "dockerd en ejecucion pero no hay socket rootless para $DUSER (posible Docker como root)"
else
  add "docker" "INFO" "Docker no esta en ejecucion"
fi
if pgrep -u root -x dockerd >/dev/null 2>&1; then
  add "docker" "ALERTA" "Hay un dockerd corriendo como root"
fi

# --- 4. SSH efectivo ---------------------------------------------------------
if command -v sshd >/dev/null 2>&1; then
  SSHT="$(sshd -T 2>/dev/null)"
  chk() {  # chk clave valor_esperado
    local real; real="$(awk -v k="$1" '$1==k{print $2; exit}' <<<"$SSHT")"
    if [ "$real" = "$2" ]; then add "ssh" "OK" "$1 = $real"
    else add "ssh" "ALERTA" "$1 = ${real:-<vacio>} (esperado $2)"; fi
  }
  chk permitrootlogin no
  chk passwordauthentication no
  chk pubkeyauthentication yes
  chk x11forwarding no
  if awk '$1=="allowgroups"' <<<"$SSHT" | grep -q .; then
    add "ssh" "OK" "$(awk '$1=="allowgroups"' <<<"$SSHT")"
  else
    add "ssh" "ALERTA" "AllowGroups no definido"
  fi
fi

# --- Salida --------------------------------------------------------------------
HOST="$(hostname)"; FECHA="$(date -Iseconds)"
print_text() {
  echo "== check-exposure.sh | host: $HOST | fecha: $FECHA | permitidos: $ALLOWED =="
  printf '%-8s %-7s %s\n' "CONTROL" "ESTADO" "DETALLE"
  for r in "${RESULTS[@]}"; do
    IFS='|' read -r c e d <<<"$r"; printf '%-8s %-7s %s\n' "$c" "$e" "$d"
  done
  echo "== Hallazgos (ALERTA): $FINDINGS =="
}
json_esc() { sed 's/\\/\\\\/g; s/"/\\"/g' <<<"$1"; }
print_json() {
  echo "{\"host\":\"$HOST\",\"fecha\":\"$FECHA\",\"permitidos\":\"$ALLOWED\",\"hallazgos\":$FINDINGS,\"resultados\":["
  local i=0 n=${#RESULTS[@]}
  for r in "${RESULTS[@]}"; do
    IFS='|' read -r c e d <<<"$r"; i=$((i + 1))
    printf '  {"control":"%s","estado":"%s","detalle":"%s"}' "$c" "$e" "$(json_esc "$d")"
    [ "$i" -lt "$n" ] && echo "," || echo
  done
  echo "]}"
}

if [ "$FORMAT" = "json" ]; then OUT="$(print_json)"; else OUT="$(print_text)"; fi
echo "$OUT"
[ -n "$OUTFILE" ] && echo "$OUT" > "$OUTFILE"

[ "$FINDINGS" -eq 0 ] && exit 0 || exit 1
