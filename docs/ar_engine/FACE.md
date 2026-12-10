# P5–P6: cara, ojos, pestañas, efectos y API final

Este documento describe el resto de las regiones de la receta (informe §5.4–5.8 y §10.8), tal como quedaron implementadas:
- **P5:** rubor, base, contorno, iluminador, sombras y delineado;
- **P6:** pestañas y efectos procedurales (pecas, glitter, sheen).

También cubre la API Dart que queda estable, cómo regenerar los datos y cómo probarlo en el E20. Los labios están en `LIPS.md`. Con P6 (más P6b, el delineado de labios) el motor dibuja la receta `makeup-recipe/2` completa.

## 1. Qué hace

En el arnés del tracker (`lib/main_tracker.dart`, con todos los presets; desde 2026-10-16 la app ya no tiene el botón "Filtro de prueba" en el Espejo), cada look se aplica completo.

**Controles:**
- **Zona** (Todo / Labios / Ojos / Mejillas / Piel): muestra una sola región, para comparar o capturar.
- **Intensidad**: multiplica todas las opacidades y el coverage de la base. Va de 0 a 1,5; 1 es la receta tal cual.
- **Acabado del labial**: visible con Todo o con Labios.
- **Mantené para comparar** y **Ver puntos**: igual que en P4.

**Qué no se dibuja todavía:**
- **Pestañas en 3D:** las pestañas de P6 se pintan sobre la piel. De perfil no salen del contorno de la cara (§10).

## 2. Flujo por frame

1. **Quad de cámara.**
2. **Cara** (`face.vert` + `face.frag`):
   - 852 triángulos: toda la malla menos los 18 que cruzan la boca y los 14 que cruzan cada ojo.
   - Capas en orden: base, contorno, rubor e iluminador.
3. **Ojos** (`face.vert` + `eyes.frag`): 284 triángulos alrededor de los dos ojos. Dibuja hasta 4 sombras en el orden de la receta y el delineado encima.
4. **Labios** (`lips.vert` + `lips.frag`).
5. **Puntos de depuración.**

**Composición de las pasadas:**
- **Blending premultiplicado** (`layerOver` en `color.glsl`): `rgb = resultado − (1−A)·cámara`, `a = A`, con `glBlendFuncSeparate(ONE, ONE_MINUS_SRC_ALPHA, ZERO, ONE)`.
  - Sobre la cámara sola da exactamente el resultado de la pasada.
  - Sobre una pasada anterior la compone encima: la sombra va sobre la base y el labial sobre la base.
  - Con A = 0 no cambia nada.
- Si la receta no tiene nada en una zona, ese draw no se hace.
- Dentro de una pasada, una región apagada cuesta una multiplicación, no una lectura.

**Receta atómica:**
- Kotlin llama un `nativeSet*` por región (labios, rubor, cada capa de piel, cada sombra, delineado) y después `nativeCommitRecipe`.
- El render copia la receta publicada solo cuando cambia la versión, así que nunca dibuja media receta.

## 3. Datos

### Mapas UV

Los genera `tools/uv_masks/gen_face_maps.py` con los parámetros de `tools/uv_masks/face.json`. Los contornos salen de los de MediaPipe que ya están en el repo (Apache 2.0).

**Media cara con espejo:**
- Las UV de la malla canónica son simétricas (error ≤ 0,001) y ningún triángulo cruza la línea media. Las dos cosas las verifican los tests de host.
- Por eso se guarda solo la mitad derecha de la imagen y `face.vert` espeja por vértice con `u' = min(u, 1 − u)`. Es exacto.

| Mapa | Formato | Canales |
|---|---|---|
| `kFaceMapRgb` | RGB8 128×224, media cara | piel (base; 0 en ojos, cejas y labios, difuminado hacia el borde de la cara), contorno, iluminador (ya × piel) |
| `kEyeMapA` | RGBA8 192×160, ojo derecho | párpado, pliegue, V externa, lagrimal |
| `kEyeMapB` | RGBA8 192×160 | hueso de la ceja, distancia a la línea de pestañas, distancia al wing, avance del wing |
| `kEyeMapD` | RG8 192×160 | párpado inferior (§13), cejas (§14) |
| `kFaceMapConcealer` | R8 128×224, media cara | corrector de ojeras, ya × piel (§13) |

**Coordenadas del ojo:** `s` va de 0 en el ángulo externo a 1 en el lagrimal. `t` va de 0 en la línea de pestañas a 1 en el borde inferior de la ceja, y es negativo debajo del párpado inferior. Párpado, pliegue, V externa y hueso de la ceja son ventanas o gaussianas en (s, t).

