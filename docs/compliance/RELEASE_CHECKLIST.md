# Checklist de publicación (Argentina, Android e iOS)

**Fecha:** 2026-11-02 · Ver también `DATA_INVENTORY.md` y `LEGAL_MATRIX.md`.

Nada de esto se hizo de forma remota: no se desplegó nada, no se publicó la app ni se tocaron consolas.

## 1. Bloqueos (no publicar hasta resolverlos)

| # | Bloqueo | Qué hacer | Dónde |
|---|---|---|---|
| B1 | Datos del responsable vacíos: los textos legales muestran `[COMPLETAR: …]` y el banner BORRADOR | Completar `env/legal.json` (copiar de `env/legal.example.json`) y compilar con `--dart-define-from-file=env/legal.json` | §2 |
| B2 | Textos legales sin revisión de un abogado argentino (todos los `[REVISAR: …]` de `assets/legal/*.md`) | Revisión legal; reemplazar los `[REVISAR]` por el texto final en los 4 idiomas; recién ahí `LEGAL_REVIEWED=true` | `assets/legal/` |
| B3 | Edad mínima sin definir: el registro no bloquea a nadie | Definirla con un abogado → `LEGAL_MINIMUM_AGE` | `env/legal.json` |
| B4 | El VIP es solo la guía con IA (desde 2026-12-10 no hay videos): sin el servidor desplegado no desbloquea nada | Desplegar el servidor de la web (`web_ar_make_up`, reemplaza a `server/`) y compilar con `AI_SERVER_URL` | `AI_SERVER_URL` |
| B5 | `applicationId` / bundle id `com.example.*` | Elegir el definitivo y cambiarlo en `android/app/build.gradle.kts` (`namespace` y `applicationId`) e `ios/Runner.xcodeproj` (`PRODUCT_BUNDLE_IDENTIFIER`) | — |
| B6 | Sin keystore de release | Crear la keystore (fuera del repo) y `android/key.properties` con `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Activar Play App Signing | `android/` |
| B7 | Sin URL pública de política de privacidad ni de solicitud de borrado de cuenta (las exigen Play y App Store) | Publicar el texto final en una web del operador y cargar las URLs en las consolas | Consolas |
| B8 | Formularios Data Safety (Play) y App Privacy (Apple) | Cargar con el borrador de `DATA_INVENTORY.md` §6, revisado | Consolas |
| B9 | iOS sin `PrivacyInfo.xcprivacy`, sin `PERMISSION_CAMERA=1` en el Podfile y textos de permisos solo en español | Pasos en `docs/ar_engine/IOS.md` (necesita una Mac) | `ios/` |
| B11 | DNI en el registro (dato personal) | Revisar con un abogado: base legal, finalidad, plazo y texto de la política. En el VPS: `DNI_PEPPER` generado una vez y guardado fuera del servidor (si cambia, los DNI registrados dejan de coincidir). El control de edad por cámara no se usa (`docs/ar_engine/AGE_GUARD.md`) | `LEGAL_MATRIX.md` H21, `docs/ar_engine/DEPLOY_DONWEB.md` §6 |
| B12 | IA (Claude) sin servidor en producción | Desplegar `server/` en DonWeb con HTTPS (`docs/ar_engine/DEPLOY_DONWEB.md`, kit en `deploy/`), `ANTHROPIC_API_KEY` y `ADMIN_API_TOKEN` solo en el `.env` del servidor, backups bajados fuera del VPS, y compilar con `--dart-define=AI_SERVER_URL=https://…` | `server/` |
| B13 | El servidor de IA confía en el id de cuenta que manda la app: quien conozca un id ajeno podría usar su cupo | Sumar Play Integrity / App Attest (o cuentas en el servidor) antes de publicar | `server/`, app |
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
- **Google Fonts**: empaquetar Playfair Display e Inter (SIL OFL 1.1) en `assets/google_fonts/` y poner `GoogleFonts.config.allowRuntimeFetching = false` en `main.dart` para no llamar a Google; suma tamaño al APK (medir en el E20).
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
