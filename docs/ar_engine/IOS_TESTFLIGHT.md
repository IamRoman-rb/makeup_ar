# Mandar la app a un iPhone por TestFlight (sin Mac)

Para que alguien (por ejemplo, la clienta, con un iPhone 17 Pro Max) instale la app desde un link o un mail y la pruebe antes de publicarla. Es el camino de Apple para pruebas: no hace falta cable, ni PC, ni modo de desarrollador, y cada build dura **90 días**.

Si no hay cuenta paga, el único camino es el de `IOS_PRUEBA_SIN_CUENTA.md` (cable a una PC y la app vence a los 7 días). No sirve para mandarla a otra persona.

Cómo funciona: `.github/workflows/ios_testflight.yml` compila en una Mac de GitHub Actions con Xcode 26 (App Store Connect exige el SDK de iOS 26 desde abril de 2026), firma con el certificado de distribución y sube el `.ipa` a App Store Connect. Desde ahí, TestFlight se lo ofrece a quien invitaste.

## Una sola vez

### 1. Cuenta de Apple Developer

- https://developer.apple.com/programs/enroll — USD 99 por año. Hace falta igual para publicar.
- Como persona: sale en el día o en un par de días. Como empresa: pide un número D-U-N-S y tarda más. El nombre del vendedor que se ve en el App Store es el de la cuenta.
- Anotá el **Team ID** (10 caracteres): *Account → Membership details*.

### 2. Bundle id definitivo

Elegido (2026-12-15): **`site.glamur.app`**, que coincide con el dominio; el mismo es el `applicationId` de Android. Después de publicar no se puede cambiar. `IOS_BUNDLE_ID` tiene que valer eso.

*Certificates, Identifiers & Profiles → Identifiers → + → App IDs → App*, tipo **Explicit**, con ese bundle id. No hace falta activar ninguna capacidad: Face ID y el Keychain no la piden.

El proyecto versionado ya tiene `site.glamur.app` con firma automática: el workflow solo le pone la firma manual en la Mac del build.

### 3. Certificado de distribución (desde Git Bash, en la raíz del repo)

```bash
bash tools/ios/testflight_setup.sh csr tu-mail-de-apple@ejemplo.com
```

Crea la clave privada y el pedido en `~/glamur_ios_firma` (fuera del repo, **no lo subas a ningún lado**). Después:

1. *Certificates → + → Apple Distribution* → subir `~/glamur_ios_firma/dist.csr` → bajar `distribution.cer`.
2. `bash tools/ios/testflight_setup.sh p12 ~/Downloads/distribution.cer`

La cuenta permite 3 certificados de distribución: no hace falta crear uno por build, vale un año.

### 4. Perfil de App Store

*Profiles → + → **App Store Connect*** → el App ID del paso 2 → el certificado del paso 3 → nombre `Glamur App Store` → bajar el `.mobileprovision`. Si un día se renueva el certificado, hay que regenerar el perfil y volver a correr el paso 7.

### 5. La app en App Store Connect

https://appstoreconnect.apple.com → *Apps → + → New App*: iOS, nombre (tiene que ser único en todo el App Store; se puede cambiar antes de publicar), idioma principal español, el bundle id del paso 2 y un SKU cualquiera (`glamur-ios`).

### 6. Clave de API de App Store Connect (para subir sin Xcode)

*Users and Access → Integrations → App Store Connect API → Team Keys → +*, acceso **App Manager**. Anotá el **Key ID** y el **Issuer ID** y bajá el `AuthKey_XXXX.p8`: Apple deja bajarlo **una sola vez**. Guardalo en `~/glamur_ios_firma`.

### 7. Cargar los secretos en GitHub

```bash
bash tools/ios/testflight_setup.sh secrets \
  ~/Downloads/Glamur_App_Store.mobileprovision ~/glamur_ios_firma/AuthKey_XXXX.p8 \
  <KEY_ID> <ISSUER_ID> site.glamur.app <TEAM_ID>
```

Usa `gh` y no muestra ningún valor. Carga `IOS_DIST_CERT_P12_B64`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE_B64`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_B64` y las variables `IOS_BUNDLE_ID` e `IOS_TEAM_ID`. Si no estaba `LEGAL_JSON_B64` y existe `env/legal.json`, lo carga también (si no, los textos legales salen en BORRADOR). Opcional: la variable `IOS_DISPLAY_NAME` cambia el nombre bajo el ícono (por defecto `Glamur`).

El repo es público, pero los secretos no se ven en los logs ni llegan a PRs de forks: el workflow corre solo con un tag o a mano.