**Delineado por distancia:**
- **Grosor:** el canal guarda la distancia a la línea de pestañas, normalizada por `kLinerMaxDistanceUv` (0,012 UV, unos 3 mm) y afinada hacia el lagrimal. El shader corta en `mix(kLinerThicknessMin, kLinerThicknessMax, thickness)` con un borde de `kLinerFeather`. El `thickness` de la receta es continuo sin regenerar nada.
- **Wing:** la línea de pestañas termina en el ángulo externo, sin tapa redonda. El wing sale de ahí en la prolongación del párpado inferior, levantada 10° (`liftDeg`). Nunca pinta debajo de esa prolongación, se afina hacia la punta y se ve hasta `wing × kWingLengthUv`. Así sigue la forma real del ojo, que la malla transfiere, en vez de un ángulo fijo: con el ángulo fijo de 22° y la tapa redonda, en el E20 se veía como un gancho hacia abajo (§7).
- **Ángulo externo (P7):** en el E20 todavía quedaba un piquito hacia abajo en el ángulo: el grosor de la línea caía debajo de la prolongación del párpado inferior, y la línea fina y el wing formaban una V. Ahora:
  - la línea tampoco pinta debajo de la prolongación dentro de `cornerClipRadius` del ángulo; sin wing, termina en punta;
  - es más gruesa en el tercio externo (`outerBoost`), como un delineado real;
  - la base del wing es más ancha (`baseBoost`) y llena el ángulo entre la línea y el wing. Como la prolongación la recorta de abajo, solo crece hacia arriba.

**Rubor analítico:**
- No usa textura: es una gaussiana elíptica en la UV espejada, `exp(−½·|M·uv' + o|²)`. `M` y `o` salen de `kCheekPlacements` (apple, high, low).
- `spread` escala los sigmas entre `kCheekSpreadScaleMin` y `kCheekSpreadScaleMax`.
- Se multiplica por el canal de piel.

```bash
python tools/uv_masks/gen_face_maps.py
```
```bash
python tools/uv_masks/gen_face_maps.py --check
```

Las vistas previas están en `img/face_maps.png` (rojo piel, verde contorno, azul iluminador) y en `img/eye_maps.png` (regiones y delineado simulado).

## 4. Sombreado

La especificación ejecutable es `tools/makeup/face_shading.py` (`compose`, `layer_over`, `blend`).

```
s = L_píxel / L_piel_medida                     (FaceAppearance::skinLightness; ≤ 1,6)
por capa i, en orden:
  L      = mix(L, (color_i · s).L, a_i · lumaFollow_i)
  ab     = mix(ab, (color_i · s).ab, a_i)
  brillo = mix(brillo, brillo_i, a_i)            (una capa encima tapa el de abajo)
color = OKLab → lineal bajando croma si sale de gamut, + brillo · smoothstep(0,85, 1,1, s)
salida: layerOver(color, cámara, 1 − Π(1 − a_i))
```

- **Mismo modelo que los labios de P4:** el producto bajo la luz de ese píxel es `color · s`. Conserva el sombreado y la textura de la piel.
- **Base:** `coverage` sobre el canal de piel.
- **Contorno y rubor:** capas normales.
- **Iluminador:**
  - Sigue la L de su color solo en `kHighlightLumaFollow` (0,4) y suma un brillo `kHighlightShine` donde hay luz.
  - Con lumaFollow 1, un crema sobre piel oscura quedaba como una franja de tiza (§5).
- **Sombras:**
  - La región se elige con un selector one-hot sobre el mapa A, o sobre B.r para el hueso de la ceja.
  - Satinado = brillo `kShadowSatinShine`.
  - Shimmer = satinado más destellos (variante `SHIMMER`).
- **Delineado:** última capa de la pasada de ojos, sin brillo; tapa el brillo de las sombras que tiene debajo.
- **Orientación:** el mismo mecanismo que los labios (`vFacing`, normales de la malla), con un rango más permisivo (§8). De perfil, la mitad lejana no se pinta fuera de la cara.

### Lecturas por fragmento

| Pasada | Lecturas | Cubre |
|---|---|---|
| Cara | 3 (mapa de cara; mapa del corrector solo si la receta lo trae; cámara solo donde hay alguna capa) | toda la cara, ~25–35 % de la pantalla |
| Ojos | 5 (mapas A, B y C; mapa D solo si algún slot usa el párpado inferior o hay cejas; cámara solo donde hay alguna capa) | zona de ojos |
| Labios | 3 (P4) | ~2 % |

## 5. Calibración

```bash
python tools/makeup/calibration_grid.py
```

La grilla se genera así:
- Pinta una cara sintética directamente en el espacio UV, que es casi una proyección frontal.
- Usa los mapas reales del motor y la misma matemática.
- Compone las pasadas en el mismo orden que el render: cara, ojos y labios.

Salida: `img/face_calibration.png`, con 5 tonos de piel (L 0,86 → 0,40) por fila y los 5 presets por columna. Muestra que cada región cae en su lugar.

Con la grilla se ajustó:
- **Contorno e iluminador:** más anchos; antes se veían como rayas.
- **`kHighlightLumaFollow` y `kHighlightShine`.**

No reemplaza una cara real: la cara sintética es plana y no tiene volumen.

## 6. API Dart

**Contrato:** `lib/features/ar/domain/i_makeup_renderer.dart`, sin Flutter. Lo usa la vista:

