# CLAUDE.md — makeup_ar

App Flutter de maquillaje en realidad aumentada, en tiempo real, con motor AR propio (sin SDKs AR de terceros). Dispositivo de referencia: **Moto E20** (Unisoc T606, GPU Mali-G57 MP1, 2 GB de RAM, Android 11 Go). Si anda ahí, anda en todos.

## Idioma y estilo

- Respondé en español. Comentarios y mensajes de commit en español; identificadores en inglés.
- Directo y técnico: sin explicaciones básicas de Flutter. Código completo (método o bloque entero), nunca fragmentos con "..." que obliguen a adivinar llaves.

## Diseño del motor (leer solo cuando trabajes en AR o filtros)

El diseño completo está en `docs/ar_engine/motor_ar_propio.md`. No se importa a propósito: leelo con Read cuando haga falta. Resumen:

- Núcleo nativo (C++/OpenGL ES 3.0) en `packages/makeup_engine`: cámara → GPU → tracker → compositor → `Texture` de Flutter.
- Render y ML desacoplados: render a ~30 fps con la última malla + extrapolación; inferencia a 15–20 Hz en otro hilo.
- El maquillaje se pinta en espacio UV sobre la malla tracked (máscaras por región), mezclando en OKLab. No hay curvas Bézier por frame.
- Dart solo manda recetas JSON y lee métricas. Cero cruces por Dart por frame.
- Contrato: `IMakeupRenderer` con implementaciones `NativeGpuMakeupRenderer` y `MirrorFallbackRenderer` (respaldo: espejo sin maquillaje; el motor Dart viejo con ML Kit no volvió), elegidas por `--dart-define=AR_RENDERER=native|painter`.
- Tracker detrás de `IFaceTracker`: se puede cambiar el modelo de landmarks sin tocar nada más.

## Comandos

Son los estándar de Flutter; si algo cambia en el repo, corregilo acá.

