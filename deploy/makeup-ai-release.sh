#!/usr/bin/env bash
# Instala un release de la API (lo llama deploy/deploy.sh por SSH):
#
#   sudo /usr/local/bin/makeup-ai-release
#
# Toma ~/makeup-ai-upload.tar.gz del usuario que llamó a sudo, lo extrae en
# /opt/makeup-ai/releases/<fecha>, corre "npm ci --omit=dev" como makeup y,
# SOLO si todo eso anduvo, mueve el symlink "current" y reinicia. Si después
# del reinicio /v1/health no responde, vuelve al release anterior.
# Lo instala setup_vps.sh en /usr/local/bin (root, 755); sudo lo permite sin
# contraseña solo para el usuario administrador.
set -euo pipefail

APP_DIR=/opt/makeup-ai
SERVICE_USER=makeup
KEEP_RELEASES=3

if [[ $EUID -ne 0 || -z "${SUDO_USER:-}" ]]; then
  echo "Uso: sudo makeup-ai-release (desde el usuario que subió el release)" >&2
  exit 1
fi
UPLOAD="$(getent passwd "$SUDO_USER" | cut -d: -f6)/makeup-ai-upload.tar.gz"
[[ -f "$UPLOAD" ]] || { echo "No está $UPLOAD: subilo con deploy/deploy.sh." >&2; exit 1; }
[[ -f "$APP_DIR/.env" ]] || { echo "Falta $APP_DIR/.env (paso 6 de DEPLOY_DONWEB.md): no se instala nada." >&2; exit 1; }

PORT="$(sed -n 's/^PORT=\([0-9]\{1,5\}\)[[:space:]]*$/\1/p' "$APP_DIR/.env" | tail -n 1)"
PORT="${PORT:-8787}"
STAMP="$(date -u +%Y%m%d-%H%M%S)"
DEST="$APP_DIR/releases/$STAMP"

echo "==> Extrayendo en $DEST"
install -d -m 750 -o "$SERVICE_USER" -g "$SERVICE_USER" "$DEST"
tar -xzf "$UPLOAD" -C "$DEST" --no-same-owner --no-same-permissions
chown -R "$SERVICE_USER:$SERVICE_USER" "$DEST"
for required in lib/src/index.js lib/src/generated/recipe_v2.schema.json package.json package-lock.json seed/presets.json; do
  [[ -f "$DEST/$required" ]] || { echo "Release incompleto: falta $required" >&2; rm -rf "$DEST"; exit 1; }
done

echo "==> npm ci --omit=dev (como $SERVICE_USER)"
if ! sudo -u "$SERVICE_USER" -H bash -c 'cd "$1" && npm ci --omit=dev --no-audit --no-fund' _ "$DEST"; then
  echo "npm ci falló: no se cambia nada ni se reinicia." >&2
  rm -rf "$DEST"
  exit 1
fi

PREVIOUS="$(readlink -f "$APP_DIR/current" 2>/dev/null || true)"
switch_to() {
  ln -sfn "$1" "$APP_DIR/current.new"
  mv -Tf "$APP_DIR/current.new" "$APP_DIR/current"
}
healthy() {
  local i
  for i in $(seq 1 20); do
    if curl -fsS --max-time 2 "http://127.0.0.1:$PORT/v1/health" >/dev/null 2>&1; then return 0; fi
    sleep 1
  done
  return 1
}

echo "==> Activando $STAMP y reiniciando"
switch_to "$DEST"
systemctl restart makeup-ai
if healthy; then
  echo "==> OK: /v1/health responde"
else
  echo "El servicio no respondió. Últimas líneas del log:" >&2
  journalctl -u makeup-ai -n 30 --no-pager >&2 || true
  if [[ -n "$PREVIOUS" && -d "$PREVIOUS" ]]; then
    echo "==> Volviendo a $(basename "$PREVIOUS")" >&2
    switch_to "$PREVIOUS"
    systemctl restart makeup-ai
  fi
  exit 1
fi

# Portadas de los filtros (paquete thumbs/ -> public/thumbs/, las sirve nginx).
if [[ -d "$DEST/thumbs" ]]; then
  install -d -m 755 -o "$SERVICE_USER" -g "$SERVICE_USER" "$APP_DIR/public/thumbs"
  find "$DEST/thumbs" -maxdepth 1 -type f -name '*.webp' -exec install -m 644 -o "$SERVICE_USER" -g "$SERVICE_USER" {} "$APP_DIR/public/thumbs/" \;
  echo "==> Portadas: $(find "$DEST/thumbs" -maxdepth 1 -name '*.webp' | wc -l) en public/thumbs"
fi

rm -f "$UPLOAD"
# Quedan los últimos releases (el activo nunca se borra).
current="$(readlink -f "$APP_DIR/current")"
find "$APP_DIR/releases" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort -r | tail -n +$((KEEP_RELEASES + 1)) |
  while read -r old; do
    [[ "$APP_DIR/releases/$old" == "$current" ]] || rm -rf "${APP_DIR:?}/releases/$old"
  done
echo "==> Release $STAMP instalado"