| Método | Qué hace |
|---|---|
| `start()` | Devuelve `MakeupSurface` (id de textura y tamaño), o null si no puede dibujar maquillaje en este equipo. |
| `applyRecipe(MakeupRecipe?)` | Aplica la receta. |
| `setShowLandmarks(bool)` | Muestra u oculta los puntos de depuración. |
| `stats()` | Métricas del render y del tracker. |
| `stop()` | Libera el renderer. |

**Implementaciones**, elegidas con `--dart-define=AR_RENDERER=native|painter` (por defecto `native`; `makeup_renderer_factory.dart`):
- `NativeGpuMakeupRenderer`: el motor nativo. Si no puede iniciar (sin GLES 3, sin cámara), `start` devuelve null con el motivo.
- `MirrorFallbackRenderer`: el respaldo. No dibuja nada.

Cuando `start` devuelve null, la vista muestra un aviso y llama a `onUnavailable`. El Espejo vuelve entonces a la cámara normal con un SnackBar.

**Ajustes de receta:** `adjustRecipe` (`domain/recipe_adjustments.dart`) aplica la zona, la intensidad y el acabado del labial. Devuelve una receta nueva, que sigue siendo válida para `RecipeValidator` (tiene test).

**Plugin:** `TintRegion.lips` pasó a llamarse `TintRegion.makeup` (`REGION_MAKEUP`, `kMakeup`). `full` queda solo para el tinte de la pantalla del spike.

## 7. Protocolo en el E20

```bash
flutter run --profile -t lib/main_tracker.dart -d <id-del-E20>
```

| Prueba | Cómo | Objetivo |
|---|---|---|
| Rendimiento | Zona "Todo" con cada preset. Leer el badge y la línea `TRACK`. | Render ≥ 24 fps, tracker ≥ 14 Hz. |
| Ojos | Abiertos, cerrados y mirando a un costado, con Gótico negro y Dorado bronce. | La sombra no cae en el ojo y el delineado sigue la línea de pestañas. |
| Mejillas | Rose gold (apple) y Dorado bronce (high). | El rubor queda en el lugar del placement. |
| Piel | Gótico negro (contorno) y Dorado bronce (iluminador). | El contorno queda bajo el pómulo; el iluminador, arriba del pómulo y en el puente de la nariz; no tapan cejas, ojos ni labios. |
| Perfil | Girar la cabeza ~60°. | Nada se pinta fuera de la cara. |
| Pestañas | Ojos abiertos, cerrados y mirando hacia arriba, con cada preset. | Salen de la línea de pestañas sin flotar ni pintar el ojo. |
| Efectos | Dorado bronce (glitter en párpados) y Mocha (sheen en mejillas y nariz); zona "Ojos" y "Mejillas". | El glitter titila en el párpado; el sheen aclara apenas pómulos y nariz. |
| Respaldo | `--dart-define=AR_RENDERER=painter` | El Espejo muestra la cámara normal con el aviso. |

### Resultados

| Fecha | Render fps | Tracker Hz | Notas |
|---|---|---|---|
| 2026-10-12 | 29 (emulador, sin cara) | — | Los programas de cara y ojos compilan y enlazan en el driver del emulador, también después de los arreglos de §8. El filtro de prueba nuevo y el respaldo (`AR_RENDERER=painter`) funcionan. **Falta medir en el E20 con cara.** |
| 2026-10-12 | 28 | 14 (19–20 ms) | **E20 con cara**, look completo con cada preset: el render no bajó respecto de solo labios. Sombras, delineado y labios caen en su lugar y no pintan el ojo, tampoco con un ojo cerrado. Base, rubor, contorno e iluminador se ven sutiles con las opacidades de los presets. **Problemas** (capturas ampliadas): el wing salía como un gancho hacia abajo y las sombras tenían el borde superior duro. Corregido: wing sobre la prolongación del párpado inferior, sin tapa en el ángulo (§3); borde del párpado más difuminado (`tFeather` 0,1 → 0,3); rubor "high" más alto, hacia el pómulo. **Falta confirmar en el E20.** |
| 2026-10-13 | 28 | 14 (19–20 ms) | **E20 con cara, P6 y P6b** (todos los presets y "Rojo + delineado"): el render no bajó con pestañas y efectos. El wing ya sale hacia afuera y arriba, pero queda un **piquito hacia abajo en el ángulo**, más grande de perfil. Las **pestañas parecen un peine**. El **delineado de labios** sigue el borde, también de perfil. **Con la mano sobre la boca, el labial se pinta encima de los dedos.** Corregido en P7: el ángulo del wing (§3) y las pestañas irregulares (§9). La oclusión está en `LIPS.md`. **Falta confirmar en el E20.** |

## 8. Revisiones de cierre (`perf-auditor` y `shader-reviewer`, 2026-10-12)

No hubo hallazgos críticos:
- no hay allocations por frame;
- no hay JNI por frame;
- el mutex solo se toma cuando cambia la receta;
- `releaseGl` libera todo;
- el estado GL queda limpio entre pasadas;
- las varyings y los rangos de los uniforms son correctos;
- la matemática coincide con la referencia Python.

