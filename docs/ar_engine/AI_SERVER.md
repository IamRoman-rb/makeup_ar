# Servidor de IA (Claude): crear looks y preguntarle a la guía

Estado (2026-12-09): implementado y probado con tests. Falta la prueba real con una key de Anthropic y el despliegue en DonWeb (`DEPLOY_DONWEB.md`).

> **Cambio (2026-12-09):** la app ya no crea ni edita filtros. Se sacaron el Studio, el editor del catálogo y "Crear con IA" de Mis looks. Los filtros se publican en el **catálogo del servidor** (`CATALOG_API.md`). `POST /v1/recipes` sigue existiendo para que un admin genere una receta, la revise y la publique con el PUT del catálogo. Desde la app, la IA queda solo para la guía.

## 1. Qué hace y por qué un servidor

- **Crear recetas con IA** (`/v1/recipes`; hoy solo lo usan los admins, desde el servidor): un pedido de texto se convierte en 3 recetas `makeup-recipe/2` (fiel, más intensa, más sutil). También hay remix de una receta.
- **Preguntarle a la guía** ("Guíame", por texto o voz): la respuesta se muestra y se dice en voz alta.
- **La IA es parte del VIP** (el mismo entitlement `vip` de RevenueCat). Cupos para quien paga:
  - **2 looks por semana ISO**, de lunes 00:00 a domingo 23:59, hora de Argentina (UTC-3).
  - **20 preguntas por día** a la guía.
  - Los admins (`ADMIN_USER_IDS`) no tienen límite.
- **La key de Claude no puede ir en la app** (se saca del APK). La llama `server/`, que además:
  - verifica el VIP en RevenueCat con la key secreta;
  - lleva los cupos;
  - valida lo que vuelve.

```
App ──HTTPS──▶ server/ ──▶ RevenueCat (¿VIP activo?)
                  │
                  └──────▶ Claude (claude-opus-5-5)
```

## 2. Contrato

Todo es JSON. Los errores vuelven como `{error, message}`.

| Ruta | Entrada | Salida |
|---|---|---|
| `GET /v1/health` | — | `{ok: true}` |
| `GET /v1/me?userId=` | — | `{vip, admin, recipesLeftThisWeek, recipeWeeklyQuota, coachLeftToday, coachDailyQuota}`. `null` significa sin límite |
| `POST /v1/recipes` | `{userId, kind: prompt\|remix, text (1–300), locale: es\|en\|pt\|fr, baseRecipe?}` | `{variants[1..3], discarded, model, requestId, recipesLeftThisWeek}` |
| `POST /v1/coach/chat` | `{userId, locale, look, state, messages[≤12]}`, con los mensajes alternados y empezando y terminando con la persona | `{reply, model, coachLeftToday}` |

Errores:

| Status | Código | En la app |
|---|---|---|
| 400 / 413 | `invalid_input` | Entrada inválida |
| 402 | `not_vip` | Paywall |
| 429 | `quota_exhausted` | Cupo agotado; la guía sigue con sus reglas |
| 422 | `refused` / `no_valid_variants` | Preset local o "reformulá" |
| 503 | `unavailable` | Claude o RevenueCat caídos |

Cómo se cuida el cupo:
- **Se reserva antes** de llamar a Claude, así dos pedidos simultáneos no pasan el cupo.
- **Se devuelve** si Claude falla, rechaza o no da ninguna receta válida.

## 3. Decisiones

- **Identidad.** Se usa el id de la cuenta local (UUID v4), el mismo que la app usa en `Purchases.logIn`. El servidor no tiene cuentas.
  - **Riesgo:** quien conozca un id ajeno podría usar su cupo. Hace falta Play Integrity o App Attest antes de publicar (`RELEASE_CHECKLIST.md` B13).
- **VIP.**
  - Se consulta `GET https://api.revenuecat.com/v1/subscribers/{id}` con `REVENUECAT_SECRET_KEY`.
  - El entitlement está activo si `expires_date` es futuro o `null` (de por vida).
  - Un "sí" se guarda 5 minutos en caché y un "no" 20 segundos, así quien acaba de pagar no espera.
  - Sin key (modo de prueba) solo pasan los admins.
