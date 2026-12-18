# Matriz legal-técnica y hallazgos

**Fecha:** 2026-11-02 · **Rama:** `feat/privacy-release-prep`

Contrasta el código con normas argentinas y políticas de las tiendas. **No es asesoramiento legal ni una declaración de cumplimiento**: identifica controles técnicos y deja marcado lo que tiene que interpretar un abogado argentino (`[REVISAR]` en los textos de `assets/legal/`).

## 1. Marco

### Obligatorio (según el caso)

| Norma | Qué toca en esta app | Control técnico | Estado |
|---|---|---|---|
| Ley 25.326 y Decreto 1558/2001 (datos personales) | Cuentas locales, perfil, foto | Información al titular (art. 6): política in-app + aceptación en el registro. Minimización (art. 4): sin campo "Edad" duplicado, foto achicada sin EXIF. Acceso (art. 14): "Copiar mis datos". Rectificación (art. 16): Editar perfil, Quitar foto. Supresión (art. 16): borrado completo. Seguridad (art. 9): hash de contraseñas, almacenamiento privado, logs silenciados en release | Implementado en código; textos en **borrador** |
| Ley 25.326 art. 2 (datos sensibles) | Tono de piel (¿origen étnico?) | Campo opcional y editable; se declara en la política con `[REVISAR]` | **Decisión legal** |
| Ley 25.326 art. 21 / normativa AAIP (registro de bases) | Base de usuarios | Leyenda de la AAIP incluida en la política, marcada `[REVISAR]` | **Pendiente del operador** (¿inscripción? la base está en los teléfonos, no en el operador: lo define el abogado) |
| Código Civil y Comercial arts. 52–53 (imagen) | Cámara, fotos de referencia | Nada se graba ni se comparte; aviso de usar fotos propias o con permiso (Studio, términos) | Implementado |
| CCyC art. 26 y Ley 26.061 (menores) | Registro abierto a cualquier edad | `LEGAL_MINIMUM_AGE` aplicado en el registro; sin valor no bloquea | **Bloqueo**: el operador define la edad con un abogado |
| Ley 25.326 arts. 2, 5 y 7 (dato biométrico); RGPD art. 9 si hay usuarios en la UE | Control de edad por cámara (`docs/ar_engine/AGE_GUARD.md`) | **No se usa desde 2026-12-09** (bloqueaba a 1 de cada 3 adultos): se sacó del registro y de la cámara; la edad sale de la fecha de nacimiento. El dominio y el plugin quedan apagados | Si se retoma, volver a esta fila (consentimiento, sin apelación con documento, sesgo por grupo) |
| Ley 24.240 art. 4 (información) y art. 10 | VIP | Desde 2026-12-10 la app no vende el VIP (se contrata fuera de la app): no hay paywall ni precios. La información de la contratación la da el canal donde se contrata | Fuera de la app |
| Ley 24.240 art. 34; Res. SCI 424/2020 (botón de arrepentimiento); Res. SC 316/2018 (botón de baja) | Contratación del VIP | La app no vende: aplican en el canal de contratación | Fuera de la app |
| Ley 24.240 art. 37 (cláusulas abusivas) | Términos | Sin cláusulas de exoneración redactadas; sección marcada `[REVISAR]` | **Pendiente legal** |
| DNU 274/2019 (lealtad comercial, publicidad) | Promesa del VIP | Desde 2026-12-10 los tutoriales no tienen video: el VIP promete solo la guía con IA (términos en 4 idiomas), que sí funciona con el servidor | Resuelto en el texto; la guía necesita el servidor desplegado (H3) |
| Ley 11.723 y licencias | Modelos MediaPipe, fuentes, ícono, contenido | Apache 2.0 de MediaPipe visible en "Licencias de terceros"; inventario en `THIRD_PARTY_LICENSES.md` | Parcial: ícono y contenido sin origen documentado |
| Requisitos tributarios/comerciales | Cobro | Lo cobra la tienda; datos fiscales del operador no están en el repo | **Operador** |

### Políticas de las tiendas (requisitos técnicos)