**Corregido:**

- **Desvanecido por orientación propio de cara y ojos** (`kFaceFacingFadeStart/End` = −0,15 / 0,1). Con el rango de los labios pasaba esto:
  - de frente, la mandíbula y las sienes perdían hasta un 30 % del contorno;
  - con la cabeza girada 30°, el pómulo y el rubor del lado lejano desaparecían aunque se ven.

  Lo confirmé con las normales de la malla.
- **La cámara se lee después de la salida temprana** en `face.frag` y `eyes.frag`. La textura externa es la lectura cara y la pasada de cara cubre toda la cara aunque la receta tenga solo rubor.
- **`layerOver` exacto:** si la mezcla en OKLab oscurece más que la cobertura (un delineado negro), la cobertura efectiva sube lo justo. Antes se recortaba y aclaraba el borde. Tiene test en Python.
- **Borde del delineado de al menos ~1,5 px** (`fwidth`): con poco grosor medía menos de un píxel y titilaba.
- **Wing corto:** arranca opaco.
- **Destellos del shimmer:** distintos en cada ojo; antes se espejaban.
- **`keep` en highp:** con fp16 el borde exterior de las máscaras quedaba sin cobertura.
- **`SHADING_MAX` y `SHINE_SHADING_*`:** viven una sola vez, en `color.glsl`.

**Queda para medir en el E20 antes de tocar.** Palancas en orden, si el render baja de 24 fps con "Todo":

1. **Resolución del compositor:** `kMaxPreviewLongSide/ShortSide` de 1280×720 a 960×540. Saca ~44 % de los fragmentos de todas las pasadas.
2. **Gamut:** `GAMUT_STEPS` de 6 a 4, o bajar `SHADING_MAX` en la cara. En los reflejos, la croma escalada sale de gamut y paga la bisección.
3. **Rápida:** bajar `kTrackerMaxHz` a 15 (la GPU es una sola y la comparten render y tracker).
4. **Más trabajo:**
   - IBOs por capa: hoy la pasada de cara rasteriza toda la cara aunque la receta tenga solo rubor.
   - Framebuffer fetch (ARM/EXT) para no releer la cámara en cada pasada.
   - Mapa de cara en RGBA8 en lugar de RGB8.

Estimación sin medir del `perf-auditor`: la pasada de cara cuesta unos 3–6 ms de GPU en el E20, los ojos 0,5–1 ms y los labios 0,2–0,4 ms.

## 9. Pestañas y efectos (P6)

### Pestañas (`eyes.frag`, última capa de los ojos)

**Mapa `kEyeMapC`** (RGBA8 del rectángulo del ojo). Para cada línea de pestañas, superior e inferior, guarda:
- la posición a lo largo de la línea, de 0 en el ángulo externo a 1 en el lagrimal;
- la altura hacia afuera del ojo, normalizada por `kLashMaxLengthUv` (~7 mm) o por `kLowerLashMaxLengthUv`.

Altura 1 significa "sin pestañas": dentro del ojo o lejos de la línea.

**Hebras procedurales:**
- En coordenadas de la línea, `x = (s + curl·h²·(1,2 − 1,6·s)) · N`; cada celda de `x` es una hebra.
- Cada hebra:
  - tiene un largo propio, `length × (0,45 + 0,55 · hash)`, más corto hacia el lagrimal;
  - se afina hacia la punta, con el borde antialiasado con `fwidth`;
  - se inclina hacia afuera en el ángulo externo y un poco hacia adentro en el lagrimal;
  - además se inclina hacia un lado propio, más cerca de la punta (`LASH_LEAN`). Las vecinas se juntan o se separan como mechones: en el E20 (P6) se veían como un peine, todas paralelas y equidistantes.
- Posición, largo e inclinación usan tres hash independientes; si compartieran uno, las más largas serían siempre las corridas hacia el mismo lado.
- **Raíz:** se oscurece según `volume`.
- **Inferiores:** menos hebras, más finas, menos inclinadas y con `kLowerLashOpacity` de opacidad.
- **Color:** fijo, `kLashColor`, un negro de máscara de pestañas: la receta no trae color.
- **Parámetros:**
  - `volume` → cantidad de hebras (`kLashCount*`), ancho (`kLashWidth*`) y raíz;
  - `length` → `kLashLength*`.
- **Costo:** con `uLashAmount = 0` no se calcula nada (rama uniforme).

### Efectos (lista cerrada, informe §10.8)

| Efecto | `cheeks_nose` / `full_face` | `eyes` | `lips` |
|---|---|---|---|
| Pecas | Pasada de cara, variante `EFFECTS`: un punto por celda (presencia, centro y radio por hash), color = piel del píxel × (0,74, 1,2, 1,35) en OKLab, capa después de la base | — | — |
| Glitter | Destellos por celda que cambian con el tiempo (`kGlitterDensity*`, `kGlitterSparkle`) | Destellos sobre párpado y pliegue (variante `SHIMMER`) | Destellos del labial (variante `SHIMMER`) |
| Sheen | Aclarado relativo de la luz (`× (1 + kSheenGain)`) solo donde la piel ya está más iluminada que la media | Ídem sobre párpado y pliegue | Más brillo del labial (`kLipSheenGloss`) |

