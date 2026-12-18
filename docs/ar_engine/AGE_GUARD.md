# Control de edad (estimación por cámara)

**Fecha:** 2026-12-03 · **Rama:** `feat/age-guard`

> **No se usa (2026-12-09).** Entrenado y evaluado, el modelo bloqueaba al 31 % de los adultos (al 52 % de 20 a 29 años) y no era parejo entre grupos. Se sacaron el escaneo del registro (`AgeScanScreen`) y la guardia en vivo de `TestFilterView`. La edad sale de la fecha de nacimiento (`AgePolicy`) y el registro pide DNI para que una persona tenga una sola cuenta (`LOCAL_DB.md`, `AI_SERVER.md` §Identidad). Quedan el dominio (`lib/features/age_guard/domain`), el estimador del plugin y las herramientas de `tools/model/age/`, apagados, por si se retoma con un modelo mejor; lo que sigue describe cómo era.

La app es para mayores de 16 (`LEGAL_MINIMUM_AGE`; este control con cámara estimaba menores de 18 y no se usa). Además de la fecha de nacimiento (`AgePolicy`), un modelo estima con la cámara si la persona puede ser menor:

- **en el registro:** consentimiento biométrico y un escaneo de unos segundos;
- **en vivo:** con la cámara abierta (Espejo, filtros, Guía, Studio).

Todo corre en el teléfono. No se guarda la imagen, ni el puntaje, ni ninguna plantilla de la cara: solo se usa el sí o el no en ese momento.

> **Estado:** el circuito está completo, pero **el modelo no está en el repo**: hay que entrenarlo (§2). Sin `age_estimator.tflite` y `age_estimator.json` en los assets del plugin, `estimateAge` responde `no_model` y todo queda apagado. Rige la fecha de nacimiento y no se muestra el consentimiento.

## 1. Por qué un modelo propio

No hay modelos de edad publicados con pesos libres para uso comercial:

- FAHR-FaceAge: CC BY-NC-SA.
- InsightFace: no comercial.
- Los entrenados con UTKFace o IMDB-WIKI: solo investigación.

**FairFace** (Kärkkäinen y Joo, WACV 2021) es CC BY 4.0, que permite uso comercial con atribución. La atribución aparece en "Licencias de terceros" solo si la app trae el modelo (`main.dart`). El set viene balanceado por grupo y trae la edad en rangos: 0-2, 3-9, 10-19, 20-29…

El corte del set más cercano a 18 es **"menor de 20"**. Personas de 18 y 19 cuentan como menores: es el margen de seguridad.

## 2. Entrenar y evaluar (en tu PC; los datos van fuera del repo)

1. Descargar FairFace, versión `padding=0.25` (~550 MB), de github.com/joojs/fairface, a una carpeta **fuera del repo**. Los scripts se niegan a usar una carpeta adentro.
2. Instalar las dependencias: `pip install -r tools/model/requirements.txt` (torch, opencv; ai-edge-torch solo para exportar).
3. Entrenar: `python tools/model/age/train_age.py --data <fairface> --out <salida>`.
   - Por defecto 30 épocas: varias horas en CPU, menos con GPU.
   - Pérdida: entropía cruzada de los 9 rangos + BCE de P(menor de 20).
   - Aumentos de luz y color pensados para la cámara del celular.
4. Elegir el umbral: `python tools/model/age/evaluate_age.py --data <fairface> --weights <salida>/age_float.pt --out <salida>/age_estimator.json`.
   - Es el umbral más alto que bloquea al menos el **95 % de los menores de 20** de la validación.
   - El reporte trae los bloqueados por rango de edad y, por grupo, los menores que pasan y los adultos bloqueados (en total y de 20 a 29).
   - **Leerlo antes de publicar:** si un grupo tiene muchos más adultos bloqueados, el modelo hereda un sesgo.
5. Exportar: `python tools/model/age/export_age.py --weights <salida>/age_float.pt --out <salida>/age_estimator.tflite`.
6. Copiar `age_estimator.tflite` y `age_estimator.json` a `packages/makeup_engine/android/src/main/assets/makeup_engine/models/`.

Los tests con datos sintéticos se corren con `python -m unittest discover -s tools/model/age`. Los de la red se saltean sin torch.

## 3. Motor

- **Muestra:** se reutiliza la de la guía (`LookSamplePass`, 512² RGBA a CPU solo a pedido, nunca por frame).
- **Recorte:** `studio/age_crop.cpp` toma el cuadrado de la caja de landmarks, con 25 % de margen por lado (como el `padding=0.25` de FairFace), y lo lleva bilineal a 112² RGB [0,1].
  - Rechaza caras de menos de 96 px y puntos no finitos.
  - Tests de host en `age_crop_test.cpp`.
