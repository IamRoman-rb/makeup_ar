# Base local SQLite (sin Firebase)

Desde noviembre de 2026 la app no usa Firebase: cuentas, catálogo, guardados, borradores del Studio y "Mis looks" viven en una base SQLite en el teléfono (drift). Más adelante se sincroniza con un servidor propio; este documento deja el diseño listo para eso.

## Qué cambió

| Antes (Firebase) | Ahora (local) |
|---|---|
| Firebase Auth (email y contraseña) | `users` + `sessions`, contraseña con PBKDF2-HMAC-SHA256 (`PasswordHasher`) |
| Firestore `users/{uid}` | fila de `users` |
| `users/{uid}.saved_looks[]` | tabla `saved_looks` (`user_id`, `look_id`) |
| Firestore `looks` + `looks/{id}/premium/content` | tabla `looks` (`video_url` sin uso desde 2026-12-10) |
| Firestore `look_drafts` | tabla `look_drafts` |
| `users/{uid}/ai_looks` + callables `saveAiLook`/`deleteAiLook` | tabla `ai_looks` (`DriftAiLookRepository` valida y pone el tope) |
| Storage `profile_pictures/` | archivo en la carpeta de documentos de la app (`ProfilePhotoStore`) |
| Callable `generateRecipe` (LLM) | `LocalRecipeGenerator`: sin IA, el preset más parecido (`PromptFallback`) |
| `is_admin` puesto desde la consola | la primera cuenta creada en el dispositivo es admin, **solo en debug/profile o con `--dart-define=LOCAL_ADMIN=true`** (`LocalAdminPolicy`); en un build de tienda nadie es admin |
| Webhook de RevenueCat → `premium_until` | desde 2026-12-10 el VIP se paga fuera de la app y lo informa el servidor (`AppServices.refreshVip`); se guarda en `users.premium_until`. RevenueCat ya no se usa |
| App Check | no aplica (no hay backend) |

`functions/`, `firestore.rules`, `firestore-tests/` y `firebase.json` siguen en el repo como referencia para el servidor: la validación del esquema, la cuota, los prompts del LLM y el webhook de RevenueCat se portan de ahí.

## Código

- Base: `lib/shared/data/local_db/` (`tables.dart`, `app_database.dart` y el generado `app_database.g.dart`).
- Repositorios: `lib/features/<feature>/data/drift_*_repository.dart`, detrás de las interfaces del dominio (`IAuthRepository`, `ICatalogRepository`, `ISavedLooksRepository`, `ILookRepository`, `IAiLookRepository`). Las pantallas no tocan la base.
- Composición: `lib/app_services.dart` abre la base en el splash (`AppDatabase.open`, isolate de fondo con `drift_flutter`) y entrega los repositorios.
- Siembra: una base nueva se llena con un look por preset (`CatalogSeed`, ids `preset-<id>`).
- Regenerar después de tocar las tablas: `dart run build_runner build`.

## Esquema

Fechas en ms desde epoch. JSON guardado como texto y validado al leer (recetas con `RecipeValidator` y `minEngine`).

- `users`: email único en minúsculas, `password_hash`/`password_salt`/`password_iterations`, perfil (nombre, fecha de nacimiento `yyyy-MM-dd`, edad, tipo y tono de piel, gustos en JSON, `photo_path`), `dni` (solo dígitos; índice único `users_dni`; nulo en cuentas de antes de la v2), `is_admin`, `premium_until`.