- **Máscaras de región:**
  - `cheeks_nose`: canal A del mapa de cara (ahora RGBA8): mejillas altas y puente de la nariz.
  - `full_face`: la piel.
  - `eyes`: párpado y pliegue.
  - `lips`: la máscara del labio.
- **Región por defecto:** sin región, Kotlin (`EffectParams`) y Dart (`effectZone`) usan la misma regla: glitter en los ojos; sheen y pecas en mejillas y nariz.
- **Zonas del filtro de prueba:** cada efecto se muestra con la zona de su región.
- **Calibración:** dos problemas vistos en la grilla.
  - Un sheen aditivo dejaba un velo gris en piel oscura. Por eso es relativo.
  - Las pecas con un corrimiento de croma fijo salían naranjas en piel oscura. Por eso el color es proporcional a la piel.

### Revisiones de cierre de P6 (`perf-auditor` y `shader-reviewer`, 2026-10-13)

No hubo hallazgos críticos.

**Rendimiento, sin cambio visual:**
- **Pecas y glitter:** se calculan solo si están activos (ramas por uniform).
- **Hebras:** solo donde hay pestañas (la mayor parte de la zona de ojos no tiene).
- **Pestañas inferiores:** solo si tienen opacidad.
- **Estimación sin medir:** pestañas 1–1,5 ms de GPU en el E20 y efectos de cara 2–3 ms.

**Corrección:**
- **Lado de la cara `flat`:** los vértices de la línea media tienen u ~0,4999 o ~0,5001. Interpolado, el lado de un triángulo que los toca daba valores intermedios: semillas de hash no enteras, con pecas y destellos fantasma que parpadean en nariz, frente y mentón.
- **`smoothstep` siempre con bordes ordenados y distintos:**
  - la falta de wing pasa por una rama por uniform (`smoothstep(0, 0, x)` no está definido);
  - el largo de las hebras usa `1 − smoothstep(0,6, 1, s)`.
- **Coordenadas de las hebras en highp:** en fp16 tenían pasos de 0,03 hebras.
- **Antialiasado:** `fwidth` de hebras y pecas con piso (1e-3) y techo (0,5).
- **Pecas sobre la base:** toman el color de la piel ya maquillada.

**Queda para medir en el E20 antes de tocar:**
- **Pecas casi subpíxel:** con la cara a ~350 px, cada punto mide ~1 px. Si centellean, se bajan las `FRECKLE_CELLS`.
- **Costo de una pasada solo con efectos:** lee la cámara en toda su zona aunque el destello de la celda sea 0.
- **Palancas en orden:**
  1. reemplazar el `pow` de las hebras por un polinomio;
  2. `mediump` en el final de `lashStrands`;
  3. menos hebras como máximo;
  4. hornear las hebras en una textura.

## 10. Limitaciones conocidas

- **Delineado de labios:** ningún preset lo usa. Para verlo en el teléfono, el arnés (`main_tracker.dart`) suma la opción "Rojo + delineado", que es una receta de prueba (P6b, `LIPS.md`).
- **Pestañas en 2D:** se pintan sobre la piel del párpado. De perfil o mirando muy abajo no se ven como hebras que salen de la cara: eso necesita geometría propia (fase 2).
- **Cuantización:** la posición a lo largo de la línea está cuantizada a 8 bits en el mapa. Con ~30 hebras suma un poco de irregularidad, que no molesta: las hebras ya son irregulares a propósito (§9).
- **Oclusión:** igual que en los labios, una mano sobre la cara se pinta encima. Es la oclusión de §5.6 (fase 2).
- **Referencia de L:** la L de referencia es la de las mejillas. En los párpados, que suelen estar más oscuros, la sombra queda un poco más oscura que la muestra. Es lo que pasa con una sombra real.
- **Formas fijas:** las regiones son las mismas para todas las caras, salvo lo que deforma la malla. Ajustar formas por persona (párpado encapotado, por ejemplo) queda para la fase de calidad.

## 11. Adaptación al color de la luz (P7)

El motor ya adaptaba la luminosidad: el sombreado es relativo a la L medida del labio y de la piel. Lo que no adaptaba era el color de la luz. En el E20, con una imagen cálida, el rojo clásico salía coral y el maquillaje quedaba "neutro" encima de una escena tibia, como pegado.

**Medición** (`scene_pass.{h,cpp}`, hilo de render):
- Cada ~0,5 s se dibuja el frame entero en un FBO de 16×16, con los shaders del recorte del tracker y 4×4 lecturas por píxel (4096 muestras).
- La lectura es asíncrona, con PBO y fence como `CropPass`, y no bloquea el render.
- Todo se crea en `init()`.

