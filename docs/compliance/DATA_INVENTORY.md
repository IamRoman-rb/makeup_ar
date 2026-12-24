# Inventario de datos y proveedores

**Fecha:** 2026-11-02 · **Rama:** `feat/privacy-release-prep` · **Alcance:** código de este repo (app Flutter, plugin `packages/makeup_engine`, configuración Android/iOS). No incluye la consola de RevenueCat, las tiendas ni servidores (no hay).

Documento técnico, no asesoramiento legal. Describe lo que hace el código hoy; si cambia el código, hay que actualizarlo (y la política en `assets/legal/`).

## 1. Arquitectura real

- **Servidor propio** (`server/`): la guía con IA (Claude, Anthropic) y el catálogo de filtros. Los filtros se crean en el servidor (`docs/ar_engine/CATALOG_API.md`); el catálogo es público y no tiene datos de personas. Recibe texto y números, nunca imágenes, y no guarda los textos: solo el id de cuenta y contadores por semana y día (`server/data/quota.sqlite`). Ver `docs/ar_engine/AI_SERVER.md`.
- La app **no usa Firebase** (desde `24a3ac2`). El resto vive en una base SQLite local (`lib/shared/data/local_db/`, drift) dentro del almacenamiento privado de la app. `functions/`, `firestore.rules` y `firestore-tests/` son referencia para un servidor futuro: no se despliegan ni se llaman.
- Motor AR nativo propio (`packages/makeup_engine`, C++/OpenGL ES + LiteRT). Los modelos (`face_detector.tflite`, `face_landmarks_detector.tflite`) van dentro del APK; **el plugin no tiene código de red** (verificado: sin `INTERNET` propio, sin sockets/HTTP en `android/src` ni `ios/Classes`). LiteRT no descarga modelos: se quitaron los permisos de servicios en primer plano que declara para AI Packs (`packages/makeup_engine/android/src/main/AndroidManifest.xml`).
- No hay SDKs de analítica, publicidad, crash reporting ni atribución.

## 2. Flujo de cada dato

