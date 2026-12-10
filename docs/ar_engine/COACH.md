# Guía de maquillaje en vivo (2026-10-20)

Pedido de la clienta: mientras la usuaria se maquilla de verdad, la app compara su cara con el look elegido y le dice qué hacer. Por ejemplo: "falta color en los labios", "el delineado quedó corto", "bajá el rubor".

## Qué hace (v1)

- **Entrada:** catálogo → look → espejo con el look → **"Guíame"**. También desde el ícono de cámara del paso a paso.
  - La guía reemplaza a la cámara: una sola sesión. El motor admite una sola, así que "Guíame" primero suelta la cámara del espejo (desmonta la vista; su dispose manda el stop) y recién en el frame siguiente abre la guía. Antes la guía arrancaba durante la transición, con la sesión del espejo todavía abierta: el motor respondía `already_started` y la guía decía que el maquillaje en vivo no estaba disponible.
- **Inicio:** tarjeta "Antes de empezar".
  - **Tomar referencia** (cara lavada, 2 muestras) o **Saltear**.
  - Con referencia, el color natural de labios, rubor y párpados es el de la usuaria. Sin ella se estima desde la piel con la misma luz; los labios quedan aproximados.
- **En marcha:**
  - La cámara muestra la cara real, sin maquillaje virtual.
  - Cada ~1,5 s se toma una muestra.
  - Arriba, una ficha por fase en una fila desplazable: ✓ bien, ↑ falta, ↓ sobra, paleta = tono, ? no se ve, ✓ hueco = hecha a mano.
  - Abajo, la indicación de la fase en foco, que también se dice en voz alta.
  - "Mantené para ver el look" pone el look virtual encima mientras se aprieta.
- **Fases, en orden de aplicación** (pedido de la clienta, 2026-11-03: todas, no solo ojos, rubor y labios). Ver §"Todas las fases".
- **Voz:** TextToSpeech de Android dentro del plugin (`CoachVoice.kt`), sin dependencias nuevas.
  - Cada indicación corta la anterior. Dice el mismo texto que la pantalla, en el idioma de la app.
  - Los avisos de una muestra inválida (sin cara, lejos, sin luz) solo se muestran: no se dicen ni cortan la indicación en curso, y al volver la cara la misma indicación no se repite antes de 6 s.
  - Botón para silenciar; al reactivar la voz se dice la indicación en pantalla (salvo "Listo", que se dice una sola vez).
  - Si el teléfono no tiene voz para el idioma, se avisa una vez y queda solo el texto. Mientras el TextToSpeech arranca, la respuesta del primer pedido espera a saber si hay voz, así el aviso sale con la primera indicación.
  - Al pausar la app o salir (atrás) la voz se calla en el acto y la muestra en vuelo se descarta; al cerrar se libera el TextToSpeech.
  - El manifest del plugin declara la consulta del servicio de voz (`<queries>`), obligatoria desde Android 11.
- **Sin motor (pasos del look):** si el motor no puede abrir la cámara, la guía no queda en un aviso: muestra los pasos del look en el mismo orden de zonas, con el color de la receta y cuánto aplicar (suave, media o cubriente según la opacidad; delineado fino, medio o grueso y con o sin cola; umbrales `stepLightBelow`/`stepStrongFrom` en `CoachPolicy`). "Hecho" avanza y dice el paso siguiente en voz alta; se puede volver o tocar un paso. Sale de la receta (`CoachStep.fromTarget`): no mide nada, no usa IA ni red.
- **Privacidad:** el recorte de la cara vive en memoria nativa, se mide y se descarta. No se guarda ni se sube ninguna imagen; solo salen números.

## Todas las fases (2026-11-03)