| Política | Control | Estado |
|---|---|---|
| Google Play: permisos mínimos y en contexto | Sin `RECORD_AUDIO`; cámara pedida al usarla con explicación | Implementado |
| Google Play: borrado de cuenta in-app y por web | In-app sí. **La URL web de solicitud de borrado la exige Play** | In-app implementado; URL **pendiente del operador** |
| Google Play: Data Safety | Borrador en `DATA_INVENTORY.md` §6 | Pendiente de cargar en la consola |
| Google Play: target API, firma, applicationId | Release exige `android/key.properties` y bloquea `com.example.*` | Corte implementado; **ID y keystore del operador** |
| Apple 5.1.1(v): borrado de cuenta in-app | Implementado | — |
| Apple 3.1.2 / 3.1.3 y Google Play (pagos): la app no vende contenido digital ni lleva a pagar fuera (anti-steering) | Sin paywall, sin precios ni enlaces de compra; solo reconoce el VIP | **Revisar las políticas vigentes antes de publicar** |
| Apple 5.1.1 / privacy manifest (`PrivacyInfo.xcprivacy`) | No existe (hace falta Xcode) | **Pendiente** (`IOS.md`) |
| Apple 2.1: completitud | VIP sin contenido | **Bloqueo** (H3) |

### Voluntario (no son requisito de publicación; no se encontró obligación contractual ni normativa)

| Marco | Uso sugerido |
|---|---|
| ISO/IEC 27001 / 27017 / 27018 | Referencia para cuando haya servidor (hoy no hay infraestructura cloud propia) |
| ISO/IEC 27701 / 29100 | Principios de privacidad usados como guía: minimización, limitación de finalidad, transparencia |
| ISO/IEC 25010 | Calidad: los tests (307) y `flutter analyze` sin warnings cubren mantenibilidad/fiabilidad básicas |
| ISO/IEC 40500 (WCAG 2.0) | Referencia de accesibilidad: semántica de botones, contraste, escalado de texto en pantallas nuevas |

## 2. Hallazgos

Severidad: Alta = impide publicar o expone a usuarios; Media = incumplimiento probable de política o norma; Baja = mejora.

