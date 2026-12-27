# Fase 4: iOS con OpenGL ES (port del motor)

Estado: **código escrito, sin compilar en Xcode ni probar en un iPhone** (se desarrolló desde Windows). El C++ de la rama iOS sí se verifica: compila con el NDK y shims de los headers de Apple. Falta que alguien con una Mac siga los pasos de abajo.

Para que otra persona la pruebe en su iPhone sin Mac: TestFlight desde GitHub Actions, en `IOS_TESTFLIGHT.md` (con cuenta paga) o `IOS_PRUEBA_SIN_CUENTA.md` (sin ella, con cable).

Decisión (2026-10-15): OpenGL ES 3 de EAGL en lugar de Metal. Apple lo marca deprecado desde iOS 12, pero sigue funcionando. Así el núcleo C++, los shaders, el tracker y el compositor son **los mismos** que en Android; con Metal había que reescribir el compositor y los shaders en MSL. Si Apple lo retira, el plan B es ANGLE (GLES sobre Metal), que es una dependencia y hay que consultarla antes.

## Arquitectura

| Android | iOS |
|---|---|
| Camera2 → `SurfaceTexture` (textura OES) | AVFoundation (BGRA, vertical, sin espejo) → `CVOpenGLESTextureCache` (textura 2D) |
| EGL + `SurfaceProducer` | `EAGLContext` ES3 → FBO propio → `glBlitFramebuffer` invertido a uno de 4 `CVPixelBuffer` (publicado cuando su fence está señalada) → `FlutterTexture.copyPixelBuffer` |
| LiteRT (GPU con caché, fallback CPU) | TensorFlowLiteSwift 2.17 (Metal, fallback CPU) |
| JNI (`jni_bridge.cpp`) | API C (`ios/Classes/engine_c_api.{h,cpp}`), misma superficie |
| Kotlin: `EngineSession`, `LiteRtFaceTracker`, `RecipeParams`, `StillImageAnalyzer`, `MakeupEnginePlugin` | Swift: mismos nombres en `ios/Classes/` |

**Núcleo C++:** no se movió. `tools/ios/gen_ios_sources.py` genera dos cosas:
- `ios/Classes/core/*.cpp`, un archivo por fuente de `android/src/main/cpp` que solo la incluye. CocoaPods no compila archivos fuera de la carpeta del pod, y no se usa un *unity build* porque los namespaces anónimos chocarían.
- `ios/Classes/generated/shader_sources.h`, igual que el paso de CMake.

La lista sale de `CMakeLists.txt`: si se agrega una fuente o un shader, hay que regenerar (`--check` avisa).

**Diferencias de plataforma dentro del núcleo** (todas en `gl_utils.h`, `gl_program.cpp` y `renderer.cpp`, detrás de `MAKEUP_PLATFORM_IOS`):
- **Headers y logging:** `OpenGLES/ES3` y `os_log`.
- **Textura de cámara:** `MAKEUP_CAMERA_TEXTURE` vale `GL_TEXTURE_2D` en iOS y `GL_TEXTURE_EXTERNAL_OES` en Android.
- **Shaders:** se quita `#extension GL_OES_EGL_image_external_essl3` y `samplerExternalOES` pasa a `sampler2D` al compilar. El GLSL sigue siendo uno solo.
- **Framebuffer de salida:** `Renderer::setOutputFramebuffer`, porque las pasadas de recorte y de escena dejan el 0. Al invalidar un FBO se usa `GL_COLOR_ATTACHMENT0`.
- **Cierre del frame:** en iOS el núcleo no presenta; lo hace la plataforma después del blit (fence + un solo `glFlush`).
- **Textura de cámara por frame:** `Renderer::setCameraTexture`, porque la caché crea una por frame.

Android no cambia de comportamiento: compila igual y pasan los tests de host, Kotlin y Flutter.

**Orientación:** la cámara entrega el buffer vertical y sin espejo. La matriz de textura invierte v, como la de `SurfaceTexture`, así el recorte del tracker y la malla quedan iguales que en Android. El espejo lo hace `displayMatrix` (rotación 0). El núcleo dibuja con la fila 0 abajo, como GL, y el blit invertido la deja arriba para Flutter: Dart no cambia.

**Modelos:** los mismos `.tflite` de Android, copiados por el podspec a `ios/Models/` (en .gitignore) y empaquetados en el bundle de recursos `makeup_engine_models` (CocoaPods no toma recursos fuera de la carpeta del pod). El pod es `static_framework` por TensorFlowLiteC, así que una copia al framework del pod no llegaría al `.app`.

