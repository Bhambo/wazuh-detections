#!/usr/bin/env bash
# Respuesta activa: bloquea con nftables la IP atacante cuando salta una regla
# y la desbloquea al expirar el timeout. Para Debian/Ubuntu modernos (nft, no iptables).
#
# Wazuh pasa un JSON por stdin: .command = "add" | "delete", .parameters.alert.data.srcip = IP.
# Lista blanca configurable: nunca se bloquea la infraestructura propia ni la red de gestión
# (evita que el SOC se autoexpulse si una regla se dispara por error).
#
# Instalar en el AGENTE como /var/ossec/active-response/bin/ssh-block.sh (root, 750).
set -u
LOG=/var/ossec/logs/active-responses.log
TABLE=wazuh_block

# --- CONFIGURACIÓN: adapta a tu red ---
# WHITELIST: IPs que NUNCA se bloquean (gateway, servidores propios, loopback).
WHITELIST="${WHITELIST:-127.0.0.1}"
# MGMT_NET: prefijo de red de gestión (ejemplo: "192.168.1"). Déjalo vacío si no aplica.
MGMT_NET="${MGMT_NET:-}"
# ------------------------------------------

read -r INPUT
cmd=$(printf '%s' "$INPUT" | grep -oE '"command"[[:space:]]*:[[:space:]]*"[a-z]+"' | grep -oE 'add|delete' | head -1)
ip=$(printf '%s' "$INPUT"  | grep -oE '"srcip"[[:space:]]*:[[:space:]]*"[0-9]{1,3}(\.[0-9]{1,3}){3}"' | grep -oE '[0-9]{1,3}(\.[0-9]{1,3}){3}' | head -1)
log() { echo "$(date '+%Y/%m/%d %H:%M:%S') ssh-block: $*" >> "$LOG"; }

# Validar IPv4
case "$ip" in
    *[!0-9.]*|"") log "sin IP válida, ignorado"; exit 0 ;;
esac

# Lista blanca
for w in $WHITELIST; do
    [ "$ip" = "${w%/*}" ] && { log "IP $ip en lista blanca, NO se bloquea"; exit 0; }
done
[ -n "$MGMT_NET" ] && [ "${ip#${MGMT_NET%.*}.}" != "$ip" ] && { log "IP $ip es red de gestión, NO se bloquea"; exit 0; }

ensure_table() {
    nft list table inet $TABLE >/dev/null 2>&1 || nft -f - <<EOF
table inet $TABLE {
    set bloqueadas { type ipv4_addr; flags timeout; }
    chain input { type filter hook input priority -10; policy accept;
        ip saddr @bloqueadas drop
    }
}
EOF
}

case "$cmd" in
    add)
        ensure_table
        nft add element inet $TABLE bloqueadas "{ $ip timeout 1h }" 2>>"$LOG" && log "BLOQUEADA $ip"
        ;;
    delete)
        nft delete element inet $TABLE bloqueadas "{ $ip }" 2>/dev/null && log "desbloqueada $ip"
        ;;
    *)
        log "comando desconocido: '$cmd'"
        ;;
esac
exit 0
