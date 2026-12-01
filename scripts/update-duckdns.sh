#!/bin/bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_DIR/.env"

: "${DUCKDNS_DOMAIN:?Defina DUCKDNS_DOMAIN no .env}"
: "${DUCKDNS_TOKEN:?Defina DUCKDNS_TOKEN no .env}"
: "${NETWORK_INTERFACE:?Defina NETWORK_INTERFACE no .env}"

LOG_FILE="$PROJECT_DIR/scripts/duckdns.log"
mkdir -p "$PROJECT_DIR/scripts"
touch "$LOG_FILE"

log() {
    echo "$(date '+%F %T') [$1] $2" >> "$LOG_FILE"
}

IPV6=$(ip -o -6 addr show dev "$NETWORK_INTERFACE" scope global |
    awk '$0 !~ /temporary/ {split($4, a, "/"); print a[1]; exit}')

if [ -z "$IPV6" ]; then
    log ERRO "Nenhum IPv6 global encontrado na interface $NETWORK_INTERFACE."
    exit 1
fi

RESPONSE=$(curl --silent --show-error --fail --max-time 15 \
    --get \
    --data-urlencode "domains=$DUCKDNS_DOMAIN" \
    --data-urlencode "token=$DUCKDNS_TOKEN" \
    --data-urlencode "ipv6=$IPV6" \
    "https://www.duckdns.org/update") || {
        log ERRO "Falha na comunicação com DuckDNS."
        exit 1
    }

if [ "$RESPONSE" = "OK" ]; then
    log OK "DuckDNS atualizado com sucesso."
else
    log ERRO "DuckDNS retornou uma resposta inesperada."
    exit 1
fi
