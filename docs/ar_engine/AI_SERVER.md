# Servidor de IA (Claude): crear looks y preguntarle a la guía

Estado (2026-12-03): implementado en `feat/claude-ai`, probado con tests. Falta la prueba real con una key de Anthropic y el despliegue en DonWeb.

## 1. Qué hace y por qué un servidor

- **Crear looks con IA** (Mis looks y Studio): un pedido de texto se convierte en 3 recetas `makeup-recipe/2` (fiel, más intensa, más sutil). También hay remix de una receta.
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
- **Sin servidor.** Sin `--dart-define=AI_SERVER_URL` la app sigue como antes: `LocalRecipeGenerator` y sin botón de preguntar.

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
   - Mis looks: crear un look.
   - Guía: "Preguntarle a la IA", por texto y por micrófono.
   - Cupo:
     1. Con una cuenta no admin y VIP, crear 3 looks: el tercero da 429.
     2. Con `COACH_DAILY_QUOTA=2`, hacer la tercera pregunta.
6. Anotar la latencia y los tokens de las líneas JSON que imprime el servidor (`ms`, `inTokens`, `outTokens`, `cacheRead`).

## 5. Despliegue en DonWeb

Hace falta un **Cloud Server (VPS)**, porque el hosting compartido de DonWeb no corre Node.

1. **Crear el servidor.** Cloud Server con Ubuntu LTS, 1 vCPU y 1 GB alcanzan para empezar. Apuntar un dominio o subdominio al servidor (registro A), por ejemplo `ia.tudominio.com.ar`.
2. **Instalar Node 22 LTS o más nuevo** (NodeSource o `nvm`) y nginx. Crear el usuario sin privilegios `makeup` y copiar `server/` a `/opt/makeup-ai`, sin `node_modules` ni `.env`.
3. **Instalar y compilar:**
   ```
   npm ci
   npm run build
   ```
   El build copia el esquema desde `docs/ar_engine/`. Si solo subís `server/`, subí también `src/generated/recipe_v2.schema.json` ya generado, o el repo completo.
4. **Crear `/opt/makeup-ai/.env`.** Va con `chmod 600` y dueño `makeup`. Completar:
   - `ANTHROPIC_API_KEY`;
   - `REVENUECAT_SECRET_KEY`;
   - `ADMIN_USER_IDS`;
   - `HOST=127.0.0.1`;
   - `PORT=8787`.
5. **Crear el servicio `systemd`** en `/etc/systemd/system/makeup-ai.service`:
   ```
   [Unit]
   Description=makeup_ar IA
   After=network.target

   [Service]
   User=makeup
   WorkingDirectory=/opt/makeup-ai
   ExecStart=/usr/bin/node lib/src/index.js
   Restart=always
   RestartSec=5

   [Install]
   WantedBy=multi-user.target
   ```
   Activarlo:
   ```
   systemctl enable --now makeup-ai
   ```
   Los logs se ven con `journalctl -u makeup-ai`.
6. **Configurar nginx** como proxy reverso con HTTPS:
   - `proxy_pass http://127.0.0.1:8787`;
   - `proxy_read_timeout 180s`, porque una receta puede tardar;
   - `client_max_body_size 64k`;
   - certificado de Let's Encrypt con `certbot --nginx`.
7. **Configurar el firewall:** solo 22 y 443, más 80 para renovar el certificado.
8. **Compilar la app de tienda** con `--dart-define=AI_SERVER_URL=https://ia.tudominio.com.ar`.
9. **Respaldos y mantenimiento:**
   - copiar `data/quota.sqlite` (no es crítico: si se pierde, los cupos vuelven a cero);
   - actualizar dependencias (`npm audit`).

## 6. Costos estimados

A medir en la prueba. Precios de Opus 5.5: US$4 por millón de tokens de entrada y US$20 por millón de salida.

| Uso | Entrada | Salida, con pensamiento | Por uso |
|---|---|---|---|
| Un look (3 recetas, `effort` medium) | ~1,6 k tokens (sistema con esquema, en caché a partir del segundo) | ~3–5 k | ~US$0,07–0,11 |
| Una pregunta a la guía (`effort` low) | ~0,8–2 k (crece con el historial) | ~0,3–0,8 k | ~US$0,01–0,02 |

- **Peor caso por VIP al mes** (2 looks por semana más 20 preguntas por día, todos los días): ~US$0,8 de looks + ~US$9 de guía. El uso real suele ser mucho menor.
- **Precio del VIP:** tiene que cubrir esto.
- **Ajuste fino:** `COACH_DAILY_QUOTA`, `CLAUDE_MODEL` (por ejemplo `claude-sonnet-5-5` para la guía) y el `effort` se cambian en el servidor sin publicar la app. Para cambiar el modelo solo de la guía hay que tocar `service.ts`.
- **Caché:** el prompt de la guía es corto (~350 tokens) y puede no llegar al mínimo de la caché.

## 7. Comandos

- Tests del servidor, sin red y con Claude y RevenueCat falsos:
  ```
  cd server
  npm test
  ```
- App: `flutter test test/features/coach test/features/my_looks test/features/studio test/shared`.
- Plugin: `flutter test` en `packages/makeup_engine`, más `CoachListenerTest` en JVM.