| Dato | Origen | Dónde se procesa / guarda | Sale del teléfono | Retención | Borrado | Código |
|---|---|---|---|---|---|---|
| Imagen de cámara en vivo | Cámara frontal (Camera2 / AVCapture) | GPU → tracker (landmarks) → compositor → textura. Nada se escribe a disco. Con la cámara activa la pantalla no se puede capturar ni grabar (Android: `FLAG_SECURE`; iOS: no se puede bloquear; desde 2026-12-24 la cámara queda a la vista al grabar, para el video de App Review; `--dart-define=HIDE_CAMERA_ON_CAPTURE=true` la vuelve a tapar mientras se graba o se duplica) | No | Solo el frame en curso (memoria) | Automático | `EngineSession.kt`, `EngineSession.swift`, `test_filter_view.dart` |
| ~~DNI~~ | **No se pide desde 2026-12-17** (dato excesivo, Ley 25.326 art. 4). La base v6 borra el que hubiera (`users.dni` queda siempre nulo); el servidor de la web tiene que borrar sus huellas HMAC | — | No | — | — | `app_database.dart` (v6) |
| Landmarks / medidas de la Guía | Tracker | Memoria, durante la sesión de la Guía | No | Sesión | Automático | `lib/features/coach/` |
| Foto de referencia / de producto (solo el arnés del tracker, `main_tracker.dart`; la app ya no tiene Studio) | Galería (`image_picker`) | Bytes en memoria → motor → números (colores Oklab, coberturas). La copia temporal del selector se borra al leerla | No | Ninguna (solo la receta resultante) | `discardPickedFile` | `engine_image_analyzer.dart`, `lib/shared/data/picked_files.dart` |
| Bloqueo de la app (huella, cara, patrón, PIN) | Diálogo del sistema (`local_auth`: BiometricPrompt / LocalAuthentication) | **Nada**: la app nunca recibe la huella, la cara ni el código; el sistema solo devuelve sí o no. Se guarda solo si el bloqueo está prendido (`app_lock.json`, un booleano) | No | Mientras esté instalada | Configuración de la cuenta → interruptor | `lib/features/app_lock/` |
| Foto de perfil | Galería (`image_picker`, máx. 1024 px) | Se re-codifica a PNG de máx. 512 px **sin metadatos** (EXIF/GPS) en `documents/profile_photos/<uid>-<ms>.png`. El temporal del selector se borra | No (salvo copia de seguridad del sistema, §4) | Mientras exista la cuenta | "Quitar foto", cambio de foto o borrado de cuenta (`deleteAllFor`) | `profile_photo_store.dart` |
| Email, nombre, fecha de nacimiento | Registro / Editar perfil | Tabla `users` | No | Mientras exista la cuenta | Borrado de cuenta (fila borrada de verdad) | `drift_auth_repository.dart` |
| Edad | Calculada de la fecha de nacimiento | Columna `users.age` (ya no se pide aparte) | No | Ídem | Ídem | `AgePolicy` |
| Contraseña | Registro / cambio | Hash PBKDF2-HMAC-SHA256 + sal + iteraciones; nunca en claro | No | Ídem | Ídem | `password_hasher.dart` |
| Tipo de piel, gustos | Registro / Editar perfil | `users` | Sí, a nuestro servidor (perfil de la cuenta) | Ídem | Ídem | — |
| Tono de piel (opcional, **dato sensible**: puede revelar el origen étnico, Ley 25.326 art. 2) | Registro / Editar perfil, sin valor preseleccionado; tocarlo de nuevo lo quita | `users.skin_tone` (`''` = sin elegir) | **No**: ni al servidor ni a la IA (2026-12-17) | Mientras exista la cuenta | Editar perfil o borrar la cuenta | `server_auth_api.dart`, `mirrorServerAccount` |
| Looks guardados, Mis looks (los de IA ya creados; la app ya no crea nuevos) | Uso | `saved_looks`, `ai_looks` | No | Ídem | Cascada al borrar la cuenta | `tables.dart` |
| Borradores y looks publicados del Studio (datos viejos: la app ya no tiene Studio) | Admin interno | `look_drafts`, `looks.created_by` | No | Ídem | Borradores: borrados; looks publicados: quedan sin autor | `deleteAccount` |
| Pregunta a la guía con IA (texto, hasta 500 caracteres) + look + medidas de la guía (palabras y números, sin imágenes) + historial de la conversación | Texto o voz (pasada a texto en el teléfono) | Nuestro servidor → Anthropic (Claude) | **Sí** (servidor propio, Anthropic en EE.UU.: transferencia internacional con consentimiento expreso aparte, 2026-12-17) | Servidor: no se guarda. Teléfono: solo mientras está abierta la guía | Al salir de la guía | `coach_ask_sheet.dart`, `server_coach_assistant.dart` |
| Voz (preguntas a la guía) | Micrófono, con permiso pedido al tocarlo | Reconocedor de voz del sistema (`SpeechRecognizer`, `EXTRA_PREFER_OFFLINE`): según el teléfono, en el teléfono o en servidores de Google. A la app solo vuelve el texto | El audio, según el reconocedor del sistema; la app no lo graba ni lo envía | Ninguna en la app | — | `CoachListener.kt` |
| Contadores de uso de la IA | Servidor | Servidor de la web (`quota_usage`): id de cuenta, semana/día y cantidad | Vive en el servidor | **30 días** (limpieza automática cada 10 min, desde 2026-12-10) | Automático, y al borrar la cuenta | `web_ar_make_up/server/src/repositories/QuotaRepository.ts` |
| Aceptación de términos y privacidad (prueba del consentimiento) | Registro (casilla) y aviso "Leí y acepto" cuando cambia la versión | Servidor de la web (`consents`): id de cuenta, documento, versión (`LEGAL_POLICY_VERSION`), app o web, fecha y hora. Historial: nunca se edita | Vive en el servidor | Mientras exista la cuenta | Al borrar la cuenta; sale en la exportación de datos | `lib/features/legal/`, `docs/ar_engine/AI_SERVER.md` §Aceptación |
| Consentimiento de Guíame (transferencia a Anthropic, EE.UU.) | Diálogo la primera vez que se pregunta a la guía; interruptor en Privacidad y datos | Servidor de la web (a implementar: `/v1/account/consents/ai`): id de cuenta, versión, dado o retirado, fecha | Vive en el servidor | Mientras exista la cuenta | Con la cuenta | `ai_transfer_consent*.dart` |
| Registros técnicos del servidor | Servidor (journald, nginx) | VPS de DonWeb (Argentina) | — | 30 días (journald, `setup_vps.sh`); nginx rota cada 14 días | Automático | `web_ar_make_up/deploy/` |
| Id de cuenta (UUID v4) | Generado | `users.id`; se manda a nuestro servidor | **Sí** (servidor propio) | Según el servidor | Al borrar la cuenta | `app_services.dart` |
| Cuenta en el servidor (desde 2026-12-10, con `AI_SERVER_URL`): email, nombre, fecha de nacimiento, perfil (tipo de piel, gustos; sin tono de piel ni DNI desde 2026-12-17), hash de la contraseña | Registro / migración | Servidor de la web; copia local en `users` (sin contraseña) | **Sí** (servidor propio) | Mientras exista la cuenta | `DELETE /v1/account` (pide la contraseña) | `server_auth_repository.dart` |
| Tokens de sesión (access 1 h, refresh 30 días) | Servidor | `flutter_secure_storage` (Keystore / Keychain), nunca la base | Viajan solo a nuestro servidor (HTTPS) | Hasta cerrar sesión o vencer | Al cerrar sesión o borrar la cuenta | `secure_session_token_store.dart` |
| Estado VIP | Servidor (el VIP se contrata fuera de la app; desde 2026-12-10 la app no vende ni cobra) | `users.premium_until` (caché local) | Lo informa el servidor; la app no manda datos de pago | Según el servidor | Fila local al borrar la cuenta | `app_services.dart` (`refreshVip`) |
| IP y datos técnicos | — | — | Sí: hosts de portadas del catálogo cargadas por URL, servidor propio | Según cada tercero | — | `google_fonts`, `look_cover.dart`, `step_by_step_screen.dart` |
| Logs | `debugPrint` | Logcat/consola **solo en debug y profile** (en release se silencian, `main.dart`); los mensajes de error ya no incluyen el detalle de la excepción | No | — | — | `main.dart` |