- `flutter pub get` · `flutter analyze` · `flutter test`
- Medir rendimiento siempre en profile: `flutter run --profile -d <id>`. Nunca en debug.
- VIP: se paga fuera de la app (web de Glamur, Mercado Pago) y la app solo lo **reconoce** (`premium_until`, que informa el servidor). Políticas de Google Play y App Store (anti-steering): nada de paywall, precios, botones ni enlaces que lleven a pagar fuera. RevenueCat ya no se usa.
- Datos legales del responsable (política, términos, edad mínima): `--dart-define-from-file=env/legal.json` (plantilla `env/legal.example.json`). Sin eso los textos de `assets/legal/` muestran `[COMPLETAR: …]` y el banner BORRADOR. Inventario de datos, matriz legal y checklist de publicación en `docs/compliance/`.
- Admin local (contenido VIP de la app sin pagar; los tutoriales ya no tienen video y la guía con IA la habilita el servidor; la app no crea ni edita filtros: eso es el catálogo del servidor): solo en debug/profile o con `--dart-define=LOCAL_ADMIN=true`; en release nadie es admin. `flutter build appbundle`/`assembleRelease` fallan sin `android/key.properties` o con `applicationId` `com.example.*` (probar en el teléfono con `--profile`).
- Arranque de la app: líneas `STARTUP <etapa> <ms>` en logcat (`lib/startup_trace.dart`); protocolo de arranque en frío con `adb shell am start -W` en `docs/ar_engine/STARTUP.md`.
- Regenerar i18n: `flutter gen-l10n` (usa `l10n.yaml`).
- Fuentes de la marca (Inter y Playfair Display, OFL) empaquetadas en `assets/google_fonts/` (la app no las baja: `allowRuntimeFetching = false` en `main.dart`): `python tools/fonts/fetch_google_fonts.py` (`--check` verifica contra los hashes de `google_fonts`). Si usás un `FontWeight` nuevo, agregalo a `WEIGHTS` (lo exige `test/shared/bundled_fonts_test.dart`). El test de accesibilidad esconde esas fuentes (`test/helpers/no_bundled_fonts.dart`) para medir colores.
- Base local SQLite (drift; sin Firebase): si cambian las tablas de `lib/shared/data/local_db/tables.dart`, `dart run build_runner build` regenera `app_database.g.dart` (versionado). Esquema, decisiones y plan de sincronización con el servidor en `docs/ar_engine/LOCAL_DB.md`. Widget tests con la base: `test/helpers/memory_database.dart` (si no, drift deja timers pendientes y el test falla o se cuelga); conviene `flutter test --timeout 60s`.
- Benchmark del tracker (LiteRT, GPU vs CPU; imagen sintética): `flutter run --profile -t lib/main_benchmark.dart -d <id>`. Resultados en pantalla y en logcat (`makeup_bench`).
- Renderer de maquillaje: `--dart-define=AR_RENDERER=native|painter` (por defecto native; `painter` = respaldo sin maquillaje, muestra el espejo con un aviso). Contrato en `lib/features/ar/domain/i_makeup_renderer.dart`.
- Arnés del tracker (P3; filtro de prueba sin Firebase, línea `TRACK` cada 5 s en logcat): `flutter run --profile -t lib/main_tracker.dart -d <id>`. Protocolo en `docs/ar_engine/TRACKER.md`. Botones "Foto" y "Paleta" (F4: foto de referencia → receta, foto de producto → paleta; líneas `PHOTO` y `PALETTE`), ver `docs/ar_engine/F4_PLAN.md`.
- Regenerar el mapa UV de labios (si cambia `tools/uv_masks/lips.json` o la malla): `python tools/uv_masks/gen_lips_maps.py`; `--check` verifica que lo versionado esté al día. Vista previa en `docs/ar_engine/img/lips_maps.png`.
- Regenerar los mapas UV de cara y ojos (base, contorno, iluminador, rubor, sombras, delineado; si cambia `tools/uv_masks/face.json` o la malla): `python tools/uv_masks/gen_face_maps.py`; `--check` igual que el de labios. Vistas previas en `docs/ar_engine/img/{face,eye}_maps.png`.
- Validar shaders (glslc del NDK; sintaxis y tipos, no reemplaza probar en el teléfono): `python tools/shaders/check_shaders.py`.
- Referencia Python del sombreado de labios (misma matemática que `lips.frag`): `python -m unittest discover -s tools/lips`.
- Suavizado de piel (1.1; solo con base, intensidad atada a su cobertura; constantes `kSkinSmooth*` en `engine_config.h`): diseño en `docs/ar_engine/motor_ar_propio.md` §5.5 punto 6; en el arnés, chip "Piel suave" y `--dart-define=TUNE_CYCLE=true` recorre solo las combinaciones de precisión y suavizado cada 30 s (línea `TUNE`).
- Grilla de calibración del maquillaje completo (cara sintética en UV con los mapas reales, 5 tonos de piel × presets, más piel media con luz cálida y fría): `python tools/makeup/calibration_grid.py` → `docs/ar_engine/img/face_calibration.png`.
- Referencia Python del compositor de capas (cara y ojos; misma matemática que `face.frag`/`eyes.frag` y `layerOver`): `python -m unittest discover -s tools/makeup`.
- Grilla de calibración del labial (5 tonos de piel × presets; ajustar `lumaFollow`/opacidad de los presets): `python tools/lips/calibration_grid.py` → `docs/ar_engine/img/lips_calibration.png`. Diseño en `docs/ar_engine/LIPS.md`.
- Regenerar la malla canónica (si cambia `packages/makeup_engine/third_party/mediapipe_face_geometry`): `python tools/mesh/gen_canonical_mesh.py`.
- Malla suave (subdivisión de la malla canónica, TRACKER.md §9): `python tools/mesh/gen_subdivided_mesh.py` (`--check` verifica); tests con `python -m unittest discover -s tools/mesh`. En el arnés, "Ajuste" cambia el One Euro y prende en vivo la malla suave, el borde real del labial y el contorno fino (TRACKER.md §9–§10; líneas `TRACK`/`TUNE`); "Guía" abre la guía de maquillaje sin Firebase.
- Spike del motor nativo: `flutter run --profile -t lib/main_spike.dart -d <id>` (no carga Firebase).
- Tests del plugin: `flutter test` dentro de `packages/makeup_engine` (Dart) y `android/gradlew.bat :makeup_engine:testDebugUnitTest` (JVM; necesita `JAVA_HOME` apuntando al JBR de Android Studio).
- Tests de host del C++ del motor (matemática del tracker, sin GL; necesita Visual Studio con C++): `packages\makeup_engine\test_native\run_host_tests.cmd [filtro]`.
- Servidor de la app desde 2026-12-10: el de la web (`D:\proyectos\web_ar_make_up`, mismas rutas `/v1` + cuentas con tokens; en dev `http://127.0.0.1:8790` y `adb reverse tcp:8790 tcp:8790`). Con `AI_SERVER_URL` las cuentas viven allá (`ServerAuthRepository`, tokens en `flutter_secure_storage`, migración de cuentas locales al entrar); sin él, cuentas solo locales. Diseño en `docs/ar_engine/AI_SERVER.md` §Cuentas y tokens. `server/` queda como legado:
- Servidor legado (`server/`, TypeScript, Node 22.13+): catálogo de filtros y IA con Claude (la app solo le pregunta a la guía; VIP verificado en RevenueCat; 20 preguntas por día, admins sin límite; `/v1/recipes` queda para admins). `npm install` y `npm test` dentro de `server/`; `npm run dev` lo arranca con `server/.env` (plantilla `.env.example`, el real está en `.gitignore`; la key de Anthropic vive solo ahí). La app lo usa con `--dart-define=AI_SERVER_URL=...` (prueba local: `http://127.0.0.1:8787` y `adb reverse tcp:8787 tcp:8787`); sin eso todo sigue local. Diseño y prueba en `docs/ar_engine/AI_SERVER.md`.
- Catálogo de filtros en el servidor (los filtros se crean y editan ahí, no en la app): `GET /v1/catalog?since=`, `GET /v1/catalog/:id` y `PUT`/`DELETE /v1/admin/catalog/:id` con `ADMIN_API_TOKEN`; base `data/catalog.sqlite`. Seed: `dart run tool/catalog/export_presets.dart` regenera `server/seed/presets.json` desde los presets de la app (`--check` verifica; lo prueba `test/features/catalog/presets_seed_test.dart`) y `npm run catalog:seed` lo carga. Contrato en `docs/ar_engine/CATALOG_API.md`. La app lo consume (Fase 2, base v5): `AppServices.syncCatalog()` al arrancar y al volver a primer plano (10 min), `DriftCatalogSync` (el servidor gana por id; los presets conservan portada y tutorial; recetas revalidadas), línea `CATALOG` en logcat. Producción: `https://glamur.site`.
- Despliegue en DonWeb (Ubuntu 24.04, nginx, systemd): kit en `deploy/` (`setup_vps.sh` una vez como root, `bash deploy/deploy.sh <IP_VPS> <DOMINIO>` desde Git Bash, `--dry-run` sin subir nada; plantilla del `.env` en `deploy/env.production.example`). Paso a paso en `docs/ar_engine/DEPLOY_DONWEB.md`. Los scripts van con LF (`.gitattributes`); verificar con `bash -n deploy/*.sh`.
- Firebase quedó solo como referencia (reemplazado por `server/` para la IA) (la app ya no lo usa; ver `docs/ar_engine/LOCAL_DB.md`): `functions/` (validación del esquema, cuota, prompts del LLM, webhook de RevenueCat), `firestore.rules` y `firestore-tests/`. Sus tests siguen andando: `npm install` y `npm test` dentro de `functions/` (Node 22 + TypeScript); reglas con `firebase emulators:exec --only firestore --project demo-armakeup "node --test --test-reporter=tap firestore-tests/rules.test.mjs"` (necesita `JAVA_HOME` al JBR de Android Studio). Diseño viejo en `docs/ar_engine/F2_PLAN.md`.
- Paridad del esquema de recetas: `python tools/studio/validate_recipe_cases.py` (requiere `jsonschema`). Si tocás el esquema o `test/fixtures/recipe_v2_cases.json`, corré esto y `flutter test test/features`.
- QA de recetas (referencia para calibrar filtros del catálogo; el panel del Studio ya no existe): `python tools/studio/qa_reference.py` regenera `test/fixtures/qa_render_cases.json` (`--check` verifica, `--report` muestra los valores de los presets para calibrar umbrales). Si cambia la matemática de los shaders o una constante de `engine_config.h`, regenerá.
- Modelo propio (fase 3, solo infraestructura; sin datos ni entrenamiento): `python -m unittest discover -s tools/model` (necesita `torch`, `numpy` y `opencv-python`; ver `tools/model/requirements.txt`). Protocolo de datos en `tools/model/CONSENT.md` y pasos en `docs/ar_engine/MODEL.md`. Los datos viven fuera del repo.
- iOS (fase 4, OpenGL ES 3 de EAGL; mismo núcleo C++): si cambian las fuentes o los shaders del `CMakeLists.txt`, `python tools/ios/gen_ios_sources.py` (`--check` verifica). La rama iOS del C++ se compila sin Mac con `python tools/ios/check_ios_cpp.py` (NDK + shims; no compila Swift). Pasos en una Mac y checklist de paridad en `docs/ar_engine/IOS.md`.
- Mandar la app a un iPhone para probarla (TestFlight, sin Mac): `.github/workflows/ios_testflight.yml` firma y sube con un tag `testflight-*`; la firma se prepara desde Git Bash con `bash tools/ios/testflight_setup.sh csr|p12|secrets` (archivos en `~/glamur_ios_firma`, fuera del repo). Pasos, invitación a testers y mensaje para la persona en `docs/ar_engine/IOS_TESTFLIGHT.md`. Sin cuenta paga: `.ipa` sin firma + Impactor (`docs/ar_engine/IOS_PRUEBA_SIN_CUENTA.md`).
- Simular la app en un simulador de iPhone (sin Mac; no mide fps ni cámara): `.github/workflows/ios_simulator.yml` (manual o push a `ci/ios-simulador`) corre `tool/ios_sim/app_on_simulator_test.dart` en el simulador y en el emulador de Android: motor sin cámara (foto con cara de MediaPipe, paleta), bloqueo, recorrido con capturas. `integration_test` se agrega solo en el runner. Resultados del 2026-12-14/15 en `docs/ar_engine/IOS.md`.
- Referencia Python de la capa de iris: `python -m unittest discover -s tools/makeup` (incluye `iris_shading.py`).
- Accesibilidad (guías de Flutter: 48 dp, etiquetas, contraste WCAG, sin desbordes; 18 pantallas en es/en): `flutter test test/a11y --timeout 60s`. Tema día/noche en `lib/shared/theme/` (`AppTheme`, tokens `AppColors` con contraste verificado en los dos modos; las pantallas usan `context.colors.<token>`, nunca colores fijos: lo verifica `test/shared/no_hardcoded_colors_test.dart`; el dorado de la marca no sirve para texto: usar `goldText`). Recorrido con TalkBack en `docs/compliance/ACCESSIBILITY.md`.
- Hoja de contacto del tema (pantallas en día y noche, sin teléfono; Roboto en lugar de las fuentes de la marca): `flutter test tool/screenshots/screens_test.dart --dart-define=SHOTS_DIR=<carpeta>` (fuera de `test/`: no corre en la suite).
- Control de edad por cámara (feature `age_guard`): **no se usa** (bloqueaba a 1 de cada 3 adultos); quedan el dominio y el plugin apagados, ver `docs/ar_engine/AGE_GUARD.md`. La edad sale de la fecha de nacimiento. El registro **no pide DNI** desde 2026-12-17 (dato excesivo, Ley 25.326 art. 4; la base v6 borra el que hubiera). El tono de piel es opcional y queda solo en el teléfono (dato sensible): no va al servidor ni a la IA. Guíame pide un consentimiento aparte para mandar las preguntas a Anthropic (EE.UU.): `IAiTransferConsent`, `/v1/account/consents/ai`, `403 consent_required`; se retira en Privacidad y datos (`docs/ar_engine/AI_SERVER.md` §Consentimiento de Guíame).
- Base local cifrada (SQLite3MultipleCiphers por `hooks: user_defines` en `pubspec.yaml`; clave en Android Keystore / Keychain por el canal `makeup/db_key`): diseño y cómo verificarlo en `docs/ar_engine/LOCAL_DB.md` §Cifrado. Los tests usan bases en memoria sin clave; `test/shared/data/local_db/database_cipher_test.dart` prueba el cifrado.
- Filtros de la app (catálogo sembrado): 18 recetas (por ocasión y 6 de solo delineado) en `lib/features/ar/domain/recipe_presets.dart`, su paso a paso en 4 idiomas en `lib/features/catalog/domain/preset_tutorials.dart` (los colores de cada paso salen de la receta) y su portada en `assets/covers/` (fotos de Pexels, créditos en `CREDITS.md`). Cada paso guarda sus `parts` y se ilustra con `StepIllustration` (path data SVG + CustomPainter, piel del tono elegido, movimiento animado); hoja de revisión: `flutter test tool/screenshots/step_illustrations_test.dart --dart-define=SHOTS_DIR=<carpeta>`. Si cambian, subí `schemaVersion` (migración solo de datos, `CatalogSeed.syncPresets`) y regenerá el seed del servidor.
- Guía de maquillaje en vivo (catálogo → look → "Guíame"): diseño, umbrales (`CoachPolicy`) y protocolo en `docs/ar_engine/COACH.md`. Línea `COACH` en logcat por muestra (ms, Hz del tracker, foco, veredictos). Feature `coach` en `lib/features/coach/`.

