# Pruebas pendientes en el E20 (2026-10-21)

Todo esto está implementado y probado en la PC (tests, compilación). Falta verlo y medirlo en el teléfono. Primero `git pull`.

## 1. Arnés del tracker: precisión (`TRACKER.md` §9–§10)

`flutter run --profile -t lib/main_tracker.dart -d <id>` → botón **Ajuste**.

- **One Euro:** probar 2 o 3 combinaciones de `minCutoff`/`beta`. Por cada una, pasar la línea `TRACK` quieta (`jitter=`) y contar si se siente atraso al girar la cabeza.
- **Chips, de a uno, mirando de cerca labios y delineado:**
  - **Malla suave:** contornos más curvos.
  - **Borde real:** el labial sigue al borde real del labio. Vista previa en `docs/ar_engine/img/lips_edge_preview.png`.
  - **Contorno fino:** el contorno se ajusta al borde; `contour=` en `TRACK`.
- Con cada chip prendido, mirar que `fps=` y `cpuP95=` no cambien.
- Lo que mejore se prende por defecto: `kSmoothMeshDefault`, `kLipEdgeRefineDefault` y `kLipContourDefault` en `engine_config.h`.

## 2. Guía de maquillaje (`COACH.md`)

- **App:** catálogo → look → **Guíame** (también desde el tutorial y "Mis looks").
- **Arnés, sin Firebase:** botón **Guía** con el look elegido.

Qué probar:
1. **Referencia** con la cara lavada.
2. **Labial:** sin, poco, bien, de más y de otro color.
3. **Delineado:** cerca de la cámara, corto y largo.
4. **Rubor:** apenas y de más.
5. **Toma:** girar la cara y alejarse.
6. **Medir:** líneas `COACH` (`ms=`, `hz=`). Con la cara quieta, la variación entre muestras da el ruido real (`CoachPolicy.measurementNoise`).

## 3. Lo de días anteriores

- **Recorrido:** catálogo → filtro → "Ver tutorial"; Espejo de la barra solo cámara; Studio con el panel deslizable.
- **Arranque:** líneas `STARTUP` de 5 arranques en frío.
- **Memoria con el catálogo abierto:** `adb shell dumpsys meminfo com.example.ar_makeup_app`.

## 4. iPhone (cuando haya una Mac)

El Swift del ajuste y de la guía se escribió sin compilador: ver el checklist de `IOS.md`.

## Párpado inferior y corrector (2026-12-02; FACE.md §13, F4_PLAN P12, COACH.md)

- **Render:** Gótico o Glam dorado (traen párpado inferior) y un look con corrector armado en el editor (un tono un poco más claro que tu piel). Mirar la forma de las dos máscaras: la banda bajo las pestañas inferiores y el borde de la ojera hacia la mejilla.
- **fps:** protocolo de `motor_ar_propio.md` §11.5 con esos dos looks contra uno sin ellos (hasta 2 lecturas de textura más).
- **Corrector:** si tapa poco o deja la ojera gris, ajustar `kConcealerShadingLift` (`engine_config.h`, hoy 0,7).
- **Desde foto:** repetir la foto de P8 (verde agua debajo del ojo): tiene que salir `lower_lid`.
- **Guía:** con un look con párpado inferior, que la zona "Párpado inferior" pase a bien al aplicarlo.

## Cejas (2026-12-03; FACE.md §14)

- **Render:** todos los presets traen cejas. Mirar la forma sobre tus cejas, de frente y de perfil: que no se salga del pelo, que la cabeza quede más suave que el arco y la cola afinada.
- **fps:** protocolo de `motor_ar_propio.md` §11.5 con un preset sin párpado inferior (Natural o Rojo clásico) contra `main` antes de este cambio: suma una lectura de textura en la pasada de ojos.
- **Intensidad:** si el relleno queda fuerte o con aspecto de "pintado", bajar las opacidades de los presets. Si en el lado en sombra la ceja queda demasiado oscura, subir `kBrowShadingMin` (`engine_config.h`, hoy 0,75).

## Labial degradé (2026-12-03; LIPS.md §10)

- **Render:** preset "Degradé coral". El centro rojo tiene que quedar sobre la línea de la boca y abrirse hacia el borde sin escalón; con la boca abierta, que el borde interno no se vea manchado.
- **fps:** protocolo de `motor_ar_propio.md` §11.5 con "Degradé coral" contra "Rosado fresco" (mismo acabado sin degradé). No suma lecturas de textura.
- **Spread:** si el centro queda muy angosto o muy ancho, ajustar `GRADIENT_CORE` (`lips.frag`, hoy 0,35) o `gradient.sideFalloff` (`lips.json`, hoy 0,75).
- **Desde foto:** una foto de un labial degradé: tiene que salir `gradient`.

## Destellos de color (2026-12-03; FACE.md §15)

- **Render:** Glam dorado de cerca, con luz de frente: los destellos del párpado y del glitter tienen que verse dorados, no blancos ni amarillo plano. Si se ven apagados, el color normalizado puede necesitar más intensidad (`kShadowShimmerSparkle`, `kGlitterSparkle`).
- **fps:** protocolo de `motor_ar_propio.md` §11.5 con Glam dorado contra `main` antes de este cambio. No suma lecturas de textura; el brillo de ojos pasa de float a vec3.

## Control de edad (2026-12-03; AGE_GUARD.md §7)

- **Sin modelo (hoy):** registrarse y abrir el Espejo: no aparece el consentimiento y el Espejo sigue sin tracker (sin costo nuevo).
- **Con modelo** (después de entrenar): ms por lectura (`makeup_age`), fps del Espejo (tracker prestado ~1,5 s cada 4 s) y de un filtro, escaneo con luz buena y baja, falsos bloqueos de adultas de 20 a 25.

## Bloqueo de la app (2026-12-03; feature `app_lock`)

- Al abrir la app pide la huella, el patrón o el PIN (diálogo del sistema). Cancelar deja la pantalla "App bloqueada" con "Desbloquear".
- Salir menos de 30 s y volver: no pide. Más de 30 s: pide. El diálogo del PIN/patrón no debe pedirse dos veces seguidas.
- Abrir Espejo, un filtro, la Guía o el Studio: pide de nuevo. Cancelar deja "La cámara está bloqueada" y el botón reintenta.
- Configuración de la cuenta → apagar el interruptor pide el desbloqueo; prenderlo no.
- Que siga andando todo lo del motor con `FlutterFragmentActivity` (cámara, FLAG_SECURE: capturas en negro) y que el arranque en frío no empeore (`STARTUP`).
