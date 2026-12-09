#!/usr/bin/env bash
# Backup en caliente de las bases SQLite de la API (cupos y catálogo), con el
# servidor andando ("sqlite3 .backup" copia una foto consistente). Rotación de
# 14 días en /opt/makeup-ai/backups. Lo corre el cron como makeup:
#   /etc/cron.d/makeup-ai-backup  (deploy/makeup-ai-backup.cron)
# A mano:
#   sudo -u makeup /usr/local/bin/makeup-ai-backup
#
# Los backups NO pueden quedar solo en el VPS. Bajalos a tu PC (Git Bash o
# PowerShell), por ejemplo una vez por semana:
#   scp "deploy@<IP_VPS>:/opt/makeup-ai/backups/makeup-*.tar.gz" ./backups-makeup/
set -euo pipefail

APP_DIR=/opt/makeup-ai
DATA_DIR="$APP_DIR/data"
OUT_DIR="$APP_DIR/backups"
KEEP_DAYS=14
STAMP="$(date -u +%Y%m%d-%H%M%S)"

umask 027
WORK="$(mktemp -d "$OUT_DIR/.tmp-XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

copied=0
for name in quota catalog identity; do
  src="$DATA_DIR/$name.sqlite"
  if [[ ! -f "$src" ]]; then
    echo "$(date -u +%FT%TZ) sin $src, se saltea"
    continue
  fi
  sqlite3 "$src" ".timeout 10000" ".backup '$WORK/$name.sqlite'"
  if [[ "$(sqlite3 "$WORK/$name.sqlite" 'PRAGMA integrity_check;')" != "ok" ]]; then
    echo "$(date -u +%FT%TZ) la copia de $name no pasó integrity_check" >&2
    exit 1
  fi
  copied=$((copied + 1))
done

if [[ $copied -eq 0 ]]; then
  echo "$(date -u +%FT%TZ) no hay bases para copiar"
  exit 0
fi

ARCHIVE="$OUT_DIR/makeup-$STAMP.tar.gz"
tar -czf "$ARCHIVE" -C "$WORK" .
chmod 640 "$ARCHIVE"
find "$OUT_DIR" -maxdepth 1 -type f -name 'makeup-*.tar.gz' -mtime +"$((KEEP_DAYS - 1))" -delete
echo "$(date -u +%FT%TZ) backup $(basename "$ARCHIVE") ($copied bases, $(du -h "$ARCHIVE" | cut -f1))"