**Lo que no está en iOS:** `runBenchmark` (el benchmark de modelos es del E20) responde `unsupported`.

## Dependencia nueva

- `TensorFlowLiteSwift` y `TensorFlowLiteSwift/Metal` 2.17 (Apache 2.0, Google). Es el mismo runtime que LiteRT en Android, publicado como CocoaPod. Solo entra en el build de iOS.

## Verificación sin Mac (la corre Claude o cualquiera en Windows)

```
python tools/ios/gen_ios_sources.py --check
python tools/ios/check_ios_cpp.py
```

`check_ios_cpp.py` compila (solo sintaxis, con los mismos `-Werror` que Android) cada fuente del núcleo y la API C con `MAKEUP_PLATFORM_IOS` y shims (`tools/ios/shims`). Detecta errores de la rama iOS del C++. **No** compila Swift ni prueba nada en un iPhone.

## Pasos en una Mac (los corrés vos)

1. Xcode 15 o posterior y CocoaPods (`sudo gem install cocoapods`).
2. En la raíz del repo: `flutter pub get`, después `cd ios && pod install`. Si el `Podfile` no existe, lo crea `flutter build ios`. El `Podfile` está versionado con `platform :ios, '15.0'` (mínimo de Flutter 3.47).
3. Abrí `ios/Runner.xcworkspace`, elegí tu equipo de firma y conectá un iPhone (el simulador no tiene cámara frontal).
4. `flutter run --profile -t lib/main_tracker.dart -d <iphone>`: el arnés del tracker, con las líneas `TRACK` en la consola de Xcode.
5. Si algo no compila, mandame el error de Xcode tal cual: el Swift se escribió sin compilador.

### Antes de publicar (docs/compliance/RELEASE_CHECKLIST.md, B9): hecho el 2026-12-15

- **Podfile:** `PERMISSION_CAMERA=1` en el `post_install`. La app no usa `permission_handler` en iOS (la cámara la pide `EngineSession.swift`), pero los arneses sí (`main_tracker.dart`, `engine_spike_screen.dart`).
- **Privacy manifest:** `ios/Runner/PrivacyInfo.xcprivacy` en el target Runner: sin tracking, los datos de `DATA_INVENTORY.md` §6 y `FileTimestamp` (C617.1, SQLite). Los pods traen el suyo. Pendiente en una Mac: Product > Archive > Generate Privacy Report, para ver que no falte ninguna API de motivo obligatorio.
- **Textos de permisos:** `InfoPlist.strings` en `es`, `en`, `pt` y `fr` (`knownRegions` y `CFBundleLocalizations`). El texto de fotos ya no menciona el Studio: en la app solo se elige la foto de perfil.
- **Bundle id:** `site.glamur.app`; nombre bajo el ícono: Glamur.
- **Bloqueo de la app:** en un iPhone sin diálogo posible (simulador, equipo sin código) `local_auth` no volvía nunca y la app quedaba en "App bloqueada". `LocalAuthAuthenticator` espera hasta 4 s a que la app pase a inactiva (señal de que el sistema mostró Face ID o el código); si no pasa, cancela y deja entrar como "teléfono sin bloqueo", con aviso. Encontrado en la simulación de iPhone (`.github/workflows/ios_simulator.yml`, rama `ci/ios-simulador`).

## Simulación en un simulador de iPhone (2026-12-14/15)

`.github/workflows/ios_simulator.yml` (Mac Intel de GitHub Actions; el runner arm64 suele quedar en cola). Build debug: Flutter no deja profile ni release en el simulador. **No mide fps ni el maquillaje en vivo:** el simulador no tiene cámara ni la GPU del iPhone. Eso sigue pendiente para TestFlight (checklist de arriba).

| | iPhone (simulador) | Android (emulador, misma prueba) |
|---|---|---|
| Compila | Sí (release: `Runner.app` de 35,2 MB) | Sí |
| Foto con cara (`portrait.jpg` de MediaPipe) | `ok`, ojos a 116,9 px, yaw 0,003 | Igual: mismos valores de color (L, a, b) al tercer decimal |
| Portadas del catálogo (fotos de producto) | `noFace` las 11 (correcto) | Igual |
| Paleta sintética (rojo, marrón, rosa) | `#B41432 52% #784632 36% #C88CA0 12%` | Idéntica |
| `start()` sin cámara | Error ordenado `no_front_camera` | Igual |
| Recorrido splash → login → catálogo → filtro → noche | Anda, con el bloqueo prendido | — |