| # | Fase (`CoachZone`) | Sale de | Cómo se verifica |
|---|---|---|---|
| 1 | Primer (`primer`) | fija | manual |
| 2 | Base (`foundation`) | `skin.foundation` (cobertura como opacidad) | medida con referencia: `skin` actual contra `baseline.skin`; sin referencia, manual |
| 3 | Corrector (`concealer`) | fija | manual |
| 4 | Cejas (`brows`) | `eyes.brows` (nuevo en el esquema) | medida con referencia: ceja actual contra la natural; sin referencia, manual |
| 5–9 | Sombras | `eyes.shadow` | medida |
| 10 | Delineado | `eyes.liner` | medida (grosor y cola) |
| 11 | Máscara de pestañas (`lashes`) | `eyes.lashes` | manual: sin color en la receta y a 720p no se mide; las capas salen del volumen |
| 12 | Contorno (`contour`) | `skin.contour` | medida |
| 13 | Rubor | `cheeks` | medida |
| 14 | Iluminador (`highlight`) | `skin.highlight` | medida |
| 15–16 | Delineado de labios, labios | `lips` | medida |
| 17 | Sellado (`setting`) | fija | manual |

- **Fijas** (primer, corrector, sellado): en todo look con piel u ojos; un look de labial solo no las pide.
- **Iris:** queda fuera. Son lentes de contacto, no un paso de maquillaje.
- **Cómo avanza (`CoachSession.focus`):**
  - La guía va fase por fase. Una medida pasa sola cuando queda bien; una manual dice qué aplicar (texto y voz, con la muestra de color si tiene) y espera **"Hecho"**.
  - Un paso manual se dice una sola vez (no cada 6 s) y sigue en pantalla aunque la mano tape la cara.
  - Una medida todavía sin medir, o que no se ve, no frena a las medidas siguientes (se miden todas a la vez). Sí frena a las manuales: el sellado no se pide antes de saber cómo quedaron los labios.
  - Si lo que queda no se ve, la indicación nombra esa zona ("Labios: no se ve bien…").
- **"Pasar":** botón en toda zona medida que no está bien, incluida la que no se ve (por ejemplo, con anteojos). Existe porque contorno, iluminador y cejas no están calibrados en el E20 y la guía no tiene que trabarse.
- **Medidas nuevas** (`look_analysis.h`, al final del layout; los índices viejos no se mueven):
  - `kLookContour` y `kLookHighlight`: máscaras G y B del mapa de cara, del lado con más maquillaje.
  - `kLookBrows`: el polígono de los landmarks de la ceja (`browUpper` + `browLower` de `tools/uv_masks/face.json`) sobre la misma grilla. No hay mapa UV de cejas: lo agrega la rama del render de cejas.
- **Máscaras suaves:** la mediana de la máscara del contorno (G ≥ 0,5) es 0,64 y la del iluminador 0,78. Un contorno bien puesto deja ~0,64 de su opacidad donde se mide, así que la cantidad esperada es opacidad × `contourMaskStrength`/`highlightMaskStrength` (`CoachPolicy`). El iluminador usa `lumaFollow` 0,4, como el motor.
- **Bases:**
  - contorno e iluminador, sobre la piel actual junto al rubor (ya con la base);
  - base y cejas, sobre la referencia.
- **Render de cejas:** el motor dibuja `eyes.brows` desde 2026-12-03 (FACE.md §14), así que "Mantené para ver el look" ya muestra las cejas. La medida sigue usando el polígono de los landmarks (`kLookBrows`), no el mapa del render.

## Cómo mide

### Muestra en vivo (motor)

1. **Pedido:** Dart `MakeupEngine.sampleLiveLook()` → Kotlin `EngineSession.sampleLiveLook()` (hilo de fondo) → `nativeLookSampleRequest`.
2. **Recorte (hilo de render, `Renderer::runLookSample`):**
   - en el próximo frame con la cara entera (fundido en 1), recorta el ROI de los landmarks (×`kLookSampleRoiScale`) a `kLookSampleSize`² RGBA;
   - usa el mismo shader de recorte y la lectura asíncrona con PBO y fence (`LookSamplePass`);
   - pasa los landmarks a px del recorte.
   - Sin allocations: los buffers se crean con el Renderer y el estado es atómico (idle → requested → inFlight → ready → idle).
3. **Medición (hilo del analizador):** `nativeLookSampleTake` mide con `analyzeLiveSample`, que es el `analyzeLook` de "Desde foto", con los landmarks del tracker en lugar de correr los modelos otra vez.
   - La distancia entre ojos vuelve en **px de cámara**: el recorte normaliza el tamaño de la cara, y es la de cámara la que dice si está lejos.
   - Si en 1,5 s no hubo cara, vuelve null ("Mirá de frente").