Versiones del esquema: **v1** el inicial; **v2** (2026-12-09) suma `users.dni` y el índice único (`onUpgrade`, con test en `test/shared/data/local_db/migration_v2_test.dart`); **v3** (2026-12-10) solo cambia datos: los 11 filtros por ocasión (Día, Noche de fiesta, Cóctel, Gótico) reemplazan a los 6 presets viejos. `CatalogSeed.syncPresets` (lo recibe `AppDatabase` como `presetSync`, porque la base no conoce el catálogo) borra los `preset-*` que ya no existen y los guardados que los apuntaban, e inserta los que faltan; no toca los looks de admins ni "Mis looks". Es idempotente: si los presets vuelven a cambiar, alcanza con subir la versión y llamarla de nuevo. Test en `migration_v3_test.dart`. **v4** (2026-12-10), también solo datos: los presets traen su paso a paso en 4 idiomas (`PresetTutorials`) y su portada empaquetada (`asset:covers/<id>.webp`); `syncPresets` pasó a reescribir los `preset-*` que ya existen (son contenido de la app; `createdAt` y los guardados quedan). Test en `migration_v4_test.dart`. Desde v4, `looks.steps` guarda `title`/`description` como objeto por idioma (`{"es":…,"en":…}`) y `colors` opcional; el formato viejo (texto suelto) se lee como español. `looks.video_url` quedó sin uso (los tutoriales ya no tienen video); no se borró para no cambiar el esquema. **v5** (2026-12-10): catálogo del servidor. `looks` suma `remote_version`, `vip_only` y `name_i18n`, y hay una tabla nueva `sync_state(key, value)` (`catalog_version`). Va antes que `presetSync` en `onUpgrade`, porque ese select lee todas las columnas de `looks`. Test en `migration_v5_test.dart`; diseño en `CATALOG_API.md` §7. **v6** (2026-12-17), solo datos: la app deja de pedir el DNI (Ley 25.326, art. 4) y `UPDATE users SET dni = NULL` borra el que hubiera; la columna y el índice `users_dni` quedan sin uso para no rehacer la tabla. Además `users.skin_tone` pasó a ser opcional (`''` = sin elegir, default nuevo) y no se sincroniza con el servidor. Test en `migration_v6_test.dart`. **v7** (2026-12-27), solo datos: vuelve a correr `syncPresets` (los 6 filtros de solo delineado y "Azul hielo" no llegaban a las bases que ya existían, porque no se había subido la versión; desde v7 los pasos traen `parts`, las zonas que dibuja la ilustración del paso). Test en `migration_v7_test.dart`. **v8** (2026-12-27), solo datos: "Gótico vampiro" con menos brillo en los labios (0,3) y la V externa y el párpado inferior más suaves (plan de calidad 1.1). Test en `migration_v8_test.dart`.
- `sessions`: una sola fila (`slot = 'current'`) con `user_id`. La clave es texto a propósito: una `INTEGER PRIMARY KEY` sin valor toma un rowid nuevo y habría varias sesiones.
- `looks`: nombre, categoría (la ocasión `Day`/`Night`/`Cocktail`/`Gothic`; `Lips`/`Eyes`/`Complexion` en looks viejos), portada, `steps` (JSON), `sort_order`, `recipe`/`recipe_schema`/`min_engine`/`source`, `video_url`, `created_by`.
- `look_drafts`: los campos de `StudioLook.toMap()`.
- `saved_looks`: clave (`user_id`, `look_id`).
- `ai_looks`: `user_id`, `recipe`, `source` (`prompt`/`remix`).

`PRAGMA foreign_keys = ON` en cada apertura: borrar un usuario borra en cascada su sesión, sus guardados y sus looks.

## Preparado para sincronizar

Todas las tablas menos `sessions` tienen:

- `updated_at`: para last-write-wins por fila.
- `deleted_at`: lápida. Borrar un look, un borrador, un guardado o un look de IA no borra la fila: la marca, para poder subir el borrado. La UI filtra `deleted_at IS NULL`.
- `dirty`: cambiado localmente y sin subir (outbox). Lo sembrado arranca en `false`.

Los ids son UUID v4 (`newId()`), así no chocan con los de otros dispositivos. La excepción es `users`: borrar la cuenta borra la fila de verdad (datos personales); cuando haya servidor, borrar la cuenta también será una llamada a la API.