**Ganancia** (`scene_light.{h,cpp}`, sin GL, tests de host):
- **Gray-world:** media en RGB lineal.
- **Píxeles que no cuentan:**
  - quemados o casi negros;
  - el rectángulo de la cara más un 15 %, porque la piel es cálida y, con la cara cerca, el gray-world la tomaba por el color de la luz;
  - si queda menos del 25 % del cuadro, no se actualiza.
- **Fórmula:** `ganancia = (media / gris)^0,5`, recortada por canal a [0,85, 1,18] y normalizada a luminancia 1, porque la L ya la adapta el sombreado. Se suaviza con un EMA de ~1 s.

**Aplicación** (`Renderer::adaptRecipeColors`):
- Cada color de la receta se convierte de OKLab a lineal, se multiplica por la ganancia y se vuelve a OKLab: labial, delineado de labios, capas de cara, sombras, delineado y pestañas.
- Se recalcula solo cuando cambia la ganancia (más de 0,004), la receta o la opción.
- Los shaders no cambian.

**Comparación A/B:** `setRenderOptions(lightAdaptation:)` e `IMakeupRenderer.setLightAdaptation`. En el arnés está el chip "Luz adaptada", prendido por defecto.

**Referencia y calibración:**
- `scene_gain` y `adapt_oklab` en `face_shading.py`.
- La grilla suma dos filas, piel media con luz cálida y con luz fría, con el maquillaje adaptado.

**Limitaciones:**
- Gray-world se equivoca con escenas dominadas por un color, como una pared o un sillón de un solo color. Por eso el grado es 0,5 y la ganancia tiene tope.
- **Falta comparar en el E20** con el chip prendido y apagado, con luz cálida y fría.

### Revisiones de cierre de P7 (2026-10-13)

`perf-auditor` y `shader-reviewer` no encontraron hallazgos críticos. Se aplicó:
- **`lips.frag`:** salida temprana también después de la oclusión. Con la mano entera fuera del labial, el píxel queda exactamente como la cámara. Antes, `layerOver` con cobertura 0 dejaba el ruido del ida y vuelta de color, y no coincidía con `lip_shading.py`.
- **Pestañas:** el corrimiento de la base bajó de ±0,15 a ±0,12, para dejar margen al antialiasado antes del borde de la celda. El rango de `uLashParams.z` quedó documentado en [0, 0,32].
- **Pasada de escena:**
  - corre solo con la adaptación prendida, con cara y con maquillaje que adaptar. Cada lectura cierra un render pass chico en Mali, y sin cara la piel entraba en el gray-world;
  - LUT sRGB→lineal en lugar de `pow` por píxel;
  - al cambiar la receta, los colores se adaptan antes de decidir qué se dibuja (antes había un frame de atraso).

**Sin cambios, hasta tener números del E20:** el costo de las hebras (~60 ALU por píxel de pestaña, menos del 1 % del frame) y el de la oclusión (~15 ALU, solo con la compuerta prendida).

## 12. Iris: lentes de contacto de color (fase 4)

Receta: `eyes.iris: {color, opacity}`, opcional (cambio aditivo al esquema; las recetas viejas siguen valiendo). El LLM lo usa solo si se pide color de ojos o de lentes (`functions/src/prompt.ts`).

**Sin modelo nuevo.** FaceMesh-V2 ya devuelve 478 puntos: los 10 últimos son el iris (centros 468 y 473, cada uno con 4 puntos del anillo). El tracker los filtra igual que el resto.

**Geometría y párpados.** La pasada dibuja solo los 28 triángulos de la malla canónica que tapan las aberturas de los ojos (`mesh::kEyeOpeningTriangles`, generados por `gen_face_maps.py`). Lo que queda fuera de la abertura no se toca: los párpados recortan el iris solos, también al parpadear (los triángulos colapsan).

**Por frame:** `irisEllipses` (`face_style.cpp`) arma en CPU la elipse de cada iris con los semiejes del anillo, u = (p1 − p3)/2 y v = (p2 − p4)/2, y sube su centro y la inversa de [u v] (`mat2`). Con el ojo girado el iris se ve achatado y con la cabeza inclinada, rotado: un círculo de radio medio teñía una franja de esclera a los costados (revisión de shaders). Si la media geométrica de los semiejes es menor que `kIrisMinRadiusPx` o algo no es finito, no se dibuja. Sin allocations ni cruces JNI.