- **Constantes** (en `engine_config.h`): `kAgeInputSize`, `kAgeCropMargin`, `kAgeMinFacePx` y `kAgeMinIntervalMs` (2,5 s: menos que los 3 s del registro, para que el jitter del timer no rechace lecturas).
- **Estimador:** `LiteRtAgeEstimator.kt`.
  - Corre en CPU con 1 hilo: la GPU es del tracker.
  - Usa el ejecutor de la guía, un hilo de fondo.
  - Carga perezosa: el modelo se carga la primera vez que se usa.
  - Los buffers se reservan una vez y el recorte se borra después de cada lectura.
  - Rechaza las lecturas que llegan antes de 2,5 s de la última con cara (`throttled`). Un `no_face` no cuenta.
  - Se libera al cerrar la sesión de cámara: el modelo no queda residente en 2 GB.
- **Canal:**
  - `hasAgeEstimator` revisa solo los assets.
  - `estimateAge` responde con `status`, que puede ser ok, no_model, no_face, throttled, failed o no_session. Con ok trae también `minorProbability` y `threshold`.
- **iOS:** todavía no tiene estimador. `MissingPluginException` se traduce en `unavailable`, así que rige la fecha.

## 4. Registro

Va después de la fecha y de aceptar los términos (`signup_screen.dart`):

1. `AgeScanScreen.run` pregunta `isAvailable`. Sin modelo devuelve `unavailable` sin mostrar nada y lo anota en el log.
2. Consentimiento biométrico: texto propio en 4 idiomas. Cancelar devuelve null, y no se crea la cuenta.
3. Escaneo: la cámara corre con FLAG_SECURE, sin maquillaje y con el tracker prendido.
   - Pide una lectura cada 3 s.
   - `AgeVerification` junta **5 lecturas válidas** y decide por la **mediana**, así que una lectura rara no decide.
   - Si en 25 s no hubo 5 caras, se puede reintentar.
4. Resultados:
   - "Puede ser menor": diálogo, y no se crea la cuenta.
   - Adulta o sin modelo: sigue el alta.

## 5. En vivo

`TestFilterView` (`ageGuard: true` por defecto) pide una lectura cada **4 s** si el renderer es el nativo en Android:

- `LiveAgeGuard` mira las últimas **5 lecturas válidas** y bloquea con **3** por encima del umbral. Las caras ausentes no cuentan.
- Al bloquear, la vista cierra la cámara y muestra el aviso con "Volver". El bloqueo vale para esa sesión de cámara.
- La primera lectura `no_model` apaga el control para toda la sesión.
- **Espejo:** no tiene tracker. Con el modelo presente se prende solo durante cada lectura (hasta ~1,5 s cada 4 s) y se vuelve a apagar. Sin el modelo no se prende nunca: antes de la primera lectura se pregunta `isAvailable`. El costo hay que medirlo (§7).
- El espejo de respaldo con `camera` (si falla el motor) **no tiene control**: no hay tracker.

## 6. Límites conocidos

- **Precisión:** la edad por la cara se equivoca varios años y varía con el tono de piel, la luz y el maquillaje. Con el umbral en "menor de 20", algunas adultas jóvenes quedan afuera.
- **No hay apelación:** verificar con un documento necesitaría un servidor. Queda escrito en la política y en `LEGAL_MATRIX.md`.
- **Legal:** es un dato biométrico (Ley 25.326; RGPD art. 9). Revisar con un abogado antes de publicar (`RELEASE_CHECKLIST.md` B11).
- No reemplaza la fecha de nacimiento: se suma a ella.

## 7. Protocolo en el E20 (con el modelo)

- **Costo:** líneas `makeup_age` en logcat. Medir los ms de una lectura en CPU: muestra, recorte e inferencia.
- **Render:** protocolo de `motor_ar_propio.md` §11.5 en el Espejo con y sin el modelo en los assets, porque con el modelo el tracker se prende durante cada lectura. Mirar si el fps tiembla cada 4 s y la temperatura después de 10 min. Revisar también un filtro, por la lectura de 512² cada 4 s.
- **Registro:** completar el escaneo con buena luz y con luz baja. Contar cuántas veces vence el tiempo.
- **Falsos bloqueos:** varias personas adultas, en especial de 20 a 25, con y sin maquillaje.