## Cada vez que quieras mandar una versión

```bash
git tag testflight-1      # 2, 3, ... (cualquier nombre que empiece con testflight-)
git push origin testflight-1
```

Compila el commit del tag. Cuando el workflow esté en `main`, también se puede correr con *Actions → iOS TestFlight → Run workflow*. El build tarda ~15 minutos, y Apple lo procesa en 5 a 30 minutos más (llega un mail). El número de build es el número de ejecución del workflow; la versión visible es la de `pubspec.yaml`.

**Cumplimiento de exportación:** la primera vez, App Store Connect pregunta en el build si la app usa cifrado. La app usa HTTPS y además AES para la base local (SQLite3MultipleCiphers), que no es el cifrado del sistema. Respondé según lo que decidas con quien te asesore en lo legal, y anotá la respuesta en `docs/compliance/RELEASE_CHECKLIST.md`. Cuando esté decidida, se puede fijar con `ITSAppUsesNonExemptEncryption` en `Info.plist` para que no pregunte más.

## Invitar a la clienta

**Opción A, recomendada: tester interna.** Sin revisión de Apple: cada build le llega apenas termina de procesarse.

1. *Users and Access → +*: su mail, rol **Customer Support** (el más chico) y acceso solo a esta app. Le llega un mail de App Store Connect y lo tiene que aceptar.
2. *Apps → la app → TestFlight → Internal Testing → +*: crear el grupo `Clienta` con "Automatic distribution" y agregarla.

**Opción B: tester externa** (sin darle acceso a App Store Connect). *TestFlight → External Testing → +*, agregar su mail o activar el **link público**. El primer build pasa por la revisión beta de Apple (en general menos de 24–48 h) y pide completar *Test Information*: descripción, mail de contacto y **una cuenta de prueba** para el revisor, porque la app pide registro (con DNI). Los builds siguientes de la misma versión suelen salir sin revisión.

Conviene agregarte también a vos como tester interno, para ver el build antes que ella.

### Mensaje para mandarle

> Hola. Te mandé la app para que la pruebes antes de publicarla:
> 1. Instalá **TestFlight** desde el App Store (es la app oficial de Apple para probar apps).
> 2. Abrí el mail de invitación que te llegó de Apple (o el link que te pasé) desde el iPhone y tocá **Ver en TestFlight** → **Aceptar** → **Instalar**.
> 3. Abrí la app y aceptá el permiso de la cámara.
>
> Si algo falla o no te gusta, sacá una captura de pantalla: TestFlight te ofrece mandármela con un comentario. Si la app se cierra sola, TestFlight te pregunta si querés enviar el informe: decile que sí. Cada versión dura 90 días y las nuevas te llegan solas.

## Qué mirar de lo que manda

- *TestFlight → Feedback*: capturas con comentario y cierres (con el informe de fallo simbolizado, porque el workflow sube los símbolos).
- Como es la primera vez que la app corre en un iPhone real con un build de App Store, revisá el checklist de paridad de `IOS.md` con lo que cuente: si se ve la cámara, si el maquillaje sigue a la cara y si anda fluido.

## Problemas conocidos

| Error en el workflow | Qué hacer |
|---|---|
| `Falta configurar: ...` | Falta ese secreto o variable: paso 7. |
| `La imagen no trae Xcode 26` | Cambiar `runs-on` a una imagen más nueva (`macos-26`). |
| `El perfil es de X y se esperaba Y` | El perfil es de otro bundle id o de otro equipo: regenerarlo (paso 4). |
| `No signing certificate` / `doesn't include signing certificate` | El perfil no tiene el certificado del `.p12`: regenerar el perfil con ese certificado. |
| `The bundle version must be higher` | Ya se subió ese número de build: volver a correr el workflow (sube el número solo). |
| `ITMS-90683` / `ITMS-91053` (permiso o API sin declarar) | Falta un texto de permiso en `Info.plist` o el `PrivacyInfo.xcprivacy` (ver `IOS.md` §Antes de publicar). |
| `No suitable application records were found` | Falta crear la app en App Store Connect (paso 5) o el bundle id no coincide. |

## Seguridad

- `~/glamur_ios_firma` tiene la clave del certificado, su contraseña y la clave de API: no va al repo (`.gitignore` igual bloquea `*.p12`, `*.p8`, `*.mobileprovision`, `*.cer`, `*.key` y `*.csr`).
- Si se filtra algo: revocar el certificado en *Certificates* y la clave en *Integrations*, crear nuevos y volver a correr los pasos 3, 4, 6 y 7.