4. **Concurrencia:** `nativeDestroy` y cada medición van bajo el mismo lock en `EngineSession`.

### Comparación (`lib/features/coach/domain/coach.dart`, Dart puro)

**Modelo del motor para pintar una capa:** `base + t · (color − base)`, con la L escalada por `lumaFollow`.
- Se despeja la `t` que mejor explica lo observado (proyección, recortada a [0; 1,5]).
- Si ni la mejor `t` se parece (ΔE > `toneTolerance`), el tono no es el del look:
  - más oscuro o más claro si domina la L;
  - otro tono si domina la croma.
- Si no, compara `t` con la opacidad de la receta: por debajo de 1 − `amountLow` **falta**; por encima de 1 + `amountHigh` **sobra**.

**Delineado:** el grosor y la cola medidos se pasan a unidades de la receta con el mismo mapeo inverso de "Desde foto". Se compara ± `linerThicknessTolerance` y ± `wingTolerance`.

**Estabilidad (`CoachSession`):**
- la primera lectura de una zona vale; para cambiar hacen falta 2 iguales seguidas;
- en foco queda la primera zona que no está bien;
- la misma indicación no se repite antes de 6 s;
- "Listo" se dice una sola vez.
- Sin cara, cara lejos o sin piel de referencia (luz), se avisa y los veredictos no se tocan.

Todos los umbrales están en `CoachPolicy` (`coach_policy.dart`): son **valores iniciales a calibrar en el E20**.

## Guía v2 (2026-12-02)

**Muy intenso / apagado.** Cuando el color no es el del look y domina la croma, se mira el hue en OKLab:
- si está a menos de `hueTolerance` (~20°) del esperado y la croma lo supera en más de `chromaHigh`, el veredicto es `tooVivid` ("quedó muy intenso");
- con el mismo hue y la croma por debajo en más de `chromaLow`, `tooMuted` ("quedó apagado");
- con menos croma que `minChromaForHue` (casi gris) el hue no se mide y queda `otherTone`.

**Consejos.** `coachTipText` (`coach_texts.dart`) da cómo corregir cada indicación, por grupo de zonas (labios, mejillas, sombras, delineado, cejas, base) y veredicto. Se muestra debajo de la indicación y la voz lo dice después. Con TalkBack, la región en vivo lee los dos. Sin consejo cuando está bien, no se ve, es un aviso de la toma o un paso manual.

**Asimetría izquierda/derecha.**
- El motor ya medía los dos lados de rubor, párpado, contorno, iluminador y cejas y se quedaba con uno. Ahora exporta también el otro, al final del layout de `look_analysis.h` (`kLookCheeksOther`, `kLookLidOther`, `kLookContourOther`, `kLookHighlightOther`, `kLookBrowsOther`) y `kLookBestSides` (bit por región: qué lado es el principal). Los índices viejos no se movieron; el tamaño viaja por la config.
- `CoachEvaluator.balance` proyecta los dos lados sobre el eje del look (como `colorVerdict`). Solo se evalúa si la cantidad de la zona ya está bien, la cara está de frente (`|yawRatio| ≤ maxYawForBalance`) y el otro lado se ve.
- Si la diferencia pasa `asymmetryTolerance` × la cantidad del look + √2 × ruido / contraste, el veredicto es `heavierLeft`/`heavierRight` (el lado de la usuaria con más producto).
- `side0IsUserRight`: el lado 0 de la malla (u < 0,5) tiene el landmark 33, el ojo derecho de la persona en FaceMesh. Vale si el tracker recibe la imagen sin espejar. **A confirmar en el E20** (paso 8 del protocolo); si sale al revés, se invierte esa constante.

**Revisión `perf-auditor` (2026-12-02), cambio del motor:** sin problemas. No agrega allocations (dos arreglos de 2 en el stack), no calcula `robustRegionColor` de más (reutiliza el del otro lado), no hay cruces JNI nuevos y el arreglo de `kLookValueCount` se dimensiona bien en JNI, la muestra en vivo, iOS y Dart. Costo nuevo: 5 bloques de 7 floats por muestra.

**Resumen.** `CoachSession` guarda el primer problema estable de cada zona y las que se pasaron. `CoachSummary` arma, al llegar a "Listo", una tarjeta: bien de entrada, corregido, pasado sin verificar, a mano o pendiente. Tiene el botón "Volver al look".

