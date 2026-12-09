#!/usr/bin/env bash
# Prepara un Cloud Server de DonWeb (Ubuntu 24.04 LTS) para la API de
# makeup_ar. Se corre UNA vez, como root, y se puede repetir sin romper nada.
#
#   scp -r deploy root@<IP_VPS>:/root/        (desde tu PC)
#   ssh root@<IP_VPS>                          (sesión interactiva: pide una contraseña)
#   bash /root/deploy/setup_vps.sh
#
# Hace: actualizaciones automáticas, usuario de servicio "makeup" (sin shell),
# usuario administrador "deploy" (sudo, solo clave SSH), Node 22, nginx,
# certbot, ufw (22/80/443), fail2ban, sqlite3, /opt/makeup-ai, la unidad
# systemd, el instalador de releases y SSH endurecido.
#
# Para no dejarte afuera, SSH se endurece (sin root, sin contraseñas) SOLO si
# "deploy" ya tiene una clave autorizada válida, está en sudo y tiene
# contraseña para sudo. Si falta algo, avisa y deja SSH como estaba.
# Paso a paso en docs/ar_engine/DEPLOY_DONWEB.md.
set -euo pipefail

APP_DIR=/opt/makeup-ai
SERVICE_USER=makeup
ADMIN_USER="${ADMIN_USER:-deploy}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DEBIAN_FRONTEND=noninteractive

log() { printf '\n==> %s\n' "$*"; }
warn() { printf '\n!!! %s\n' "$*" >&2; }

if [[ $EUID -ne 0 ]]; then
  echo "Correlo como root: bash $0" >&2
  exit 1
fi
for file in makeup-ai.service makeup-ai-release.sh backup.sh; do
  [[ -f "$HERE/$file" ]] || { echo "Falta $HERE/$file: subí la carpeta deploy completa." >&2; exit 1; }
done

log "Sistema al día y actualizaciones de seguridad automáticas"
apt-get update
apt-get -y full-upgrade
apt-get install -y ca-certificates curl gnupg unattended-upgrades nginx certbot python3-certbot-nginx ufw fail2ban sqlite3
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

log "Node.js 22 (repositorio de NodeSource, con su clave)"
if ! node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a===22&&b>=13)?0:1)' 2>/dev/null; then
  install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/nodesource.gpg
  echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
    > /etc/apt/sources.list.d/nodesource.list
  apt-get update
  apt-get install -y nodejs
fi
node -e 'const [a,b]=process.versions.node.split(".").map(Number);if(a<22||(a===22&&b<13)){console.error("Node "+process.versions.node+": hace falta 22.13 o más");process.exit(1)}'
echo "Node $(node --version), npm $(npm --version)"

log "Usuarios: $SERVICE_USER (servicio) y $ADMIN_USER (administrador)"
if ! id -u "$SERVICE_USER" >/dev/null 2>&1; then
  useradd --system --home-dir "$APP_DIR" --no-create-home --shell /usr/sbin/nologin "$SERVICE_USER"
fi
if ! id -u "$ADMIN_USER" >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" "$ADMIN_USER"
fi
usermod -aG sudo "$ADMIN_USER"
# Lee los backups (grupo makeup) para bajarlos a tu PC.
usermod -aG "$SERVICE_USER" "$ADMIN_USER"

ADMIN_HOME="$(getent passwd "$ADMIN_USER" | cut -d: -f6)"
AUTH="$ADMIN_HOME/.ssh/authorized_keys"
install -d -m 700 -o "$ADMIN_USER" -g "$ADMIN_USER" "$ADMIN_HOME/.ssh"
touch "$AUTH"
if [[ -s /root/.ssh/authorized_keys ]]; then
  # Copia las claves de root sin las opciones del principio (algunas imágenes
  # ponen command="echo ...", que dejaría a deploy sin poder entrar).
  while IFS= read -r line; do
    key="$(printf '%s\n' "$line" | grep -oE '(ssh-(ed25519|rsa|dss)|ecdsa-sha2-[a-z0-9]+|sk-[a-z0-9@.-]+) [A-Za-z0-9+/=]+( .*)?$' || true)"
    [[ -n "$key" ]] || continue
    grep -qxF "$key" "$AUTH" || printf '%s\n' "$key" >> "$AUTH"
  done < /root/.ssh/authorized_keys
fi
chown "$ADMIN_USER:$ADMIN_USER" "$AUTH"
chmod 600 "$AUTH"