**Identificación de personas:** el análisis facial ubica 478 puntos y mide colores para dibujar maquillaje. No genera plantillas biométricas, no compara caras entre sí ni contra una base, y no guarda nada. No se trata, en términos técnicos, de identificación biométrica. Si el tratamiento debe calificarse jurídicamente como "dato biométrico" o "sensible" (Ley 25.326 art. 2) lo decide un abogado; el inventario da la evidencia técnica.

## 3. Permisos

| Plataforma | Permiso | Uso | Cuándo se pide |
|---|---|---|---|
| Android | `CAMERA` | Maquillaje en vivo y Guía | Al abrir la cámara, con explicación previa (`camera_permission_gate.dart`); si se niega no se insiste en la sesión y se ofrece "Permitir cámara"/"Abrir ajustes" |
| Android | `INTERNET` y los que agreguen los plugins (sin `BILLING` desde que salió `purchases_flutter`) | Servidor, fuentes, imágenes del catálogo | Instalación (no son runtime) |
| Android | `USE_BIOMETRIC` | Bloqueo de la app con el bloqueo del teléfono | Instalación (no es runtime) |
| Android | `RECORD_AUDIO` | Preguntar por voz a la guía con IA (solo el texto sale del teléfono) | Al tocar el micrófono, con explicación previa (`coach_ask_sheet.dart`); si se niega, se escribe |
| Android | Fotos | `image_picker_android 0.8.13+19` abre el selector de documentos del sistema (`useAndroidPhotoPicker` en false): no declara ni pide permiso de almacenamiento (verificado en su manifest) | — |
| iOS | `NSCameraUsageDescription` | Ídem cámara | El motor (`EngineSession.swift`) con el diálogo del sistema |
| iOS | `NSFaceIDUsageDescription` | Bloqueo de la app con Face ID | La primera vez que se pide el desbloqueo |
| iOS | `NSPhotoLibraryUsageDescription` | Foto de perfil | Selector del sistema |
| iOS | ~~`NSMicrophoneUsageDescription`~~ | Sin micrófono: en iOS la guía con IA es solo por texto por ahora | — |

