# API del catálogo de filtros

Estado (2026-12-09): implementada en `server/` (rama `feat/donweb-deploy`), con tests. La app **todavía no la consume**: eso es la Fase 2 (§6).

## 1. Qué es

- Los filtros se crean y se editan **en el servidor**. La app ya no tiene Studio, editor del catálogo ni "Crear con IA".
- El servidor solo guarda y entrega. La app los va a leer por esta API.
- Es el mismo proceso Node que la IA (`AI_SERVER.md`), con otra base: `data/catalog.sqlite` (`node:sqlite`, sin dependencias).
- Las miniaturas no pasan por Node: las sirve nginx desde `/opt/makeup-ai/public/thumbs/` en `https://api.<DOMINIO>/thumbs/...`.

## 2. Ítem

```json
{
  "id": "preset-gothic_vampire",
  "name": { "es": "Gótico vampiro", "en": "Gothic vampire", "pt": "Gótico vampiro", "fr": "Gothique vampire" },
  "category": "Gothic",
  "vipOnly": false,
  "recipe": { "schema": "makeup-recipe/2", "name": "Gótico vampiro", "lips": { "color": "#5A121E", "opacity": 0.9 } },
  "thumbnailUrl": null,
  "updatedAt": "2026-12-09T12:00:00.000Z",
  "version": 2
}
```

| Campo | Regla |
|---|---|
| `id` | `^[a-z0-9][a-z0-9_-]{0,63}$`. Los presets de la app son `preset-<id>`, los mismos que siembra la app (`CatalogSeed.idFor`) |
| `name` | Objeto por idioma (`es`, `en`, `pt`, `fr`). `es` es obligatorio; cada texto tiene de 1 a 80 caracteres. La app elige su idioma y, si no está, usa `es` |
| `category` | Una ocasión: `Day`, `Night`, `Cocktail` o `Gothic` (los filtros del catálogo; la app filtra por estas). Se siguen aceptando `Lips`, `Eyes` y `Complexion` para looks viejos, que la app muestra solo en "Todos". Son los valores de `LookCategory.wireName` |
| `vipOnly` | `true` o `false` |
| `recipe` | `makeup-recipe/2`, validada con Ajv contra `docs/ar_engine/recipe_v2.schema.json`. La app la vuelve a validar al recibirla |
| `thumbnailUrl` | `/thumbs/...` (nginx), `https://...` o `null`. Con `null`, la app genera la portada desde la receta |
| `updatedAt` | ISO 8601, en UTC |
| `version` | Versión global en la que cambió el ítem |

## 3. Rutas públicas (solo lectura)

### `GET /v1/catalog?since=<version>`

Devuelve `{version, items[], deleted[]}`:
- `version` es la versión actual del catálogo. La app la guarda y la manda como `since` la próxima vez.
- `items` trae los ítems vigentes que cambiaron después de `since`, ordenados por versión.
- `deleted` trae los ids borrados después de `since` (tombstones).

Casos de `since`:
- Sin `since`, o `since=0`: devuelve todo el catálogo.
- `since` mayor que la versión actual: la base del servidor es otra (por ejemplo, se restauró un backup viejo), así que devuelve todo. La app reemplaza su copia.
- `since` que no es un entero ≥ 0: responde 400.

Caché:
- `Cache-Control: public, max-age=60`.
- `ETag: W/"catalog-<version>-<since>"`. Con `If-None-Match` igual, responde **304** sin cuerpo.

### `GET /v1/catalog/:id`

Devuelve el ítem, o 404 si no existe o está borrado.
- `Cache-Control: public, max-age=300`.
- `ETag: W/"item-<id>-<version>"`, también con 304.

## 4. Rutas de admin

Requieren `Authorization: Bearer <ADMIN_API_TOKEN>`:
- El token sale del `.env` del servidor y se genera con `openssl rand -hex 32`.
- Se compara en tiempo constante (los SHA-256 de los dos, con `timingSafeEqual`).
- Sin `ADMIN_API_TOKEN` configurado, las rutas responden **503** `admin_disabled`.
- Con un token incorrecto o sin el header, responden **401** `unauthorized`.
- nginx limita estas rutas a 30 pedidos por minuto por IP.