**Sombreado (`iris.frag`, referencia `tools/makeup/iris_shading.py`):**
- r = |inversa · (p − centro)|: 1 en el anillo (el iris más cercano de los dos).
- Máscara: sin color en la pupila (r < `kIrisPupil` 0,38, con borde) ni fuera del iris (borde de ±0,1 radios). Los bordes miden al menos 1,5 px de pantalla (`fwidth`): con iris de ~5 px de radio titilaban.
- El color sigue la textura de la cámara: `s = min(max(L/kIrisRefL, 0,45 + 0,5 · L/kIrisRefL), 1,5)`. El piso es suave: un iris oscuro sube para que el color se note, pero una fibra más oscura sigue siendo más oscura (con un `clamp` duro quedaba plano, como un sticker).
- Pupila y sombras muy oscuras (L OKLab < 0,08–0,14): el color se apaga. Un iris castaño oscuro a la sombra del párpado (L ~0,16–0,21) se tiñe igual.
- Anillo limbal: desde r = 0,72 la L baja hasta un 35 % en el borde, como en los lentes reales.
- Reflejos (L del píxel > 0,72–0,86): se conservan.
- Mezcla en OKLab y `layerOver`, como las demás capas; se adapta a la luz de la escena (P7).
- 1 lectura de textura, y solo dentro del disco (la esclera sale antes).

**Revisiones de cierre (2026-10-15):** `perf-auditor` sin hallazgos (sin allocations ni JNI por frame; 28 triángulos, 1 lectura). `shader-reviewer`: elipse en lugar de círculo, freno por oscuridad y piso suave, borde mínimo en px, precisión y documentación de uniforms y `static_assert` de los bordes; todo aplicado. No se cambió el `fragColor = vec4(0)` de la salida temprana por `discard` (en Mali puede apagar early-Z).

**Studio:** capa "Iris (lentes de color)" en el editor (`RecipeLayer.iris`). El QA no la evalúa: no va sobre la piel. El análisis "Desde foto" no la mide (las fotos de referencia casi nunca tienen lentes).

**Para probar en el E20:** arnés del tracker → opción "Iris azul". Revisar que el color no se salga de la abertura al mirar a los costados, al parpadear y con la cabeza girada, y que el reflejo de la luz quede blanco.

## 13. Párpado inferior y corrector de ojeras (2026-12-02)

Receta (cambio aditivo a `makeup-recipe/2`; las recetas viejas siguen valiendo): región de sombra `lower_lid` y `skin.concealer: {color, opacity}`.

**Mapas** (`gen_face_maps.py`, parámetros `eyeMap.lowerLid` y `faceMap.concealer` de `face.json`; vistas previas en `img/eye_maps.png`, último panel, y `img/face_maps.png`, último panel):
- **Párpado inferior** (canal R de `kEyeMapD`, en la grilla de los ojos; hasta §14 era un R8 propio): banda bajo la línea de pestañas inferior, de `depthInner` (0,005 UV) en el lagrimal a `depthOuter` (0,013) en el ángulo externo, como un ahumado inferior. Se apaga antes del lagrimal y no entra en la abertura.
- **Corrector** (`kFaceMapConcealer`, R8 en la grilla de la cara): la ojera, entre la línea inferior del ojo y el borde de la mejilla (landmarks 117–121 y 128). Más fuerte hacia el lagrimal (`outerFade`) y recortado por la piel. Baja hasta v ≈ 0,52, fuera del rectángulo de los ojos: por eso va en la pasada de cara.
- No había canales libres: los dos son texturas nuevas (unidades 6 y 7), cada una leída solo si la receta la usa (rama por uniform).

**Sombreado:**
- **Párpado inferior:** una región más del selector de sombras (`uShadowLowerLid`), con los mismos slots, acabados y modelo de color.
- **Corrector:** capa después de la base. Su color se sombrea con `s_c = mix(s, max(s, 1), a · kConcealerShadingLift)` (0,7): la ojera, más oscura que la piel media (s < 1), sube hacia la luz de la piel; donde la piel ya está más iluminada no cambia nada. Sin ese levante el corrector copiaría la sombra de la ojera en vez de taparla. Referencia en `face_shading.py` (`Layer.shading_lift`, tests `ConcealerTest`).

