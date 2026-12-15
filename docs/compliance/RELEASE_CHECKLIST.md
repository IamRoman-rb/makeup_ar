# Checklist de publicación (Argentina, Android e iOS)

**Fecha:** 2026-11-02 · Ver también `DATA_INVENTORY.md` y `LEGAL_MATRIX.md`.

Nada de esto se hizo de forma remota: no se desplegó nada, no se publicó la app ni se tocaron consolas.

## 1. Bloqueos (no publicar hasta resolverlos)

| # | Bloqueo | Qué hacer | Dónde |
|---|---|---|---|
| B1 | Datos del responsable vacíos: los textos legales muestran `[COMPLETAR: …]` y el banner BORRADOR | Completar `env/legal.json` (copiar de `env/legal.example.json`) y compilar con `--dart-define-from-file=env/legal.json` | §2 |
| B2 | Textos legales sin revisión de un abogado argentino (todos los `[REVISAR: …]` de `assets/legal/*.md`) | Revisión legal; reemplazar los `[REVISAR]` por el texto final en los 4 idiomas; recién ahí `LEGAL_REVIEWED=true` | `assets/legal/` |
| B3 | Edad mínima sin definir: el registro no bloquea a nadie | Definirla con un abogado → `LEGAL_MINIMUM_AGE` | `env/legal.json` |
| B4 | ~~El VIP es solo la guía con IA: sin el servidor desplegado no desbloquea nada~~ **Resuelto (2026-12-15):** el servidor de la web está en producción en `https://glamur.site` | Compilar el build de la tienda con `--dart-define=AI_SERVER_URL=https://glamur.site` | `AI_SERVER_URL` |
| B5 | ~~`applicationId` / bundle id `com.example.*`~~ **Resuelto (2026-12-15):** `site.glamur.app` en Android (`applicationId`; el `namespace` interno queda) e iOS (`PRODUCT_BUNDLE_IDENTIFIER`). Instalar encima de la versión vieja no se puede: es otra app (los datos de `com.example.ar_makeup_app` no pasan) | Registrar `site.glamur.app` en Apple (App ID) y en Play Console al crear la app | — |
| B6 | Sin keystore de release | Crear la keystore (fuera del repo) y `android/key.properties` con `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Activar Play App Signing | `android/` |
| B7 | Sin URL pública de política de privacidad ni de solicitud de borrado de cuenta (las exigen Play y App Store) | Publicar el texto final en una web del operador y cargar las URLs en las consolas | Consolas |
| B8 | Formularios Data Safety (Play) y App Privacy (Apple) | Cargar con el borrador de `DATA_INVENTORY.md` §6, revisado | Consolas |
| B9 | ~~iOS sin `PrivacyInfo.xcprivacy`, sin `PERMISSION_CAMERA=1` en el Podfile y textos de permisos solo en español~~ **Resuelto (2026-12-15):** privacy manifest en el target Runner, `PERMISSION_CAMERA=1` en el `post_install` y `InfoPlist.strings` en es/en/pt/fr. Falta: revisar en Xcode el reporte de privacidad de los pods (Product > Archive > Generate Privacy Report) | `docs/ar_engine/IOS.md` | `ios/` |
| B11 | DNI en el registro (dato personal) | Revisar con un abogado: base legal, finalidad, plazo y texto de la política. En el VPS: `DNI_PEPPER` generado una vez y guardado fuera del servidor (si cambia, los DNI registrados dejan de coincidir). El control de edad por cámara no se usa (`docs/ar_engine/AGE_GUARD.md`) | `LEGAL_MATRIX.md` H21, `docs/ar_engine/DEPLOY_DONWEB.md` §6 |
| B12 | ~~IA (Claude) sin servidor en producción~~ **Resuelto (2026-12-15):** la IA la sirve el servidor de la web en `https://glamur.site` (`server/` queda como legado). Pendiente de verificar: backups bajados fuera del VPS y la key de Anthropic solo en el `.env` del servidor | Compilar con `--dart-define=AI_SERVER_URL=https://glamur.site` | servidor de la web |
| B13 | ~~El servidor de IA confía en el id de cuenta que manda la app~~ **Resuelto:** cuentas en el servidor con tokens; la guía usa `Authorization: Bearer` sin `userId` en el cuerpo (`docs/ar_engine/AI_SERVER.md` §Cuentas y tokens). Play Integrity / App Attest quedan como mejora opcional | — | `server`, app |
| B14 | IA dentro de la suscripción: revisar términos de Anthropic (uso comercial, contenido generado), políticas de las tiendas sobre IA generativa (Play: reporte de contenido ofensivo) y completar los `[REVISAR]`/`[COMPLETAR]` nuevos de la política (Anthropic, hosting, plazo de contadores) | Revisión legal; textos del VIP en los términos | `assets/legal/` |
| B15 | El VIP se paga fuera de la app (web, Mercado Pago). Google Play y App Store prohíben llevar desde la app a pagar fuera contenido digital (botones, enlaces, precios, textos tipo "más barato en la web"); las excepciones dependen del país y del programa y cambian seguido | Revisar las políticas vigentes de las dos tiendas antes de publicar. La app solo reconoce el VIP: sin paywall, precios ni enlaces de compra (lo prueban `coach_ask_test` y `legal_document_test`) | Consolas, `assets/legal/` |
| B10 | Probar en el E20 el permiso de cámara nuevo, la foto de perfil re-codificada (orientación EXIF) y el borrado de cuenta | Recorrido del §5 | Teléfono |