## Párpado inferior y corrector (2026-12-02)

- **Párpado inferior** (`CoachZone.shadowLowerLid`): zona medida, después de las sombras de arriba en el orden de aplicación. Usa la medida del motor (FACE.md §13, F4_PLAN P12) y entra en el aviso de asimetría (bit 5 de `bestSides`). Textos en el grupo de ojos.
- **Corrector:** sigue siendo un paso manual ("Hecho"). Si la receta trae `skin.concealer`, el paso muestra su color y "suave / media / cubriente", como los demás. Medirlo en vivo queda para cuando se calibre en el E20: la ojera cambia mucho con la luz y sin la referencia de cara lavada no se sabe cuánto había.

## Labial degradé (2026-12-03)

Con `lips.gradient`, la zona de labios sigue comparando el color de la receta, que es el del borde. El centro no se evalúa aparte: con la boca en movimiento la medida del centro es inestable y, si el centro está bien, el borde también suele estarlo. Queda para cuando se calibre la guía en el E20.

## Preguntarle a la IA (2026-12-03)

Con servidor de IA (`AI_SERVER.md`), la barra de la guía suma "Preguntarle a la IA" (VIP). Abre un panel (`coach_ask_sheet.dart`) para escribir o hablar (micrófono en Android, `CoachListener.kt`).

- **Qué recibe Claude** (`_stateForAi`): el look (nombre y pasos) y lo medido en ese momento: instrucción y consejo actuales, veredicto por zona, zonas confirmadas y si hay cámara. Nunca imágenes.
- **La respuesta** se muestra y se dice con la misma voz. Mientras el panel está abierto, la guía no dice sus indicaciones solas, y la voz se calla antes de escuchar.
- **Cuándo no responde:** sin VIP, avisa que es parte del VIP (sin botón ni enlace de compra: el VIP se contrata fuera de la app); con el tope diario (20) o sin red, se avisa y la guía sigue con sus reglas.
- **Rendimiento:** no cambia el loop de muestras: el estado se arma solo al mandar una pregunta.

## Límite conocido: resolución del delineado

- En la cámara frontal a 720p, con la cara a ~30 cm, un delineado fino mide 1–2 px.
- Con los ojos a menos de `minEyeDistanceForLinerPx` (170 px de cámara), la guía dice "Acercate para revisar el delineado" en lugar de opinar.
- En el test de host (`live_look_sample_test.cpp`), un delineado de 0,3 en una cara de ~360 px no se distingue; uno de 0,7 sí.

## Costo

| Qué | Dónde | Costo |
|---|---|---|
| Recorte de la cara | GPU | 512² × 4 lecturas, una vez por muestra |
| Lectura del recorte | GPU → CPU | 1 MB, una vez por muestra |
| Medición | CPU, hilo de fondo | `analyzeLook` + un `StillImage` de 1 MB, una vez por muestra |
| Comparación | Dart | despreciable |

- Mientras la guía corre no se dibuja maquillaje virtual, salvo al apretar "ver el look". El render queda más liviano que el filtro.
- La línea `COACH` en logcat lleva los ms por muestra, la tasa del tracker, los fps, el foco y los veredictos.

## Para probar en el E20

`flutter run --profile -d <id>` → catálogo → un look con ojos (los presets tienen cejas) → **Guíame**.

1. **Referencia:** con la cara lavada, "Tomar referencia".
2. **Labial:**
   - sin labial: tiene que decir que falta;
   - con poco: falta;
   - con la cantidad del look: bien;
   - con un labial de otro color: el tono no es el del look.
3. **Delineado:** acercate a la cámara; probar uno corto y uno largo con cola.
4. **Rubor:** primero apenas, después de más.
5. **Toma:** girar la cara y alejarse; tiene que pedir que mires de frente o te acerques.
6. **Todas las fases** (con referencia):
   - primer → "Hecho"; base; corrector → "Hecho"; cejas; sombras…; máscara → "Hecho"; contorno; rubor; iluminador; labios; sellado → "Hecho";
   - sin referencia, base y cejas también piden "Hecho";
   - contorno, iluminador y cejas: probar sin producto, con poco y con la cantidad del look. Si alguno no llega a "bien" con el look bien puesto, anotá cuál y pasame su línea `COACH`;
   - "Pasar" en una zona que no queda bien tiene que seguir con la siguiente.