## Reglas de código (Dart)

- Null-safety estricta. Nada de `!` sin comprobación previa en la misma función.
- Prohibido crear objetos pesados (Paint, Path, Shader, listas) dentro de `paint()` o de loops por frame.
- Cancelá en `dispose()` todo `StreamSubscription`, `Timer`, controller e `Isolate`.
- Los frames se descartan con una bandera tipo `_frameInFlight`; nunca se encolan.
- Arquitectura limpia, feature-first: `lib/features/<feature>/{domain,data,presentation}`. El dominio no depende de Flutter ni de la base; las pantallas usan los repositorios del dominio (nunca la base directo), que entrega `lib/app_services.dart`.
  Features: `ar` (motor y espejo), `studio` (solo dominio: foto → receta y paleta, que usa el arnés del tracker), `my_looks` (solo datos: los looks de IA ya guardados), `coach` (guía de maquillaje en vivo), `auth` (cuentas locales), `catalog` (catálogo y tutoriales), `profile`, `vip`, `age_guard` (control de edad por cámara, sin usar), `app_lock` (bloqueo con el bloqueo del teléfono: al abrir y al volver después de 30 s; abrir la cámara no pide nada; compuerta en el `builder` del MaterialApp; `TestFilterView` cierra la cámara si la app se bloquea). Compartido en `lib/shared/` (`widgets/` y `data/local_db/`). En `lib/` solo quedan los `main*.dart`, `app_services.dart` y `startup_trace.dart`.