if [[ "$(passwd -S "$ADMIN_USER" | awk '{print $2}')" != "P" ]]; then
  echo
  echo "Elegí una contraseña para $ADMIN_USER. La pide sudo; por SSH se entra solo con la clave."
  passwd "$ADMIN_USER"
fi

log "Carpetas de la app en $APP_DIR"
# 751: nginx (www-data) atraviesa hasta public/ sin poder listar ni leer el resto.
install -d -m 751 -o "$SERVICE_USER" -g "$SERVICE_USER" "$APP_DIR"
install -d -m 750 -o "$SERVICE_USER" -g "$SERVICE_USER" "$APP_DIR/releases" "$APP_DIR/data" "$APP_DIR/backups"
install -d -m 755 -o "$SERVICE_USER" -g "$SERVICE_USER" "$APP_DIR/public" "$APP_DIR/public/thumbs"

log "Servicio, instalador de releases y backup"
install -m 644 -o root -g root "$HERE/makeup-ai.service" /etc/systemd/system/makeup-ai.service
install -m 755 -o root -g root "$HERE/makeup-ai-release.sh" /usr/local/bin/makeup-ai-release
install -m 755 -o root -g root "$HERE/backup.sh" /usr/local/bin/makeup-ai-backup
systemctl daemon-reload
# Se habilita para el arranque; la primera vez arranca makeup-ai-release.
systemctl enable makeup-ai >/dev/null

SUDOERS=/etc/sudoers.d/makeup-ai
printf '%s ALL=(root) NOPASSWD: /usr/local/bin/makeup-ai-release\n' "$ADMIN_USER" > "$SUDOERS.tmp"
chmod 440 "$SUDOERS.tmp"
if visudo -cf "$SUDOERS.tmp" >/dev/null; then
  mv "$SUDOERS.tmp" "$SUDOERS"
else
  rm -f "$SUDOERS.tmp"
  warn "La regla de sudoers no validó: deploy.sh va a pedir la contraseña de $ADMIN_USER."
fi

log "Firewall (ufw): solo 22, 80 y 443"
ufw allow 22/tcp >/dev/null
ufw allow 80/tcp >/dev/null
ufw allow 443/tcp >/dev/null
ufw --force enable >/dev/null
ufw status verbose

log "fail2ban (bloquea IPs que prueban contraseñas por SSH)"
systemctl enable --now fail2ban >/dev/null

log "SSH: sin root y sin contraseñas"
DROPIN=/etc/ssh/sshd_config.d/00-makeup.conf
can_harden=true
id -nG "$ADMIN_USER" | grep -qw sudo || { can_harden=false; warn "$ADMIN_USER no está en sudo."; }
ssh-keygen -l -f "$AUTH" >/dev/null 2>&1 || { can_harden=false; warn "$ADMIN_USER no tiene una clave SSH válida en $AUTH."; }
[[ "$(passwd -S "$ADMIN_USER" | awk '{print $2}')" == "P" ]] || { can_harden=false; warn "$ADMIN_USER no tiene contraseña para sudo."; }
if $can_harden; then
  # 00-: sshd usa el PRIMER valor que lee, y en Ubuntu 50-cloud-init.conf
  # habilita las contraseñas.
  cat > "$DROPIN" <<'EOF'
# makeup_ar (deploy/setup_vps.sh): solo clave, sin root.
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
EOF
  mkdir -p /run/sshd
  if sshd -t; then
    systemctl reload ssh 2>/dev/null || systemctl restart ssh
    echo "SSH endurecido ($DROPIN)."
  else
    rm -f "$DROPIN"
    warn "sshd -t falló: no se cambió SSH."
  fi
else
  warn "SSH queda como estaba. Agregá la clave de $ADMIN_USER y volvé a correr este script."
fi

IP="$(hostname -I | awk '{print $1}')"
cat <<EOF

Listo. ANTES de cerrar esta sesión de root, desde OTRA terminal de tu PC probá:

  ssh $ADMIN_USER@$IP
  sudo -v          (pide la contraseña que elegiste)

Si entra, ya podés cerrar la sesión de root. Si no entra, NO la cierres:
borrá $DROPIN, corré "systemctl reload ssh" y revisá la clave.

Siguiente: nginx y certbot (paso 5 de docs/ar_engine/DEPLOY_DONWEB.md).
EOF
