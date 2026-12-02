# Accesibilidad (H16)

**Fecha:** 2026-11-03 · Hallazgo H16 de `LEGAL_MATRIX.md`.

## 1. Qué se controla solo

`flutter test test/a11y --timeout 60s` abre 20 pantallas en español y en inglés, a 360 dp de ancho (el ancho del E20) y con alto de sobra para revisarlas enteras. Por cada pantalla verifica:

| Guía | Qué exige |
|---|---|
| `androidTapTargetGuideline` | todo lo tocable mide al menos 48×48 dp |
| `labeledTapTargetGuideline` | todo lo tocable tiene una etiqueta que TalkBack puede leer |
| `textContrastGuideline` | contraste WCAG de 4,5:1 para texto chico y 3:1 para texto grande |
| `takeException() == null` | nada desborda |

Las pantallas son: login, registro, catálogo (como admin), guardados, pasos, perfil, editar perfil, cuenta, idioma, privacidad, documento legal, suscripción, paywall, espejo, probar look, guía (con motor y sin motor), Studio, Mis looks y el editor de looks.

**Desbordes y letra grande:** el test usa la fuente de prueba de Flutter, que es mucho más ancha que Inter. Si una fila no desborda con esa fuente, en el teléfono aguanta letra grande del sistema (≈1,5–2×).

**Colores (tema día/noche, 2026-12-02):**
- `lib/shared/theme/app_colors.dart` reúne los tokens de los dos modos, y las pantallas los piden con `context.colors.<token>`.
- `test/shared/app_colors_test.dart` calcula el contraste de cada token de texto (`ink`, `muted`, `goldText`, `danger`, `success`, `warning`) sobre el fondo, la superficie, la tarjeta y el chip, en día y en noche.
- `test/shared/no_hardcoded_colors_test.dart` falla si una pantalla usa un color fijo; los datos (tonos de piel, colores de receta, portadas) están en su lista de excepciones con el motivo.
- El modo se elige en Ajustes de la cuenta (Sistema / Día / Noche) y se guarda en el teléfono.

Reglas:
- **Dorado:** el de la marca (`gold`, `#D4AF37`) da 2:1 sobre el fondo claro, así que solo va en íconos, bordes y rellenos. Para texto dorado, `goldText` (`#7A5C00` de día, `#E2C46A` de noche).
- **Texto secundario:** `muted`. De día es el gris 700; el gris 600 da 4,35 sobre el fondo rosado y no alcanza.
- **Cámara:** el video va sobre `cameraBackdrop` (negro en los dos modos), con `onCamera` encima. Los botones sobre la cámara van en dorado con `onGold`; las barras y los paneles siguen el tema.

## 2. Qué se corrigió (2026-11-03)

- **Contraste:** textos secundarios en gris 600 o en `Colors.grey`, texto dorado (título del login, categorías, tono y tipo de piel, "Ver todo"), "Cerrar sesión" en rojo 400 sobre rosa, título y texto vacío del editor admin.
- **Etiquetas:** el ojo de la contraseña ("Mostrar/Ocultar contraseña"), el botón de volver de los pasos, el corazón de las tarjetas ("Guardar look" / "Quitar de guardados", con estado) y el lápiz ("Editar look").
- **Botón y seleccionado:** la tarjeta del catálogo se anuncia como botón, los chips de categoría como botón con estado "seleccionado", y la portada no se anuncia (el nombre ya está debajo). "Regístrate" y "Ver todo" pasan a `TextButton`.
- **Área táctil de 48 dp:** el corazón y el lápiz (se ven de 36), el lápiz del avatar (se ve de 32) y los chips de categoría (se ven de 40). El aspecto no cambia.
- **Guía con lector de pantalla:** con TalkBack o VoiceOver activo (`MediaQuery.accessibleNavigation`) la guía no usa su voz, para no pisarse con el lector. La indicación y el paso son regiones en vivo. No se usa `SemanticsService.announce`, porque Android 16 deprecó los anuncios.
- **Letra grande:** ahora acompañan la letra grande el pie del login, el título de "Mis looks guardados", la fecha de nacimiento, el botón de guardar el perfil, las filas de la cuenta (el email ya no queda en "…") y las filas del editor.

## 3. Qué no se controla solo (recorrido en el E20)

Las guías automáticas no revisan el orden de lectura, el foco ni cómo suenan los anuncios. Hay que probarlo a mano:

`flutter run --profile -d <id>` → Ajustes → Accesibilidad → TalkBack activado.

1. **Login y registro:** deslizar con un dedo recorre logo, campos, ojo ("Mostrar contraseña"), botón y "Regístrate", en ese orden. El ojo cambia el anuncio al tocarlo.
2. **Catálogo:** cada tarjeta se lee como "nombre, categoría, botón"; el corazón dice "Guardar look", y después de tocarlo, "Quitar de guardados", activado. Cada chip de categoría dice si está seleccionado.
3. **Guía de maquillaje:** con TalkBack activo la guía no usa su voz (TextToSpeech) y desaparece el botón de silenciar. La indicación y el paso actual son regiones en vivo (`Semantics(liveRegion: true)`): TalkBack los dice solo cuando cambian. Comprobar que la indicación nueva se escucha sin tocar nada, que "Hecho" dice "Paso 2 de 3. …" y que "Comparar" (mantener apretado) se puede usar con doble toque sostenido.
4. **Espejo y Studio:** los botones sobre la cámara se leen con su nombre; la vista de la cámara no anuncia nada raro.
5. **Letra grande:** Ajustes → Pantalla → Tamaño de fuente al máximo, y recorrer login, catálogo, perfil y cuenta: nada cortado ni superpuesto.

Anotar lo que falle en este documento.

## 4. Pendiente

- Recorrido del §3 en el E20 (y con VoiceOver cuando haya una Mac).
- La guía con TalkBack (§3.3): ver en el E20 si TalkBack interrumpe una indicación con la siguiente cuando llegan seguidas (una muestra cada 1,5 s).
- Los placeholders (`mm/dd/yyyy`, hints de los campos) siguen en gris claro. WCAG no los exige, pero si se confunden con texto deshabilitado conviene oscurecerlos.