Encontrado y arreglado: el bloqueo de la app se trababa sin diálogo del sistema (arriba) y el Espejo quedaba con un spinner eterno sin cámara. Un intento falló sin datos (`flutter drive` no encontró la VM de Dart, sin error de la app); repetido, pasó.

## Base local cifrada (pendiente de compilar en una Mac)

`ios/Runner/AppDelegate.swift` registra el canal `makeup/db_key` (clave de 32 bytes en el Keychain, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`). Se escribió sin Mac. En la primera compilación:

- que compile y que el registro y el login anden (si el canal falla, la app no abre la base);
- que la línea `STARTUP db` aparezca en la consola;
- que una copia de `Documents/makeup_ar.sqlite` no abra con `sqlite3` (`file is not a database`);
- que `hooks: user_defines: sqlite3: source: sqlite3mc` baje el binario de iOS (`libsqlite3mc.arm64.ios.dylib`).

## Checklist de paridad visual con Android (criterio de salida de la fase 4)

Con el arnés, en el iPhone y en el E20, con la misma luz:
- [ ] La imagen se ve derecha y espejada como en Android (levantar la mano derecha mueve la de la derecha de la pantalla).
- [ ] Los puntos ("Ver puntos") caen sobre la cara, también al girar la cabeza. Si salen invertidos verticalmente, la matriz de textura (`EngineSession.texMatrix`) está al revés.
- [ ] Cada preset (labial, rubor, sombras, delineado, pestañas, efectos, iris) se ve igual que en Android en la misma escena.
- [ ] La oclusión de labios con la mano funciona (`TRACK ... occl=`).
- [ ] "Desde foto" y "Paleta" del Studio devuelven valores parecidos a los de Android para la misma foto.
- [ ] 30 fps estables durante 10 minutos (líneas `TRACK`), sin crecimiento de memoria (Instruments → Allocations).
- [ ] Al salir y volver a entrar a la pantalla no queda la cámara tomada ni hay crash.
- [ ] Ajuste del arnés (2026-10-21, **Swift escrito sin compilador**): `setTrackerTuning` (One Euro, malla suave, borde real, contorno fino) en `engine_c_api` y Swift; la línea `TRACK` muestra `oneEuro=`, `contour=`. Verificar que compile y que los chips del arnés cambien la imagen como en Android.
- [ ] Guía de maquillaje (2026-10-21, **Swift escrito sin compilador**): `sampleLiveLook` (`makeup_look_sample_request`/`take`, cola `makeup-coach`, mismo lock que `makeup_destroy`) y voz con `AVSpeechSynthesizer` (`CoachVoice.swift`). Verificar: catálogo → look → "Guíame" mide y habla en español; sin voz instalada para el idioma, avisa y queda el texto.

## Revisión de cierre (`perf-auditor`, 2026-10-15)

Aplicado:
- **`stop()` durante el permiso de cámara:** antes, el inicio seguía y usaba el núcleo ya destruido. Ahora se cancela, y toda la limpieza de GL (`teardownGl`) se encola detrás de un `initGl` en curso, así libera lo que se haya llegado a crear.
- **Segundo plano:** al pasar a inactiva no se envía nada a la GPU (iOS mata la app si se hace). Se marca la pausa, el tracker se apaga, se espera el frame en curso con `glFinish` y la cámara se detiene. Al volver se reanuda. Las interrupciones y los errores de la sesión de cámara aparecen en `stats()["error"]`.
- **Textura de cámara:** `withExtendedLifetime` la mantiene viva hasta que se envían los comandos que la leen.
- **Buffers de salida:**
  - un solo `glFlush` por frame;
  - fence por buffer, y el buffer se publica al frame siguiente si ya está señalada, sin esperas;
  - 4 buffers, sin reusar el publicado, el pendiente ni uno tomado por otro proceso (`IOSurfaceIsInUse`).
- **Datos compartidos:** `textureId` bajo el mismo lock que `released`, una toma por frame. `textureFrameAvailable` se llama desde la cola de render, sin closure ni salto a main.
- **Parámetros de textura:** se fijan una vez por nombre de textura de la caché.
- **Fotos del Studio:** se decodifican con ImageIO ya reducidas, sin la foto entera en memoria.

Pendiente de medir (las reglas piden números antes de optimizar): dibujar directo en el `CVPixelBuffer` con el giro vertical en las matrices, sin el blit. Si la GPU del iPhone sobra, no hace falta.

## Guía con IA (2026-12-03)

En iOS la guía con IA es solo por texto: no hay `ICoachListener` (`coachListen` devuelve `unavailable` y el botón del micrófono no aparece). Para sumar voz: `SFSpeechRecognizer` con `requiresOnDeviceRecognition`, `NSMicrophoneUsageDescription` y `NSSpeechRecognitionUsageDescription` en `Info.plist` y la declaración en `PrivacyInfo.xcprivacy`.

## Cámara en negro en un iPhone real (2026-12-24)

Primera prueba en un iPhone físico (TestFlight, build 4): la cámara de "Probar en AR" quedaba en negro, con o sin grabar la pantalla. `EngineSession.configureCamera` dimensionaba los buffers con `device.activeFormat`, pero con un `sessionPreset` iOS puede elegir un formato de sensor más grande y escalar la salida de video: ningún frame coincidía con el tamaño esperado y todos se descartaban. Ahora el tamaño sale del preset (1280×720 o 640×480) y los buffers de salida son además compatibles con Metal (Impeller lee la textura externa con Metal). El simulador no tiene cámara: esto solo se ve en un teléfono.

## Cámara en negro, segunda vuelta (2026-12-27)

Con el build 6 la cámara seguía en negro en el iPhone de prueba. Tres causas en `EngineSession.swift`, corregidas juntas (no se puede depurar en el teléfono sin Mac):

1. **Parámetros de la textura de cámara.** `CVOpenGLESTextureCache` crea un objeto GL por frame y al soltarlo el nombre se recicla con los parámetros por defecto (`MIN_FILTER` con mipmaps). Se configuraba "una vez por nombre", así que desde el segundo frame la textura quedaba incompleta y se leía en negro. Ahora se fijan los cuatro parámetros en cada frame.
2. **`IOSurfaceIsInUse` en los buffers de salida.** La textura GL de cada buffer (viva toda la sesión) ya lo marca en uso: podían dar todos ocupados y no se dibujaba nada. Se reemplazó por excluir el buffer publicado, el publicado antes y el pendiente (con 4 siempre queda uno).
3. **Tamaño del frame.** Si la cámara entrega otro tamaño que el del preset, se rehacen los buffers con el tamaño real en vez de descartar todos los frames.

Los builds de TestFlight llevan `--dart-define=ENGINE_STATS=true`: el badge del motor (fps, tracker o el error) se ve también en release, para que quien prueba pueda mandar una captura. Sacarlo del workflow antes del build que vaya a la App Store si molesta.

### Imagen girada 90° y estirada (build 7, 2026-12-27)

Con el build 7 la cámara ya se veía, pero girada 90° y estirada: iOS no aplicó la rotación de la conexión y llegaban buffers apaisados (1280×720) que se mostraban en la caja vertical. Ahora la rotación se pide también con la sesión andando y, si igual llega apaisado, `captureOutput` gira en el muestreo (`texMatrixLandscape`, s = v, t = u: lo de arriba de la escena queda hacia la derecha del buffer, deducido de las capturas del iPhone) y la salida queda siempre vertical (720×1280).

## Riesgos conocidos

- **Capturas de pantalla:** iOS no deja bloquearlas (Android sí, con `FLAG_SECURE` mientras la cámara está activa). Lo que se hace: `stats()` informa `UIScreen.main.isCaptured` y `TestFilterView` tapa la cámara mientras la pantalla se graba o se duplica. Una captura suelta solo se puede detectar después de sacada (`userDidTakeScreenshotNotification`); no se usa.

- **Pausa en segundo plano:** si hay una inferencia del tracker en curso en Metal al pasar a inactiva, termina igual; el tracker se apaga después.

- **OpenGL ES deprecado:** cada versión de iOS lo mantiene, pero sin mejoras. Vigilar avisos en las notas de Xcode.
- **TensorFlowLiteSwift 2.17:** Google está migrando a "LiteRT" también en iOS. Si el pod se retira, hay que cambiar el nombre del pod; la API Swift es la misma.
- **Swift sin compilar:** pueden aparecer errores de tipos menores (por ejemplo, cómo importa Swift los `enum` anónimos de C). Son de corrección directa.