**Calibración** (`img/face_calibration.png`): la cara sintética ahora tiene ojeras leves (la luz baja 12 % en la zona del corrector). La última columna es "Natural" con un corrector un tono más claro que la piel de cada fila: tapa la ojera en los 5 tonos y con luz cálida y fría. Un corrector de color fijo (#E9C9AE) quedaba como un parche claro y grisáceo en pieles profundas. Por eso **ningún preset trae corrector**, igual que la base: se elige en el editor. El QA del Studio lo marca "calcáreo" en piel profunda, como a la base y al iluminador. Gótico y Glam dorado suman párpado inferior.

**Revisiones de cierre (2026-12-02):**
- `perf-auditor`: sin allocations ni cruces JNI por frame; las dos texturas son RAII y se liberan con las demás. Aplicado: los binds de las unidades 6 y 7 se saltean si la receta no usa esos mapas. No aplicado: `reserve` de las muestras del analizador (mismo patrón que las otras regiones, fuera del hilo de render).
- `shader-reviewer`: lecturas dentro de ramas por uniform válidas en GLES 3.00, conteo de lecturas y precisión correctos. Aplicado: rangos de los uniforms OKLab en los encabezados, nombres de la fórmula de `eyes.frag` y el selector del párpado inferior apagado en un slot sin opacidad (no se lee su mapa por nada).

**Pendiente en el E20:**
- fps con el protocolo de §7 (las dos lecturas nuevas son solo con la receta que las usa);
- la forma de las dos máscaras en una cara real, en especial el borde de la ojera hacia la mejilla;
- `kConcealerShadingLift`.

## 14. Cejas (2026-12-03)

`eyes.brows: {color, opacity}` ya estaba en el esquema, los presets, el editor, la guía y el análisis de foto; ahora el motor lo dibuja. Sin cambios de esquema.

**Mapa:** las cejas caen dentro del rectángulo del mapa de ojos (u 0,23–0,45, v 0,69–0,74), así que van en la pasada de ojos. El mapa del párpado inferior pasó de R8 a RG8 (`kEyeMapD`): G = cejas. No hay textura nueva: con párpado inferior y cejas es la misma lectura. Forma (`eyeMap.brows` de `face.json`; vista previa en `img/eye_maps.png`, último panel, en verde):
- polígono `browUpper` + `browLower` suavizado, borde de ±`feather` (0,004 UV);
- cabeza (lado del lagrimal) más suave: baja a `headAmount` (0,5) en el último `headRamp` (35 %), como un "ombré";
- cola afinada en el primer `tailFeather` (12 %).

**Sombreado: solo oscurece.** `L = min(L_producto · clamp(s, kBrowShadingMin, 1), L_actual)`, ab del producto, mezclado con la opacidad. La piel entre los pelos se rellena con el color; los pelos, más oscuros que el producto, conservan su luz (la textura) y solo toman el tono. Nunca aclara: en piel profunda con cejas oscuras casi no cambia nada, sin el gris de un producto claro. El sombreado de las sombras (`color · s`) no sirve acá: sobre el pelo s ≈ 0,4 y la ceja saldría casi negra. `kBrowShadingMin` (0,75, `engine_config.h`) deja que el relleno baje en el lado en sombra. Va después de las sombras (el hueso de la ceja queda debajo) y antes del delineado. Referencia en `face_shading.py` (`Layer.darken_floor`, tests `BrowTest`).

**Calibración** (`img/face_calibration.png`): la ceja sintética ahora es rala (pelo en ~60 % de los píxeles). Con los presets (opacidad 0,3–0,6) el relleno se ve en piel clara y media; Gótico, la más densa.

**"Desde foto" no copia las cejas:** la medida (`kLookBrows`) es la ceja natural de la foto, no producto; copiarla impondría el color de pelo de otra persona (mismo criterio que la base y el corrector).

**Pendiente en el E20:**
- forma y ombré sobre cejas reales, de frente y de perfil (los landmarks de la ceja del tracker);
- fps con el protocolo de §7: los looks sin párpado inferior suman la lectura del mapa D (todos los presets traen cejas);
- `kBrowShadingMin` y, si quedan fuertes, las opacidades de los presets.

## 15. Destellos de color, duocromo (2026-12-03)

Receta (cambio aditivo a `makeup-recipe/2`): `sparkleColor` (#RRGGBB, opcional) en las sombras, en `lips` y en los efectos. Solo se ve donde hay destellos: sombras y labial con acabado `shimmer`, y el efecto `glitter`. En el resto se ignora. Sin el campo, los destellos siguen blancos.

- **Color:** `sparkleRgb` (face_style.cpp) pasa el sRGB a lineal y lo normaliza a canal máximo 1. La intensidad sigue siendo la del destello (`kShadowShimmerSparkle`, `kGlitterSparkle`, `kLipsSparkle`) y el color solo da el tono. Un color negro (canal < `kSparkleColorMinPeak`) cuenta como blanco.
- **Shaders:** el brillo de `eyes.frag` pasa a ser `vec3`. Cada slot suma el satinado (blanco) más `destello · intensidad · color`, y `mixLayer` tapa el brillo de abajo con la cobertura de cada capa, igual que antes. El glitter de ojos usa `uGlitterColor`. En `face.frag` el glitter de cara suma `uGlitterColor`, mientras el iluminador sigue blanco. En `lips.frag` los destellos usan `uSparkleColor` y el brillo del labial sigue blanco. Son uniforms nuevos, sin lecturas de textura.
- **Varios glitter en la misma pasada:** gana el más brillante, con su color. En los labios, igual entre el acabado shimmer y el glitter.
- **Plataformas:** un setter aparte, `setSparkleColor(target, slot, color)` (JNI `nativeSetSparkleColor`, C `makeup_set_sparkle_color`). Se combina con los estilos en `commitRecipe`, así no hubo que tocar las firmas de labial, sombra y efecto, y no depende del orden de las llamadas.
- **Editor:** una fila "Destellos: …" por cada capa con destellos, con su color y un botón que los vuelve a blancos.
- **Preset:** Glam dorado lleva destellos dorados en el párpado, el lagrimal y el glitter.
- **Referencia:** `lip_shading.py` (`sparkle_rgb`, `shade(sparkle_color=…)`, test `test_destellos_de_color`). Las grillas no simulan los destellos de ojos (son por celda y en movimiento).