- Código nuevo con tests. `flutter analyze` sin warnings antes de dar algo por terminado.

## Reglas del motor nativo y shaders

Las reglas detalladas se cargan solas desde `.claude/rules/` cuando tocás esos archivos. Lo esencial:

- GLES 3.0, cero allocations por frame en el hilo de render, un hilo dueño del contexto GL.
- GLSL ES 3.00, `mediump` por defecto, conversiones de color en un único include.
- Toda constante de rendimiento va en un único header de configuración.

## Recetas e IA (filtros)

- Un filtro es una receta JSON `makeup-recipe/2` validada contra `docs/ar_engine/recipe_v2.schema.json`. Nunca código ni shaders generados por IA.
- Todo lo que venga de un LLM se valida (esquema + rangos) en el servidor y en la app. Si no valida, se descarta y se usa un preset local.
- Ninguna API key dentro de la app. Los LLM se llaman desde el servidor, con la key en el servidor, auth y cuota por usuario. El servidor es `server/` (Claude, `docs/ar_engine/AI_SERVER.md`): la app solo usa la guía con IA (`AI_SERVER_URL`). Los filtros se crean en el servidor y se publican en el catálogo (`docs/ar_engine/CATALOG_API.md`), validados con el mismo esquema. La guía le manda a Claude texto y medidas, nunca imágenes.
- Las fotos de referencia no se guardan: solo salen números.