- **Admin.** Solo `ADMIN_USER_IDS`. El admin local de la app (`LOCAL_ADMIN`) no cuenta para el servidor.
- **Modelo.**
  - `claude-opus-5-5` (`CLAUDE_MODEL`), con pensamiento adaptativo, que siempre está prendido.
  - `effort`: `medium` para las recetas y `low` para la guía, por latencia y costo.
  - Prompt del sistema fijo, con `cache_control`.
  - Respaldo por rechazo: `fallbacks: "default"` (beta `server-side-fallback-2026-07-01`). Se apaga con `CLAUDE_FALLBACK=false`.
- **Recetas.**
  - Los prompts se portaron de `functions/src/prompt.ts`, con el esquema completo.
  - El JSON se pide por prompt, no con `output_config.format`: el esquema usa patrones y `if/then` que la salida estructurada no garantiza.
  - Cada variante se valida con Ajv contra `recipe_v2.schema.json` (son los mismos casos de paridad que Dart y Python). La app vuelve a validar con `RecipeValidator`.
- **Guía.** Claude no ve la cámara. Recibe:
  - el look: nombre y pasos;
  - lo medido en ese momento: instrucción actual, consejo, veredicto por zona (`tooLittle`, `ok`…), zonas confirmadas y si hay cámara;
  - el historial: los últimos 11 mensajes.

  La respuesta es texto plano, de 3 frases como máximo, porque se lee con el TTS. Mientras el panel está abierto, la guía no dice sus indicaciones solas.
- **Voz.**
  - En Android se usa `SpeechRecognizer` (`CoachListener.kt`) con `EXTRA_PREFER_OFFLINE`; solo vuelve el texto.
  - `RECORD_AUDIO` se pide al tocar el micrófono, con una explicación antes.
  - En iOS, por ahora solo texto (`IOS.md`).
- **Privacidad.**
  - No viajan imágenes.
  - Los logs del servidor tienen solo números (ms, tokens, cantidad de variantes), nunca el texto.
  - En el servidor quedan solo los contadores (`data/quota.sqlite`).
- **Sin servidor.** Sin `--dart-define=AI_SERVER_URL` la app no muestra el botón de preguntar y la guía sigue con sus reglas.
- **Catálogo.** El mismo proceso sirve el catálogo de filtros, con su propia base (`data/catalog.sqlite`) y rutas de admin con token (`CATALOG_API.md`).

## Identidad: DNI único (2026-12-09)

El registro pide DNI y una persona tiene una sola cuenta. En el teléfono, el índice único de `users.dni` (base cifrada, `LOCAL_DB.md`); entre teléfonos, este servidor (`server/src/identity.ts`).

- `POST /v1/identity/dni` `{userId, dni}` (dni: solo dígitos, 7 u 8):
  - 200 `{ok, outcome: "claimed" | "already"}` (repetir el pedido es idempotente);
  - **409 `dni_taken`** si el DNI es de otra cuenta o la cuenta ya tiene otro;
  - 400 si el DNI o el `userId` no son válidos; 503 `identity_disabled` sin `DNI_PEPPER`.
- `DELETE /v1/identity/:userId` → `{ok, released}`: la app lo llama al borrar la cuenta. Sin red, la cuenta se borra igual y la huella queda.
- **Qué se guarda:** `HMAC-SHA256(DNI_PEPPER, "makeup-dni:" + dni)` y el `userId` en `data/identity.sqlite`. Nunca el número; ni el DNI ni la huella van al log. `DNI_PEPPER` (`openssl rand -hex 32`) vive solo en el `.env`: sin él, una copia de la base no sirve para probar DNI por DNI. **No se cambia nunca** (los DNI ya registrados dejarían de coincidir).
- **nginx:** `/v1/identity/` tiene su zona, 10 por minuto por IP: los DNI son casi consecutivos y así nadie prueba uno tras otro para ver cuáles están registrados.
- **En la app:** `ServerIdentityRegistry` con `AI_SERVER_URL`; sin él, `LocalOnlyIdentityRegistry` (único solo en el teléfono). El registro necesita conexión: sin red, "Necesitás conexión a internet para comprobar tu DNI". Las cuentas de antes del DNI lo completan al entrar ("Completá tus datos").
- **Límite conocido:** las cuentas no tienen contraseña en el servidor. Quien conozca el `userId` aleatorio de otra persona podría liberar su DNI (no verlo). Es el mismo nivel de confianza que el cupo de la guía; cerrarlo requiere cuentas en el servidor.