### `PUT /v1/admin/catalog/:id`

Da de alta o reemplaza un ítem.
- **Cuerpo:** `{name, category, vipOnly, recipe, thumbnailUrl?}`, hasta 64 KB.
- **Respuesta:** `{item, changed}`.
  - Si el contenido es idéntico al vigente, devuelve `changed: false` y **no sube la versión**. Por eso el seed se puede correr las veces que quieras.
  - Un PUT sobre un id borrado lo revive con una versión nueva.
- **Errores:** 400 `invalid_input`. Si la receta no valida, `details` trae hasta 10 errores de Ajv con `path` y `message`:

```json
{ "error": "invalid_input", "message": "La receta no valida contra makeup-recipe/2.",
  "details": [{ "path": "/lips/color", "message": "must match pattern \"^#[0-9A-Fa-f]{6}$\"" }] }
```

### `DELETE /v1/admin/catalog/:id`

Hace un borrado lógico: el id aparece en `deleted[]` y deja de entregarse.
- **Respuesta:** `{id, deleted: true, changed}`. Si ya estaba borrado, `changed` es `false`.
- 404 si nunca existió.

Los logs del admin tienen solo la ruta, el id, el resultado y la versión. Nunca el contenido.

## 5. Ejemplos

En el VPS, el token se lee del `.env` sin mostrarlo. En tu PC, guardalo en una variable de la sesión, nunca en un archivo del repo.

```bash
API=https://api.<DOMINIO>
TOKEN=...   # el ADMIN_API_TOKEN

# Leer
curl -s "$API/v1/catalog" | head -c 400
curl -s "$API/v1/catalog?since=6"
curl -s "$API/v1/catalog/preset-gothic_vampire"
curl -s -o /dev/null -w "%{http_code}\n" -H 'If-None-Match: W/"item-preset-gothic_vampire-9"' "$API/v1/catalog/preset-gothic_vampire"

# Crear o cambiar (receta en un archivo JSON con el cuerpo completo)
curl -s -X PUT "$API/v1/admin/catalog/rojo-noche" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  --data @rojo-noche.json

# Borrar
curl -s -X DELETE "$API/v1/admin/catalog/rojo-noche" -H "Authorization: Bearer $TOKEN"
```

Cuerpo de ejemplo (`rojo-noche.json`):

```json
{
  "name": { "es": "Rojo noche", "en": "Night red" },
  "category": "Night",
  "vipOnly": true,
  "recipe": { "schema": "makeup-recipe/2", "name": "Rojo noche",
              "lips": { "color": "#8E1B2C", "opacity": 0.9, "finish": "satin", "gloss": 0.3, "lumaFollow": 0.4 } },
  "thumbnailUrl": "/thumbs/rojo-noche.webp"
}
```

**Cómo hacer una receta nueva:**
- Partí de un preset (`server/seed/presets.json`). La validación la hace el PUT: si algo no cumple el esquema, devuelve los errores en `details`.
- Para calibrar la intensidad sirven las grillas de `tools/lips` y `tools/makeup` y `python tools/studio/qa_reference.py --report`.
- Un admin (`ADMIN_USER_IDS`) puede pedirle una receta a Claude con `POST /v1/recipes` (`AI_SERVER.md`), revisarla y publicarla con el PUT.

**Miniatura:**
1. Subila al VPS:
   ```
   scp rojo-noche.webp deploy@<IP_VPS>:
   ```
2. En el VPS, movela a la carpeta pública:
   ```
   sudo install -m 644 -o makeup -g makeup ~/rojo-noche.webp /opt/makeup-ai/public/thumbs/
   ```
3. En el ítem, usá `thumbnailUrl: "/thumbs/rojo-noche.webp"`.

nginx la sirve con 30 días de caché, así que para cambiar una imagen conviene usar un nombre nuevo.

## 6. Seed