Borrar la cuenta (`AccountDeletion`, `docs/compliance/DATA_INVENTORY.md`): en una transacción se borran la fila de `users` (en cascada sesión, `saved_looks` y `ai_looks`) y los `look_drafts` del usuario (de verdad, sin lápida), y los `looks` que publicó quedan con `created_by = NULL` (`dirty`). Después se borran todas sus fotos (`ProfilePhotoStore.deleteAllFor`). Con cuentas en el servidor, antes se borra allá (`DELETE /v1/account`, pide la contraseña).

Plan para el servidor:

1. **Hecho (2026-12-10):** auth en el servidor de la web con tokens; las cuentas locales se migran al iniciar sesión, con el mismo id (`AI_SERVER.md` §Cuentas y tokens).
2. Subida: filas con `dirty = true`, en orden de `updated_at`; al confirmar, `dirty = false`.
3. Bajada: cambios con `updated_at` mayor al último sincronizado; gana el `updated_at` más nuevo.
4. **Hecho a medias (2026-12-10):** `premium_until` lo informa el servidor (`GET /v1/account`). `is_admin` sigue siendo local (`LocalAdminPolicy`). Los pasos 2 y 3 son la fase C (`/v1/sync`).
5. **Hecho para la IA (2026-12-03):** `server/` con Claude, ver `AI_SERVER.md`. Lo que sigue es el plan original. La IA del Studio llama al servidor. **La key del LLM vive en el servidor, nunca en la app** (CLAUDE.md). La nueva implementación de `IRecipeGenerator` reemplaza a `LocalRecipeGenerator` en `AppServices` y vuelve a validar cada variante.

## Cifrado (2026-12-09)

La base entera está cifrada en el teléfono, página por página.

- **Motor:** SQLite3MultipleCiphers (licencia MIT; ChaCha20-Poly1305 por defecto). Es el mismo `package:sqlite3` que usa drift, compilado con cifrado por `hooks: user_defines: sqlite3: source: sqlite3mc` en `pubspec.yaml`. No hay paquetes nuevos (`sqlite3` pasó a dependencia directa solo por el tipo de la apertura). Los tests de host usan el mismo binario.
- **Apertura** (`DatabaseCipher`, `lib/shared/data/local_db/database_cipher.dart`): corre en el isolate de la base. Archivo nuevo o en claro → `PRAGMA rekey` (lo cifra en el lugar); cifrado → `PRAGMA key` y una lectura de prueba. Sin el binario con cifrado no abre (falla en voz alta, no queda en claro sin aviso).
- **Clave:** 32 bytes aleatorios por instalación, por el canal `makeup/db_key` (`database_key.dart`):
  - Android (`MainActivity.kt`): cifrados con AES-GCM por una clave del **Android Keystore** que no se puede exportar, en `noBackupFilesDir/db_key.bin`;
  - iOS (`AppDelegate.swift`): Keychain, `AfterFirstUnlockThisDeviceOnly` (sin compilar: no hay Mac; ver `IOS.md`).
- **Bases viejas:** al primer arranque con esta versión se cifran en el lugar (línea `STARTUP db_encrypt`).
- **Clave perdida** (reseteo de credenciales, base copiada de otro teléfono): la base que no abre se **renombra** (`makeup_ar.sqlite.unreadable-<ms>`, no se borra), se borra la clave y se arranca con una base nueva. Las cuentas viven solo en el teléfono, así que eso es empezar de cero.
- **Backups:** la base no entra en el backup de Android (`backup_rules.xml`, `data_extraction_rules.xml`): restaurada en otro teléfono no se podría abrir.

Qué protege: una copia del archivo fuera del teléfono (backup, extracción forense o con root sin la app corriendo). Qué **no** protege: a quien tenga el teléfono desbloqueado con la app abierta, ni a root con la app corriendo (puede leer la memoria).

Costo: la clave se pide una vez al abrir (decenas de ms en el Keystore) y el cifrado por página es barato. **Medir en el E20:** `STARTUP db` antes y después, con una base vieja (línea `db_encrypt`) y con una ya cifrada.

Cómo verificar en el teléfono que el archivo está cifrado: `adb exec-out run-as <applicationId> cat app_flutter/makeup_ar.sqlite > copia.sqlite` y `sqlite3 copia.sqlite .tables` tiene que fallar con `file is not a database`.