## 4. Prueba local (esta PC + E20)

Gasta tokens de la cuenta de Anthropic.

1. Crear `server/.env` desde `.env.example`. Completar:
   - `ANTHROPIC_API_KEY`;
   - `ADMIN_USER_IDS`: el id de tu cuenta. Es el campo `account_id` de la exportación de datos (Perfil → Centro de privacidad).

   Para probar los cupos con otra cuenta, dejá `REVENUECAT_SECRET_KEY` vacía y agregá esa cuenta como admin temporalmente, o cargá la key secreta y usá un comprador de prueba.
2. Arrancar el servidor (Node 22.13 o más nuevo):
   ```
   cd server
   npm install
   npm run dev
   ```
   La primera línea muestra el modelo, si RevenueCat está activo y los cupos.
3. Exponer el puerto al teléfono:
   ```
   adb reverse tcp:8787 tcp:8787
   ```
4. Compilar la app:
   ```
   flutter run --profile -d <id> --dart-define-from-file=env/revenuecat.json --dart-define=AI_SERVER_URL=http://127.0.0.1:8787
   ```
   HTTP sin TLS a `127.0.0.1` solo se permite en debug y profile (`network_security_config.xml`).
5. Probar:
   - Guía: "Preguntarle a la IA", por texto y por micrófono.
   - Cupo: con una cuenta no admin y VIP y `COACH_DAILY_QUOTA=2`, hacer la tercera pregunta.
6. Anotar la latencia y los tokens de las líneas JSON que imprime el servidor (`ms`, `inTokens`, `outTokens`, `cacheRead`).

## 5. Despliegue en DonWeb

Paso a paso en **`DEPLOY_DONWEB.md`**, con el kit de `deploy/`:
- `setup_vps.sh` prepara el VPS;
- nginx con HTTPS y certbot;
- la unidad systemd endurecida;
- `deploy.sh` publica desde tu PC y vuelve atrás si algo falla;
- backups diarios.

La plantilla del `.env` de producción está en `deploy/env.production.example`.

## 6. Costos estimados

A medir en la prueba. Precios de Opus 5.5: US$4 por millón de tokens de entrada y US$20 por millón de salida.

| Uso | Entrada | Salida, con pensamiento | Por uso |
|---|---|---|---|
| Un look (3 recetas, `effort` medium) | ~1,6 k tokens (sistema con esquema, en caché a partir del segundo) | ~3–5 k | ~US$0,07–0,11 |
| Una pregunta a la guía (`effort` low) | ~0,8–2 k (crece con el historial) | ~0,3–0,8 k | ~US$0,01–0,02 |

- **Peor caso por VIP al mes** (20 preguntas por día, todos los días): ~US$9 de guía. El uso real suele ser mucho menor. Los looks ya no los crean los usuarios: su costo es solo el de los admins.
- **Precio del VIP:** tiene que cubrir esto.
- **Ajuste fino:** `COACH_DAILY_QUOTA`, `CLAUDE_MODEL` (por ejemplo `claude-sonnet-5-5` para la guía) y el `effort` se cambian en el servidor sin publicar la app. Para cambiar el modelo solo de la guía hay que tocar `service.ts`.
- **Caché:** el prompt de la guía es corto (~350 tokens) y puede no llegar al mínimo de la caché.

## 7. Comandos

- Tests del servidor, sin red y con Claude y RevenueCat falsos:
  ```
  cd server
  npm test
  ```
- App: `flutter test test/features/coach test/shared`.
- Plugin: `flutter test` en `packages/makeup_engine`, más `CoachListenerTest` en JVM.