## 4. Copias de seguridad del sistema

Android (Auto Backup, `allowBackup` por defecto) e iCloud pueden incluir la base y la foto de perfil en la copia del usuario, bajo su cuenta de Google o Apple. Se dejó activo porque sin servidor es la única forma de no perder la cuenta al cambiar de teléfono, y se declara en la política. **Decisión del operador** (checklist): mantenerlo, excluir la base (`dataExtractionRules`) o desactivarlo.

## 5. Proveedores

| Proveedor | Para qué | Datos | Configuración | Pendiente |
|---|---|---|---|---|
| Anthropic, PBC | IA (Claude, modelo `claude-opus-5-5`) para la guía, llamada solo desde nuestro servidor | Texto de la pregunta, look y medidas de la guía (sin imágenes, sin email ni nombre) | Key `ANTHROPIC_API_KEY` solo en `server/.env` | DPA/términos comerciales, retención de Anthropic, transferencia internacional (art. 12 Ley 25.326) |
| Hosting del servidor de IA (DonWeb, a contratar) | Corre `server/` | Id de cuenta, contadores, texto en tránsito | Cloud Server con HTTPS (`AI_SERVER.md`) | Contrato y ubicación; plazo de borrado de contadores |
| Google Play Billing / App Store | Cobro | Los que trate cada tienda | Consola de cada tienda | Formularios de Data Safety / App Privacy (§6) |
| ~~Google Fonts~~ | Tipografías Playfair Display e Inter (OFL) | Nada: desde 2026-12-15 van empaquetadas (`assets/google_fonts/`, +1,8 MB sin comprimir) y `allowRuntimeFetching = false` | `google_fonts` sin red | Resuelto |
| Hosts de imágenes del catálogo | Contenido de looks cargado por el admin | IP | URLs en la tabla `looks` | Las portadas de los filtros van dentro de la app (`assets/covers/`), sin red; si se agregan URLs, alojar en infraestructura propia o declarada |

## 6. Para los formularios de las tiendas (borrador, a validar)

- **Google Play – Data Safety:** datos "recopilados" (enviados fuera del teléfono): identificador de la cuenta (servidor propio). Sin historial de compras: la app no vende. Datos de la cuenta, fotos y cara: procesados solo en el teléfono (Google no los considera "recopilados" si no salen del dispositivo). Cifrado en tránsito: sí (HTTPS). Borrado: in-app (pendiente la URL pública de solicitud de borrado, que Play exige).
- **Apple – App Privacy** (igual que `ios/Runner/PrivacyInfo.xcprivacy`, 2026-12-15): vinculados al usuario, solo para funcionalidad de la app, sin tracking: "Contact Info" (email y nombre), "Identifiers" (User ID), "Purchases" (el VIP que informa el servidor), "User Content › Other" (preguntas a la guía con IA) y "Other Data" (DNI, fecha de nacimiento, tipo y tono de piel). Revisar con el abogado antes de cargar el formulario.
- La URL pública de la política de privacidad la tiene que publicar el operador (las tiendas no aceptan un texto solo dentro de la app).
