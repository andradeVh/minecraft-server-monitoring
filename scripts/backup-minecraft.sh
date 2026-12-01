#!/bin/bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$PROJECT_DIR/.env"

: "${MINECRAFT_DATA_DIR:?Defina MINECRAFT_DATA_DIR no .env}"
: "${BACKUP_DIR:?Defina BACKUP_DIR no .env}"

CONTAINER="minecraft-cursed-walking"
LOG_FILE="$PROJECT_DIR/scripts/backup.log"
DATE=$(date +%Y-%m-%d_%H-%M)
BACKUP_NAME="minecraft_$DATE.tar.gz"
TEMP_FILE="$BACKUP_DIR/$BACKUP_NAME.tmp"

mkdir -p "$BACKUP_DIR"
touch "$LOG_FILE"

log() {
    echo "$(date '+%F %T') [$1] $2" >> "$LOG_FILE"
}

log INFO "Iniciando backup."

if docker inspect "$CONTAINER" >/dev/null 2>&1 &&
   [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER")" = "true" ]; then
    : "${RCON_PASSWORD:?Defina RCON_PASSWORD no .env}"

    log INFO "Solicitando salvamento do mundo via RCON."
    docker exec "$CONTAINER" rcon-cli \
        --host 127.0.0.1 \
        --port 25575 \
        --password "$RCON_PASSWORD" save-all

    sleep 3
fi

if tar -czf "$TEMP_FILE" -C "$(dirname "$MINECRAFT_DATA_DIR")" \
    "$(basename "$MINECRAFT_DATA_DIR")" &&
   tar -tzf "$TEMP_FILE" >/dev/null; then
    mv "$TEMP_FILE" "$BACKUP_DIR/$BACKUP_NAME"
    log OK "Backup criado e verificado: $BACKUP_NAME"
else
    rm -f "$TEMP_FILE"
    log ERRO "Falha ao criar ou verificar backup."
    exit 1
fi

find "$BACKUP_DIR" -type f -name "minecraft_*.tar.gz" -mtime +7 -delete
log INFO "Backup finalizado."