```
dart run tool/catalog/export_presets.dart   # en la raíz: regenera server/seed/presets.json
dart run tool/catalog/export_presets.dart --check
cd server
npm run build
npm run catalog:seed                         # CATALOG_DB_PATH o data/catalog.sqlite
```

- `presets.json` (`makeup-catalog-seed/1`) sale de `RecipePresets.all`.
  - Lleva la ocasión de cada preset (`RecipePreset.category`), los nombres traducidos en el tool, `vipOnly: false` y `thumbnailUrl: "/thumbs/preset-<id>.webp"`.
  - Las portadas son las mismas que trae la app (`assets/covers/`): `deploy.sh` las empaqueta como `thumbs/preset-<id>.webp` y `makeup-ai-release` las instala en `public/thumbs/`.
  - El test `test/features/catalog/presets_seed_test.dart` verifica que esté al día.
- El seed valida todo el archivo antes de escribir, así que un ítem malo no deja el catálogo a medias. Es idempotente.
- Los `preset-*` que ya no están en el archivo se borran con lápida (los teléfonos se enteran por `deleted[]`). Los looks creados por admins (otro id) no se tocan. Así se reemplazaron los 6 presets viejos por los filtros por ocasión (2026-12-10).
- En el VPS (paso 8 de `DEPLOY_DONWEB.md`):
  ```
  sudo -u makeup node /opt/makeup-ai/current/lib/src/seed.js --db /opt/makeup-ai/data/catalog.sqlite
  ```

## 7. Fase 2: la app consume el catálogo (propuesta, para revisar juntos)

Toca el esquema de la base local (drift), así que **no está implementada**: hay que decidirla antes.

**Tabla.** Se reusa `looks`, que ya tiene `id`, `name`, `category`, `image`, `steps`, `sort_order`, `recipe`, `recipe_schema`, `min_engine`, `source`, `video_url`, `created_by`, `created_at` y las columnas de sincronización (`updated_at`, `dirty`). Se suman:
- `remote_version INTEGER NULL`: la versión del servidor; con `NULL`, el look es solo local.
- `vip_only INTEGER NOT NULL DEFAULT 0`.
- `name_i18n TEXT NULL`: el JSON de `name`. La columna `name` queda con el nombre en el idioma actual, para buscar.
- `deleted INTEGER NOT NULL DEFAULT 0`: para no mostrarlo sin perder los "guardados" que lo apuntan.

Además, una tabla `sync_state(key, value)` guarda `catalog_version`.

**Migración.** `schemaVersion` sube una versión (hoy la base está en v3) con `addColumn` y la tabla nueva, sin borrar datos. Hace falta `dart run build_runner build` y un test de la migración, con la base vieja más la nueva.

**Cuándo sincronizar:**
- Al arrancar, después de `AppServices.ready`, en segundo plano y sin bloquear el splash.
- Al abrir el catálogo, si pasaron más de 10 minutos.
- Con `If-None-Match`/`since` el costo es mínimo.
- Sin red, sigue lo que hay.
- Nunca por frame ni en la cámara.

**Combinación con los presets locales:**
- La app sigue sembrando los presets en una base nueva (`CatalogSeed`), así funciona sin red desde el primer arranque.
- Los ids coinciden (`preset-<id>`): el servidor gana por id. Se actualiza la fila y se pone `remote_version`.
- Un id en `deleted[]` se marca `deleted = 1`. Si es un preset, deja de mostrarse igual.
- Cada receta que llega se valida con `RecipeValidator`. Si no valida o pide un motor más nuevo (`min_engine`), se ignora y se queda la versión anterior.
- `since` mayor que la versión del servidor (base restaurada): el servidor devuelve todo y la app marca como borrado lo que no vino, salvo los presets sin `remote_version`.

**VIP.** `vipOnly` se muestra con candado. Probar el look o ver su tutorial pide VIP (`canSeePremiumAt`; los tutoriales ya no tienen video).

**Pendiente de decidir:**
- el orden del catálogo (¿`sortOrder` en el servidor?);
- los tutoriales (pasos por idioma, `PresetTutorials`), que hoy no están en la API;
- si el admin necesita una pantalla web o le alcanza con `curl`.