8. **Guía v2:**
   - un labial del mismo tono pero mucho más saturado (o un gloss muy pigmentado): "quedó muy intenso"; uno lavado o mezclado con bálsamo: "quedó apagado";
   - rubor bien puesto de **un solo lado**, mirando de frente: tiene que decir "más cargado del lado X", y X tiene que ser tu lado con rubor (si dice el otro, avisame: se invierte `side0IsUserRight`);
   - el mismo rubor con la cara girada: no tiene que hablar de los lados;
   - debajo de cada indicación tiene que aparecer el consejo (💡) y la voz decirlo después;
   - al terminar, la tarjeta de resumen con cada zona y "Volver al look".
9. **Logcat:** pasame las líneas `COACH`, en particular `ms=` (cuánto tarda cada medición) y `hz=` (que el tracker no baje de su tasa). Si alguna indicación no coincide con lo que ves, anotá cuál era y qué tenías puesto: con eso calibro `CoachPolicy`. La línea `COACH` trae también `confirmed=` (lo hecho a mano o pasado); la `PHOTO` del arnés, los colores de `contour`, `highlight` y `brows`.

## Revisión `perf-auditor` (2026-10-20)

No encontró allocations por frame, ni JNI por frame, ni carreras de memoria.

**Aplicado:**
- Sin capas que dibujar (la guía tiene tracker pero no receta), la malla no se sube al VBO.
- La malla suave compara cuadrados en lugar de `hypot` por arista.
- La guía tiene su propio hilo de fondo: esperar la cara no frena los análisis del Studio.
- `setLanguage` del TextToSpeech se llama solo si cambia el idioma.
- La referencia no espera muestras en segundo plano.
- La línea `COACH` no se calcula en release.

**A medir en el E20:**
- costo de `uploadMesh` con la malla suave encendida y apagada;
- fps y temperatura con 4× triángulos y todas las capas;
- p95/p99 del frame durante la guía, sobre todo cuando coinciden el recorte del tracker y la muestra;
- memoria durante la guía (~3 MB entre buffer, PBO e imagen por muestra).

## Calibración con ruido (2026-10-21)

`test/features/coach/domain/coach_calibration_test.dart` recorre los 5 tonos de piel de la grilla de calibración, todos los presets y sus zonas, con el ruido de una medida en vivo (`CoachPolicy.measurementNoise`, ΔE 0,015, en 10 direcciones).

**Qué encontró:** con la tolerancia fija, el look **bien puesto** daba "falta" o "sobra". El caso más claro es el rubor del preset natural sobre piel clara (opacidad baja, contraste 0,05–0,12).
- **Por qué:** el ruido mueve la cantidad estimada hasta ruido / contraste.
- **Arreglo:** la tolerancia de cantidad suma ese margen (`slack`). Con poco contraste entre el look y el natural, la guía pide más evidencia antes de opinar; con mucho, juzga fino.

**Lo que el test garantiza:**
- el look bien puesto da "bien" en todos los casos, con ruido;
- la cara sin maquillaje da "falta" siempre que lo que el look le suma al natural supere 2 × el ruido.

**A calibrar en el E20:** el ruido real. Con la referencia tomada y el maquillaje quieto, la variación de las líneas `COACH` entre muestras da el valor de `measurementNoise`.

## Detalles

- **TalkBack/VoiceOver:** con lector de pantalla activo la guía no usa su voz (se pisarían) y oculta el botón de silenciar. La indicación y el paso actual son regiones en vivo que el lector dice al cambiar (`docs/compliance/ACCESSIBILITY.md` §3.3).
- **Vibración:** corta cuando una zona queda bien y más marcada al terminar (`HapticFeedback` de Flutter, sin dependencias). La usuaria tiene el pincel en la mano y no siempre mira la pantalla.
- **Más entradas:** "Guíame" también desde los looks con IA ("Mis looks").
- **Arnés:** el botón "Guía" de `lib/main_tracker.dart` abre la guía con el look elegido (presets, o las variantes de "Foto"), sin Firebase. Sirve para calibrar en el E20.
