#!/bin/bash

BACKUP_DIR="/srv/data/backups"
LOG_FILE="/var/log/backup.log"
KEEP=5
DATE=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE="$BACKUP_DIR/backup_$DATE.tar.gz"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
    logger -t backup "$1"
}

mkdir -p "$BACKUP_DIR" || { log "ERREUR : impossible de créer $BACKUP_DIR"; exit 1; }

SOURCES=""
for dir in /etc /home /var/www; do
    if [ -d "$dir" ]; then
        SOURCES="$SOURCES $dir"
    else
        log "AVERTISSEMENT : $dir n'existe pas, ignoré"
    fi
done

log "Début de la sauvegarde vers $ARCHIVE"

tar -czf "$ARCHIVE" --exclude='/home/*/snap' $SOURCES 2>>"$LOG_FILE"
RET=$?

if [ $RET -le 1 ]; then
    SIZE=$(du -h "$ARCHIVE" | cut -f1)
    log "Sauvegarde réussie : $ARCHIVE ($SIZE)"
else
    log "ERREUR : tar a échoué (code $RET)"
    rm -f "$ARCHIVE"
    exit 1
fi

ls -1t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +$((KEEP + 1)) | while read -r old; do
    rm -f "$old"
    log "Ancienne archive supprimée : $old"
done

log "Fin de la sauvegarde"
