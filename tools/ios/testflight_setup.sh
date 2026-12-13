#!/usr/bin/env bash
# Prepara la firma de iOS para TestFlight desde Windows (Git Bash), sin Mac.
# Los archivos sensibles quedan FUERA del repo, en $FIRMA_DIR (por defecto ~/glamur_ios_firma).
# Pasos completos en docs/ar_engine/IOS_TESTFLIGHT.md.
#
#   bash tools/ios/testflight_setup.sh csr <email>
#       Crea la clave privada y el pedido de certificado (CSR) para subir a developer.apple.com.
#   bash tools/ios/testflight_setup.sh p12 <distribution.cer>
#       Junta el certificado que bajaste de Apple con la clave y arma el .p12.
#   bash tools/ios/testflight_setup.sh secrets <perfil.mobileprovision> <AuthKey_XXXX.p8> <KEY_ID> <ISSUER_ID> <BUNDLE_ID> <TEAM_ID>
#       Carga los secretos y variables del repo con gh, sin mostrarlos.
set -euo pipefail

FIRMA_DIR="${FIRMA_DIR:-$HOME/glamur_ios_firma}"
mkdir -p "$FIRMA_DIR"
chmod 700 "$FIRMA_DIR" 2>/dev/null || true

die() { echo "Error: $*" >&2; exit 1; }
need_file() { [ -f "$1" ] || die "no existe $1"; }

cmd="${1:-}"
case "$cmd" in
  csr)
    email="${2:-}"
    [ -n "$email" ] || die "uso: csr <email de la cuenta de Apple Developer>"
    [ -f "$FIRMA_DIR/dist.key" ] && die "ya existe $FIRMA_DIR/dist.key (borralo si querés empezar de nuevo)"
    # MSYS_NO_PATHCONV: Git Bash convertiría "/emailAddress=..." en una ruta de Windows.
    MSYS_NO_PATHCONV=1 openssl req -new -newkey rsa:2048 -nodes \
      -keyout "$FIRMA_DIR/dist.key" -out "$FIRMA_DIR/dist.csr" \
      -subj "/emailAddress=$email/CN=Glamur Distribution/C=AR"
    chmod 600 "$FIRMA_DIR/dist.key"
    echo "Listo: subí $FIRMA_DIR/dist.csr en developer.apple.com > Certificates > + > Apple Distribution."
    ;;

  p12)
    cer="${2:-}"
    [ -n "$cer" ] || die "uso: p12 <distribution.cer>"
    need_file "$cer"; need_file "$FIRMA_DIR/dist.key"
    openssl x509 -inform DER -in "$cer" -out "$FIRMA_DIR/dist.pem"
    pass=$(openssl rand -hex 16)
    printf '%s' "$pass" > "$FIRMA_DIR/p12_password.txt"
    chmod 600 "$FIRMA_DIR/p12_password.txt"
    # -legacy: el "security import" de macOS no lee los .p12 con el cifrado por defecto de OpenSSL 3.
    openssl pkcs12 -export -legacy -inkey "$FIRMA_DIR/dist.key" -in "$FIRMA_DIR/dist.pem" \
      -name "Glamur Distribution" -out "$FIRMA_DIR/dist.p12" -passout "file:$FIRMA_DIR/p12_password.txt"
    chmod 600 "$FIRMA_DIR/dist.p12"
    echo "Listo: $FIRMA_DIR/dist.p12 (contraseña en p12_password.txt)."
    ;;

  secrets)
    [ $# -eq 7 ] || die "uso: secrets <perfil.mobileprovision> <AuthKey_XXXX.p8> <KEY_ID> <ISSUER_ID> <BUNDLE_ID> <TEAM_ID>"
    profile="$2"; p8="$3"; key_id="$4"; issuer="$5"; bundle="$6"; team="$7"
    need_file "$profile"; need_file "$p8"
    need_file "$FIRMA_DIR/dist.p12"; need_file "$FIRMA_DIR/p12_password.txt"
    command -v gh > /dev/null || die "falta gh (GitHub CLI)"
    case "$bundle" in com.example.*) die "el bundle id no puede ser com.example.*" ;; esac
    [ ${#team} -eq 10 ] || die "el Team ID tiene 10 caracteres"

    base64 -w0 "$FIRMA_DIR/dist.p12" | gh secret set IOS_DIST_CERT_P12_B64
    gh secret set IOS_DIST_CERT_PASSWORD < "$FIRMA_DIR/p12_password.txt"
    base64 -w0 "$profile" | gh secret set IOS_PROFILE_B64
    base64 -w0 "$p8" | gh secret set ASC_KEY_P8_B64
    printf '%s' "$key_id" | gh secret set ASC_KEY_ID
    printf '%s' "$issuer" | gh secret set ASC_ISSUER_ID
    gh variable set IOS_BUNDLE_ID --body "$bundle"
    gh variable set IOS_TEAM_ID --body "$team"

    if ! gh secret list | grep -q '^LEGAL_JSON_B64'; then
      if [ -f env/legal.json ]; then
        base64 -w0 env/legal.json | gh secret set LEGAL_JSON_B64
        echo "Cargado LEGAL_JSON_B64 desde env/legal.json."
      else
        echo "Aviso: sin env/legal.json ni LEGAL_JSON_B64, la app sale con los textos legales en BORRADOR."
      fi
    fi
    echo "Listo. Secretos cargados:"; gh secret list; gh variable list
    ;;

  *)
    sed -n '2,12p' "$0"
    exit 1
    ;;
esac