## 2. Datos que tiene que completar el operador

Todo va en `env/legal.json` (no es secreto; se puede versionar si se quiere). Cada campo vacío aparece como `[COMPLETAR: …]` en la app.

| Campo (`--dart-define`) | Qué es | Dónde aparece |
|---|---|---|
| `LEGAL_CONTROLLER_NAME` | Razón social o nombre del responsable | Política, términos |
| `LEGAL_CONTROLLER_TAX_ID` | CUIT | Política, términos |
| `LEGAL_CONTROLLER_ADDRESS` | Domicilio legal | Política, términos |
| `LEGAL_PRIVACY_EMAIL` | Email para derechos de datos personales | Política, Privacidad y datos |
| `LEGAL_SUPPORT_CONTACT` | Soporte y reclamos de consumo | Política, términos |
| `LEGAL_JURISDICTION` | Ley aplicable y jurisdicción (abogado) | Términos |
| `LEGAL_EFFECTIVE_DATE` | Fecha de vigencia | Política, términos |
| `LEGAL_MINIMUM_AGE` | Edad mínima (entero; 0 = sin definir) | Registro, política, términos |
| `LEGAL_REVIEWED` | `true` solo después de la revisión legal | Quita el banner BORRADOR |

Además, en los textos (no son campos): contenido del VIP (`terms_*.md`).

## 3. Decisiones pendientes del operador

- **Copia de seguridad de Android/iCloud** (`DATA_INVENTORY.md` §4): mantener (hoy), excluir la base o desactivar.
- ~~**Google Fonts**~~ **Resuelto (2026-12-15):** Playfair Display e Inter empaquetadas en `assets/google_fonts/` (`python tools/fonts/fetch_google_fonts.py`, `--check`) y `allowRuntimeFetching = false`. Suma 1,8 MB sin comprimir: medir el APK en el E20.
- **Tono de piel**: si el abogado lo considera dato sensible, pasar a opcional explícito (sin valor por defecto) y consentimiento específico.
- **Registro de la base ante la AAIP**: lo define el abogado.

## 4. Pasos remotos (no ejecutados)

- RevenueCat ya no se usa (2026-12-10): borrar el proyecto o la offering si existían y revocar las keys.
- Play Console: ficha, Data Safety, URL de política y de borrado, clasificación de contenido, público objetivo y edad.
- App Store Connect: App Privacy, EULA o términos propios en la descripción, URL de política, clasificación por edad.
- Google Cloud: el proyecto de Firebase de `android/app/google-services.json` ya no se usa. Sacar el archivo del repo (`git rm --cached android/app/google-services.json` y agregarlo a `.gitignore`) y **restringir o rotar la API key** en Google Cloud Console. El archivo está protegido por el hook del repo y no se modificó.
- `functions/.env.local`: quedó ignorado por `.gitignore`. Si contiene una key real, **revocarla** (no se leyó su contenido).
- Historial del repo público con `deepar.aar` (AUDIT.md §4.3): revisar la licencia de DeepAR.

## 5. Recorrido manual en el E20 (profile)

`flutter run --profile -d <id> --dart-define-from-file=env/legal.json --dart-define=AI_SERVER_URL=<servidor>`

1. Instalación limpia → Registro: la casilla de aceptación es obligatoria; los enlaces abren los borradores; con `LEGAL_MINIMUM_AGE` definida, una fecha menor bloquea.
2. Foto de perfil: elegir una foto vertical de la cámara (con ubicación) → se ve derecha; Perfil > Privacidad y datos > "Copiar mis datos" no muestra la ruta. Comprobar con `adb shell run-as <paquete> ls files/profile_photos` que el archivo es `.png`.
3. Catálogo → Probar en AR: aparece "Acceso a la cámara" antes del diálogo del sistema. Probar "Ahora no" → vista con "Permitir cámara"; negar dos veces → "Abrir ajustes". Repetir en la Guía.
4. VIP: con una cuenta VIP, el Perfil muestra "VIP activo hasta …"; sin VIP, la guía con IA avisa que es parte del VIP sin ningún botón, enlace ni precio.
5. Borrar cuenta: vuelve al login; `profile_photos` queda vacío para ese usuario.
6. Medir `STARTUP` como siempre: el cambio de `main.dart` (licencias, `debugPrint`) no debería mover el arranque.
7. Después de guardar la foto de perfil y de usar "Desde foto" en el Studio: `adb shell run-as <paquete> ls cache` no debería mostrar copias de image_picker (`discardPickedFile`).

## 7. Revisión perf-auditor (2026-11-02)

Sin trabajo por frame en lo agregado. Corregido: el reintento de "Editar perfil" leía un temporal ya borrado (ahora se borra al cerrar la pantalla); `TestFilterView` ya no crea el renderer nativo solo para detenerlo si se negó la cámara; el pedido de permiso no abre el diálogo del sistema si la vista se cerró y no deja un spinner eterno si el canal falla; avatar del registro con `ResizeImage`; `discardPickedFile` compara rutas reales (enlaces `/data/user/0` ↔ `/data/data`). A verificar en el E20: el punto 7.

## 6. Build de release

- `flutter build appbundle --dart-define-from-file=env/legal.json` falla a propósito sin `android/key.properties` o con `com.example.*`.
- `flutter run --release` también usa `assembleRelease`: para probar en el teléfono, usar `--profile`.
- En release no hay admin local (Studio y editor ocultos). Para un build interno con admin: `--dart-define=LOCAL_ADMIN=true` (nunca en el que se sube a la tienda).