## Decisiones y límites

- **Seguridad de las cuentas locales:** no es seguridad real (la base está en el teléfono). El hash evita la contraseña en claro en la base o en un backup. `PasswordHasher.defaultIterations = 20000`: medir el login en el E20 y bajar si pasa de ~300 ms; las iteraciones se guardan por usuario y un login con iteraciones viejas rehace el hash.
- **Sin "olvidé mi contraseña":** sin servidor no hay mail. Hay "Cambiar contraseña" (pide la actual).
- **VIP:** se paga fuera de la app; el vencimiento lo informa el servidor. Se refresca al arrancar y después del login (`AppServices.refreshVip`), sin bloquear. Sin red queda el último valor guardado.
- **Admin:** la primera cuenta del dispositivo, solo en builds internos (`LocalAdminPolicy`: debug, profile o `LOCAL_ADMIN=true`). Ve el Studio, el editor del catálogo y los videos. En release la columna `is_admin` se ignora al leer: una base creada con un build interno no da privilegios en uno de tienda (antes, cualquier usuario de la tienda veía los videos VIP gratis).
- **Foto de perfil:** se re-codifica a PNG de 512 px como máximo, sin metadatos (`ProfilePhotoStore.sanitize`); el avatar se decodifica con `ResizeImage` (resuelve el pendiente de memoria de la revisión perf-auditor para el avatar).
- **Catálogo:** los looks y tutoriales que estaban en Firestore no se migraron; la base nueva arranca con los presets.

## Tests

- `test/shared/data/local_db/`: siembra, unicidad, cascada, sesión única.
- `test/features/*/data/drift_*_test.dart`: cada repositorio con `NativeDatabase.memory()`.
- Widget tests con la base: usar `test/helpers/memory_database.dart` (`closeStreamsSynchronously`; sin eso drift deja un Timer pendiente y `testWidgets` falla o se cuelga), y `tester.runAsync` para lo que corre en otro isolate (el hash).

## Revisión perf-auditor (2026-11-02)

**Corregido:**
- `setPremiumUntil` no escribe si el vencimiento no cambió (`refreshVip` corre en cada arranque: marcaba la fila `dirty` y redibujaba el catálogo).
- `AppServices.retry()` reabre la base de cero si la primera apertura falló.
- El tope de Mis looks cuenta con `COUNT` en lugar de traer las filas.

**Pendiente, a decidir con mediciones del E20** (con 5 presets son baratos; crecen con el catálogo):
- `watchLooks` decodifica JSON y valida la receta de todas las filas en el hilo de UI en cada cambio de cualquier look, y una vez por pantalla que escucha (catálogo y guardados). Posible arreglo: memoizar por `id` + `updated_at` y compartir un solo stream.
- ~~Avatar sin `ResizeImage` y `pickImage` sin `maxWidth`~~: ya estaba resuelto (registro, perfil y edición decodifican al tamaño del círculo; `pickImage` a 1024).
- ~~Catálogo~~ (2026-12-03): lista perezosa (`CustomScrollView` + `SliverList`), los guardados en un `ValueNotifier` (un corazón reconstruye solo los corazones) y portadas de red con `cacheWidth` al ancho en pantalla (`coverDecodeWidth`). Falta medir en el E20: memoria con el catálogo abierto (`dumpsys meminfo`) contra main anterior.
- PBKDF2: medir el login (20000 iteraciones).
- SQLite sin WAL: solo si las escrituras se notan.

## En el E20 (pendiente)

Anotar con el protocolo de `STARTUP.md`:

- `STARTUP db <ms>`: abrir la base y leer la sesión (en la primera apertura incluye crear el esquema y sembrar).
- Tiempo de login (PBKDF2): del toque en "Iniciar sesión" al catálogo.
- Recorrido: registro → cerrar sesión → login → catálogo → guardar → Studio → publicar → aparece en el catálogo → Mis looks → borrar cuenta.
