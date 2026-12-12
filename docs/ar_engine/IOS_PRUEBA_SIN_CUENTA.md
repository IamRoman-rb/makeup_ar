# Probar la app en un iPhone sin cuenta paga de Apple

Para que alguien pruebe la app en su iPhone sin pagar Apple Developer (USD 99 por año). Es solo para pruebas y tiene límites:

- La app **vence a los 7 días**. Para seguir usándola hay que reinstalarla con los mismos pasos.
- El iPhone tiene que estar **conectado por cable** a una PC con Windows (o a una Mac) para instalarla. No se puede mandar por link.
- Un Apple ID gratis permite como máximo 3 apps instaladas así al mismo tiempo.
- La app sale en `release`, con el servidor de producción (`https://glamur.site`).

Para mandarla por link (TestFlight) hace falta la cuenta paga.

## 1. Compilar el .ipa

### Con GitHub Actions (el camino que se usa)

`.github/workflows/ios_unsigned.yml` compila en una Mac de GitHub (gratis: el repo es público) en cada push que toca iOS, y a mano con *Run workflow* cuando el archivo esté en `main`. Tarda unos 10 minutos. El `.ipa` queda en los artefactos del run:

`gh run download <id> -n Glamur_sin_firma -D build/ios_ipa`

Datos legales: secreto `LEGAL_JSON_B64` del repo (mismo valor que abajo); sin él, BORRADOR.

### Con Codemagic (alternativa)

1. Entrá a https://codemagic.io con la cuenta de GitHub y agregá el repo `makeup_ar`.
2. En *Environment variables*, creá el grupo `makeup_ios` con la variable secreta `LEGAL_JSON_B64`. El valor se saca en PowerShell con:
   `[Convert]::ToBase64String([IO.File]::ReadAllBytes("env\legal.json"))`
   Sin esa variable, la app muestra los textos legales en BORRADOR.
3. *Start new build* → rama con `codemagic.yaml` → workflow **iOS sin firma (Sideloadly)**.
4. Cuando termine, descargá `Glamur_sin_firma.ipa` de los artefactos.

El plan gratis da 500 minutos de Mac M2 por mes. Un build tarda entre 15 y 25 minutos.

## 2. Instalar en el iPhone con Sideloadly (en la PC donde se conecta el iPhone)

1. Instalá iTunes **desde la web de Apple** (no la versión de la Microsoft Store) y Sideloadly (https://sideloadly.io).
2. Conectá el iPhone por cable, desbloquealo y tocá **Confiar** en esta computadora.
3. En Sideloadly, arrastrá el `.ipa`, elegí el iPhone, escribí un Apple ID (conviene uno creado para esto, no el personal) y tocá **Start**. Si pide la contraseña o un código de verificación, ingresalos.
4. En el iPhone:
   - *Ajustes → Privacidad y seguridad → Modo de desarrollador* → activarlo (se reinicia el iPhone).
   - *Ajustes → General → VPN y gestión de dispositivos* → elegir el Apple ID → **Confiar**.
5. Abrí la app y aceptá el permiso de cámara.

## Qué contar de vuelta

- Si abre, si se ve la cámara y si el maquillaje sigue a la cara.
- Si se cierra sola: en *Ajustes → Privacidad y seguridad → Análisis y mejoras → Datos de análisis* aparece un archivo `Runner-…`, que hay que mandar.
