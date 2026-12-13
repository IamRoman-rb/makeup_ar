# Probar la app en un iPhone sin cuenta paga de Apple

Para que alguien pruebe la app en su iPhone sin pagar Apple Developer (USD 99 por año). Es solo para pruebas y tiene límites:

- La app **vence a los 7 días**. Para seguir usándola hay que reinstalarla con los mismos pasos.
- El iPhone tiene que estar **conectado por cable** a una PC con Windows (o a una Mac) para instalarla. No se puede mandar por link.
- Un Apple ID gratis permite como máximo 3 apps instaladas así al mismo tiempo.
- La app sale en `release`, con el servidor de producción (`https://glamur.site`).

Para mandarla por link (TestFlight) hace falta la cuenta paga: ver `IOS_TESTFLIGHT.md`.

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
3. *Start new build* → rama con `codemagic.yaml` → workflow **iOS sin firma (Impactor)**.
4. Cuando termine, descargá `Glamur_sin_firma.ipa` de los artefactos.

El plan gratis da 500 minutos de Mac M2 por mes. Un build tarda entre 15 y 25 minutos.

## 2. Instalar en el iPhone o iPad con Impactor (en la PC donde se conecta)

Se usa Impactor (código abierto, MIT, https://github.com/CLARATION/Impactor). Sideloadly se descartó: el 2026-12-12 su instalador no tenía firma digital y su hash no coincidía con el de winget.

1. `winget install --id Apple.iTunes -e` y `winget install --id CLARATION.Impactor.GUI -e`.
2. Si en *Servicios* no aparece **Apple Mobile Device Service** (la instalación silenciosa de iTunes a veces no lo trae): extraer `iTunes64Setup.exe` con 7-Zip, comprobar que `AppleMobileDeviceSupport64.msi` esté firmado por Apple Inc. e instalarlo con `msiexec /i AppleMobileDeviceSupport64.msi`.
3. Requisito: iOS/iPadOS 15 o posterior (mínimo de Flutter 3.47; el motor además necesita OpenGL ES 3). Con uno más viejo Impactor falla con `DeviceOSVersionTooLow`.
4. Conectar el dispositivo por cable, desbloquearlo y tocar **Confiar** en esta computadora.
5. En Impactor: iniciar sesión con un Apple ID (conviene uno creado para esto, no el personal), arrastrar el `.ipa` y elegir instalar en el dispositivo.
6. En el dispositivo, **después** de instalar (antes no aparecen estas opciones):
   - Tocar el ícono de la app: avisa que el desarrollador no es de confianza.
   - *Ajustes → Privacidad y seguridad → Modo de desarrollador* → activarlo (se reinicia). Solo existe en iOS/iPadOS 16 o posterior.
   - *Ajustes → General → VPN y gestión de dispositivos* → elegir el Apple ID → **Confiar**.
7. Abrir la app y aceptar el permiso de cámara.

### Error `failed to parse raw pairing file from bytes`

El emparejamiento que guarda el servicio de Apple en Windows (`C:\ProgramData\Apple\Lockdown\<UDID>.plist`) no trae `WiFiMACAddress` y la librería de Impactor lo exige. Arreglo: copiar el archivo y agregarle, antes del último `</dict>`, `<key>WiFiMACAddress</key><string>xx:xx:xx:xx:xx:xx</string>` (la dirección Wi-Fi de *Ajustes → General → Información*; por USB no se usa, sirve cualquiera) y `<key>UDID</key><string><UDID></string>`.

## Qué contar de vuelta

- Si abre, si se ve la cámara y si el maquillaje sigue a la cara.
- Si se cierra sola: en *Ajustes → Privacidad y seguridad → Análisis y mejoras → Datos de análisis* aparece un archivo `Runner-…`, que hay que mandar.