## Seguridad y secretos

- No leas ni copies secretos. Si encontrás una key en el código o en el historial, reportá archivo, commit y tipo, sin pegar el valor, y recordame revocarla.
- No toques `.env`, `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.jks` ni `revenue_cat_keys.dart` (un hook lo bloquea).

## Cómo trabajar

- Plan primero (modo plan) en cualquier tarea que toque más de 2–3 archivos o cambie arquitectura.
- Una fase por rama o worktree, commits chicos, sin mezclar refactors con features.
- Medir antes de optimizar. No se acepta una "mejora de rendimiento" sin números del E20. Vos no podés correr nada en el teléfono: dejá el arnés y los comandos listos y pedime los resultados.
- Antes de cerrar una fase, usá los subagentes `perf-auditor` (rendimiento) y `shader-reviewer` (shaders).
- Si algo falla 2–3 veces con el mismo error: parás, resumís qué probaste y qué descartaste, y me lo decís.

## Parar y preguntarme antes de

- Agregar una dependencia (justificá licencia, tamaño y mantenimiento).
- Usar un modelo o dataset (licencia: muchos son solo para investigación, no comerciales).
- Modificar `firestore.rules`, el esquema de la base local (tablas o migraciones), cuotas o costos de servicios.
- Cambiar la arquitectura de §4 del informe o el esquema de recetas.

## No hacer

- No agregar SDKs AR de terceros (Banuba, DeepAR, Perfect Corp, etc.) ni otros motores 3D.
- No usar `startImageStream` del paquete `camera` para el camino AR nuevo: copia YUV a Dart.
- No procesar píxeles de cámara en Dart.
- No subir caras de usuarios a ningún servidor sin consentimiento explícito.

## Definición de terminado

1. `flutter analyze` y `flutter test` en verde (más tests de host C++ si aplica).
2. Sin allocations por frame en el camino caliente (verificado con `perf-auditor`).
3. Medición en el E20 anotada con el protocolo de `docs/ar_engine/motor_ar_propio.md` §11.5.
4. Documentación actualizada en `docs/ar_engine/` si cambió una decisión.
