#!/usr/bin/env bash
# Publica la API en el VPS. Se corre desde tu PC, en Git Bash, parado en la
# raíz del repo:
#
#   ./deploy/deploy.sh <IP_VPS> <DOMINIO>
#   ./deploy/deploy.sh --dry-run     (pasos 1 y 2: compila, testea y muestra
#                                     el paquete, sin subir nada)
#
# 1. Compila y testea server/ localmente (npm ci + npm test, que incluye el
#    build y copia el esquema de recetas).
# 2. Arma un paquete solo con lib/, package*.json, seed/ y las portadas de los
#    filtros (thumbs/, desde assets/covers/; sin node_modules, .env ni data/)
#    y lo sube por scp al usuario deploy.
# 3. En el VPS, makeup-ai-release instala dependencias de producción, cambia
#    de release y reinicia; si /v1/health no responde, vuelve al anterior.
# 4. Verifica https://api.<DOMINIO>/v1/health.
# Si un paso falla, se corta ahí: nada se reinicia antes del paso 3.
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  shift
fi
IP="${1:-}"
DOMAIN="${2:-}"
SSH_USER="${SSH_USER:-deploy}"

usage() {
  echo "Uso: ./deploy/deploy.sh <IP_VPS> <DOMINIO>" >&2
  exit 1
}
if ! $DRY_RUN; then
  [[ -n "$IP" && -n "$DOMAIN" ]] || usage
  [[ "$IP" != *"<"* && "$DOMAIN" != *"<"* ]] || { echo "Reemplazá <IP_VPS> y <DOMINIO> por los valores reales." >&2; exit 1; }
  [[ "$DOMAIN" != api.* ]] || { echo "Pasá el dominio sin api. (el script usa api.$DOMAIN)." >&2; exit 1; }
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER="$ROOT/server"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

echo "==> 1/4 Compilando y testeando server/"
cd "$SERVER"
npm ci --no-audit --no-fund
npm test

echo "==> 2/4 Armando el paquete"
mkdir -p "$STAGE/pkg"
cp -R lib seed package.json package-lock.json "$STAGE/pkg/"
# Los tests compilados no van al servidor.
rm -rf "$STAGE/pkg/lib/test"
# Portadas de los filtros: el catálogo las nombra /thumbs/preset-<id>.webp.
mkdir -p "$STAGE/pkg/thumbs"
for cover in "$ROOT"/assets/covers/*.webp; do
  cp "$cover" "$STAGE/pkg/thumbs/preset-$(basename "$cover")"
done
[[ -f "$STAGE/pkg/lib/src/index.js" && -f "$STAGE/pkg/lib/src/generated/recipe_v2.schema.json" ]] || {
  echo "Falta el build (lib/src/index.js o el esquema generado)." >&2
  exit 1
}
tar -czf "$STAGE/makeup-ai-upload.tar.gz" -C "$STAGE/pkg" .
echo "    $(du -h "$STAGE/makeup-ai-upload.tar.gz" | cut -f1)"
if $DRY_RUN; then
  tar -tzf "$STAGE/makeup-ai-upload.tar.gz" | grep -vE '/$' | sed 's/^/    /' | head -n 40
  echo "==> Dry run: no se subió nada."
  exit 0
fi

echo "==> 3/4 Subiendo e instalando en $SSH_USER@$IP"
scp "$STAGE/makeup-ai-upload.tar.gz" "$SSH_USER@$IP:makeup-ai-upload.tar.gz"
ssh "$SSH_USER@$IP" sudo /usr/local/bin/makeup-ai-release

echo "==> 4/4 Verificando https://api.$DOMAIN/v1/health"
if curl -fsS --max-time 15 "https://api.$DOMAIN/v1/health"; then
  echo
  echo "==> Listo: la API responde en https://api.$DOMAIN"
else
  echo
  echo "El servidor quedó instalado pero no responde por HTTPS: revisá nginx, certbot y el DNS (paso 11 de DEPLOY_DONWEB.md)." >&2
  exit 1
fi