| # | Sev. | Hallazgo | Evidencia | Estado | Cambio |
|---|---|---|---|---|---|
| H1 | Alta | La primera cuenta de cada teléfono era admin → Studio, editor y videos VIP gratis para cualquiera | `drift_auth_repository.dart` (`isFirst`), `app_user.dart` (`canSeePremiumAt`) | **Corregido** | `LocalAdminPolicy`: admin local solo en debug/profile o `--dart-define=LOCAL_ADMIN=true`; se aplica al crear y al leer (una base de un build interno no da privilegios en uno de tienda). Tests en `drift_auth_repository_test.dart` |
| H2 | Alta | Paywall sin período, renovación, oferta ni cómo cancelar | `vip_paywall_screen.dart` | **Ya no aplica** | Desde 2026-12-10 no hay paywall: el VIP se contrata fuera de la app |
| H3 | Alta | VIP no desbloquea nada en una instalación nueva | `catalog_seed.dart` sin `video_url` | **Parcial** | Sin videos (2026-12-10): el VIP es la guía con IA. Sigue bloqueando si se publica sin el servidor (`AI_SERVER_URL`) desplegado |
| H4 | Alta | Sin política, términos ni aceptación | — | **Parcial** | Textos finales en 4 idiomas (2026-12-17), revisados con Claude contra la ley argentina vigente (no hay abogado): sin `[REVISAR]`. Casillas separadas y sin marcar para términos y política; consentimiento aparte para Guíame. Datos del responsable en `env/legal.json` (`privacidad@glamur.site` funciona). Falta: lo del servidor de la web (consentimiento de IA, botones de arrepentimiento y baja, aviso por email), inscripción en la AAIP, DPA de Anthropic y después `LEGAL_REVIEWED=true` |
| H5 | Media | Borrado incompleto (borradores, `created_by`, fotos viejas) y errores confusos | `deleteAccount`, `account_settings_screen.dart` | **Corregido** | Transacción + `AccountDeletion` (fotos), mensajes por resultado. RevenueCat ya no se usa |
| H6 | Media | Foto de perfil con EXIF/GPS y a resolución completa; temporales del selector; sin "Quitar foto" | `profile_photo_store.dart` (copiaba el archivo) | **Corregido** | Re-codificación PNG ≤ 512 px, `discardPickedFile`, "Quitar foto", `ResizeImage` en avatares. Tests en `profile_photo_store_test.dart` |
| H7 | Media | Android: el motor nunca pedía el permiso de cámara (fallaba y caía al respaldo; la Guía quedaba "no disponible") | `EngineSession.kt` (SecurityException) | **Corregido** | `camera_permission_gate.dart` integrado en `TestFilterView`. Tests en `camera_permission_gate_test.dart`. **Probar en el E20** |
| H8 | Media | Permisos de micrófono sin uso; falta descripción de fotos en iOS | `AndroidManifest.xml`, `Info.plist` | **Corregido** | — |
| H9 | Media | Release firmado con la key de debug; `com.example.*` | `build.gradle.kts` | **Parcial** | Firma desde `key.properties` y corte de `bundleRelease`/`assembleRelease` (probado con `--dry-run`). ID definitivo: operador |
| H10 | Media | Interruptores de notificaciones y boletín que no hacían nada | `account_settings_screen.dart` | **Corregido** | Sección quitada y claves borradas de los ARB |
| H11 | Media | `functions/.env.local` sin trackear y sin ignorar (no se leyó su contenido); `android/app/google-services.json` (API key de Firebase, desde `51ccdd7`) versionado aunque Firebase ya no se usa | `git status`, `git log` | **Parcial** | `.gitignore` cubre `functions/.env*`. El resto, en el checklist (no se tocaron archivos protegidos) |
| H12 | Baja | `debugPrint` con detalles de excepciones en release | varios | **Corregido** | Silenciado en release; mensajes con `runtimeType` y sin `$e` en pantalla en los flujos tocados |
| H13 | Baja | "Edad" libre además de la fecha; sin edad mínima | `signup_screen.dart` | **Parcial** | Campo quitado, edad calculada, `AgePolicy`. Valor de la edad: operador |
| H14 | Baja | Google Fonts en runtime | `google_fonts` | **Resuelto (2026-12-15)** | Fuentes empaquetadas (`assets/google_fonts/`), sin pedidos a Google; se sacó la mención de la política |
| H15 | Baja | Dependencia sin uso (`no_screenshot`); `flutter_launcher_icons` en dependencias | `pubspec.yaml` | **Corregido** | — |
| H16 | Baja | Accesibilidad: contraste, etiquetas, áreas táctiles y letra grande | pantallas de auth, catálogo y perfil | **Corregido en lo automatizable** | `test/a11y/accessibility_test.dart` (20 pantallas, es/en) y `ACCESSIBILITY.md`. Recorrido con TalkBack en el E20 (y VoiceOver): pendiente |
| H17 | Info | `firestore.rules` y functions | AUDIT.md §5 | Sin cambios | No se usan; CLAUDE.md exige confirmación para tocarlas |
| H18 | Info | Copia de seguridad del sistema | `AndroidManifest.xml` | Decisión del operador | Declarado en la política |
| H19 | Info | iOS sin privacy manifest ni Podfile | `ios/` | Pendiente (Mac) | `IOS.md` |
| H20 | Media | IA con Claude (guía; desde 2026-12-09 la app ya no crea looks): texto del usuario sale a nuestro servidor y a Anthropic; micrófono para preguntas por voz | `server/`, `coach_ask_sheet.dart`, `CoachListener.kt` | **Parcial** | Sin imágenes, logs sin texto, contadores mínimos, permiso del micrófono con explicación previa y solo texto enviado; política actualizada en 4 idiomas con `[REVISAR]` (Anthropic como encargado, transferencia internacional, hosting). Pendiente: revisión legal, plazo de borrado de contadores, Play Integrity (`RELEASE_CHECKLIST.md` B12–B14) |
| H21 | Media | DNI en el registro: dato personal en el teléfono (base cifrada) y huella HMAC en el servidor para que no se repita | `dni.dart` (borrado), `server/src/identity.ts` | **Corregido (2026-12-17)** | Se dejó de pedir: dato excesivo para su fin (Ley 25.326, art. 4). Base v6 borra el DNI local; falta que la web borre las huellas y `DNI_PEPPER` |
| H22 | Media | Tono de piel (puede revelar el origen étnico: dato sensible, art. 2) preseleccionado en "Clara", guardado en el servidor | `signup_screen.dart`, `server_auth_api.dart` | **Corregido (2026-12-17)** | Opcional, sin valor por defecto, solo en el teléfono: no va al servidor ni a la IA (art. 7 inc. 3) |
| H23 | Media | Transferencia internacional a Anthropic (EE.UU., sin nivel adecuado) sin consentimiento específico | `coach_screen.dart` | **Corregido en la app (2026-12-17)** | Consentimiento expreso aparte la primera vez que se usa Guíame, revocable en Privacidad y datos (art. 12). Falta el lado del servidor (`/v1/account/consents/ai`, `403 consent_required`) |
