# Servidor de IA (Claude): crear looks y preguntarle a la guía

Estado (2026-12-09): implementado y probado con tests. Falta la prueba real con una key de Anthropic y el despliegue en DonWeb (`DEPLOY_DONWEB.md`).

> **Cambio (2026-12-10): `server/` queda como legado.** Lo reemplaza el servidor de la web (`web_ar_make_up`), con las mismas rutas `/v1` más cuentas con tokens (`/v1/auth`, `/v1/account`, `/v1/sync`). El VIP se paga en la web (Mercado Pago) y sale de `users.premium_until` de esa base, no de RevenueCat. Lo que hace la app está en §Cuentas y tokens. En desarrollo: `http://127.0.0.1:8790` y `adb reverse tcp:8790 tcp:8790` (el 8787 sigue siendo `server/`).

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

## Identidad: DNI único (2026-12-09) — **sacado el 2026-12-17**

> Desde 2026-12-17 la app no pide ni manda el DNI (dato excesivo para evitar cuentas repetidas: Ley 25.326, art. 4; además, cualquiera podía bloquear el registro de otra persona con su número). `dni.dart`, `IIdentityRegistry` y la pantalla del DNI se borraron; la base v6 borra el DNI guardado. En el servidor de la web hay que sacar `/v1/identity/dni`, borrar las huellas y el `DNI_PEPPER` (pedido al agente de la web). Lo de abajo queda como historia.

El registro pedía DNI y una persona tiene una sola cuenta. En el teléfono, el índice único de `users.dni` (base cifrada, `LOCAL_DB.md`); entre teléfonos, este servidor (`server/src/identity.ts`).

- `POST /v1/identity/dni` `{userId, dni}` (dni: solo dígitos, 7 u 8):
  - 200 `{ok, outcome: "claimed" | "already"}` (repetir el pedido es idempotente);
  - **409 `dni_taken`** si el DNI es de otra cuenta o la cuenta ya tiene otro;
  - 400 si el DNI o el `userId` no son válidos; 503 `identity_disabled` sin `DNI_PEPPER`.
- `DELETE /v1/identity/:userId` → `{ok, released}`: la app lo llama al borrar la cuenta. Sin red, la cuenta se borra igual y la huella queda.
- **Qué se guarda:** `HMAC-SHA256(DNI_PEPPER, "makeup-dni:" + dni)` y el `userId` en `data/identity.sqlite`. Nunca el número; ni el DNI ni la huella van al log. `DNI_PEPPER` (`openssl rand -hex 32`) vive solo en el `.env`: sin él, una copia de la base no sirve para probar DNI por DNI. **No se cambia nunca** (los DNI ya registrados dejarían de coincidir).
- **nginx:** `/v1/identity/` tiene su zona, 10 por minuto por IP: los DNI son casi consecutivos y así nadie prueba uno tras otro para ver cuáles están registrados.
- **En la app:** `ServerIdentityRegistry` con `AI_SERVER_URL`; sin él, `LocalOnlyIdentityRegistry` (único solo en el teléfono). El registro necesita conexión: sin red, "Necesitás conexión a internet para comprobar tu DNI". Las cuentas de antes del DNI lo completan al entrar ("Completá tus datos").
- **Límite conocido:** las cuentas no tienen contraseña en el servidor. Quien conozca el `userId` aleatorio de otra persona podría liberar su DNI (no verlo). Es el mismo nivel de confianza que el cupo de la guía; cerrarlo requiere cuentas en el servidor.

## Cuentas y tokens (2026-12-10)

Con `AI_SERVER_URL`, las cuentas viven en el servidor (`ServerAuthRepository`) y la base local es su espejo. Sin `AI_SERVER_URL` todo sigue como antes: cuentas solo locales (`DriftAuthRepository`).

| Qué | Cómo |
|---|---|
| Registro | `POST /v1/auth/register` con el id (UUID) generado en el teléfono, email, contraseña, nombre, fecha, perfil **sin el tono de piel** y `acceptTerms`. Sin DNI (2026-12-17) |
| Login | `POST /v1/auth/login`. Necesita red; una sesión ya abierta sigue sin red |
| Tokens | Access de 1 h (`Authorization: Bearer`) y refresh de 30 días que **rota**. Se guardan en `flutter_secure_storage` (Keystore / Keychain), nunca en la base (`SecureSessionTokenStore`) |
| Refresh | `ServerSession`: refresca si al access le falta menos de un minuto, y ante un 401 refresca una vez y reintenta. **Single-flight**: reusar un refresh viejo revoca la sesión, así que los pedidos concurrentes comparten un solo refresh. Si el servidor lo rechaza, borra los tokens y cierra la sesión local (el login lo explica). Sin red no borra nada |
| VIP | `GET /v1/account` → `premiumUntil` → `users.premium_until` (`AppServices.refreshVip`: al arrancar, después de entrar y al volver a primer plano si pasaron más de 10 min). La app **no** vende ni lleva a pagar (anti-steering): sin VIP, la guía solo avisa |
| Guía con IA | `POST /v1/coach/chat` con Bearer, sin `userId` en el cuerpo |
| Perfil | Se guarda local y se sube con `PATCH /v1/account` (best effort; la sincronización completa es la fase C, `/v1/sync`). El tono de piel no se sube ni se baja: es dato sensible y queda en el teléfono (`mirrorServerAccount` conserva el local) |
| Contraseña | Regla del servidor: 10 a 128 caracteres, con letras y números (`AuthRules`). Cambiarla: `POST /v1/account/password`, devuelve tokens nuevos |
| Olvidé la contraseña | Ver §Recuperar la contraseña |
| Borrar la cuenta | `DELETE /v1/account` con la contraseña y después la base local. Con VIP vigente, el diálogo avisa que deja de funcionar y que se da de baja donde se contrató (sin enlace). Si el servidor falla, no se borra nada |
| Cerrar sesión | Borra los tokens y la sesión local; `POST /v1/auth/logout` best effort |

**Migración de cuentas locales** (de antes del servidor), al iniciar sesión: si el servidor da 401 y email y contraseña son de una cuenta local, se registra en el servidor **con el mismo id** y los datos locales. Si la contraseña no cumple la regla nueva, o a la cuenta le falta la fecha, el login la pide (`MigrateAccountDialog`). Si el email ya es de otra cuenta del servidor, es "contraseña incorrecta". Una sesión local sin tokens (app actualizada) se cierra una vez al arrancar.

El espejo local de una cuenta del servidor no tiene contraseña (`password_iterations = 0`, que el login local nunca acepta) y en un teléfono nuevo no tiene tono de piel (queda sin definir). `AppUser.onServer` evita pedir la identidad.

Tests: `test/features/auth/data/server_{session,auth_api,auth_repository}_test.dart` (servidor falso con refresh que rota en `test/helpers/fake_auth_server.dart`).

## Aceptación de términos y privacidad (2026-12-10)

Prueba de que cada cuenta aceptó los textos: qué versión y cuándo. Vive en el servidor de la web (tabla `consents`, migración v4), porque una copia solo en el teléfono no prueba nada.

- **Versión vigente:** `LEGAL_POLICY_VERSION` en `env/legal.json` (p. ej. `v1.0 - 2026-12-15`; letras, números, espacios y `._:-`, hasta 40). Términos y privacidad van juntos con la misma versión. Sin versión (build de desarrollo) no se registra ni se pide nada.
- **Registro:** dos casillas sin marcar, una para los términos y otra para la política (Ley 25.326, art. 5); las dos son obligatorias y juntas mandan `policyVersion` en `POST /v1/auth/register` y el servidor la guarda en la misma transacción que crea la cuenta (origen `app`). En la web, la versión la pone el servidor: `web <id del contenido> - <fecha>`, la del texto que estaba sirviendo. La migración de cuentas locales no manda versión: esas aceptan con el aviso.
- **Cambio de versión:** al arrancar, al entrar y al volver a primer plano (con el refresco de la cuenta), `AppServices.checkPolicyConsent` lee `GET /v1/account/consents`. Si la última aceptada no es la vigente, el catálogo muestra `PolicyUpdateDialog`: no se cierra con atrás ni tocando afuera, deja leer la política y los términos, y "Leí y acepto" hace `POST /v1/account/consents {version}`. Sin red no se muestra (se mira en el próximo refresco); si falla al aceptar, se queda y lo dice.
- **Historial:** las filas solo se agregan. `GET /v1/account/export` lo trae entero; se borra con la cuenta.

Tests: `test/features/legal/{data/server_policy_consent,presentation/policy_update_dialog}_test.dart`; en la web, `server/test/consents.test.ts`. `PolicyUpdateDialog` también tiene las dos casillas y "Leí y acepto" no se habilita sin las dos.

## Consentimiento de Guíame (2026-12-17)

Las preguntas a Guíame van a Anthropic, en EE.UU., que la AAIP no considera con nivel adecuado: es una transferencia internacional (Ley 25.326, art. 12; Decreto 1558/2001). Base: consentimiento expreso, aparte de los términos y la política, opcional y revocable.

- **Contrato (a implementar en la web):** `GET /v1/account/consents/ai` → `{ai: null}` o `{ai: {status: "granted"|"withdrawn", version, at}}`; `POST {version}` lo da (devuelve lo mismo); `DELETE` lo retira. Historial que solo agrega filas, como `consents`; se borra con la cuenta. `POST /v1/coach/chat` sin consentimiento vigente → **403 `consent_required`** (el servidor es la autoridad, no la app).
- **App:** `IAiTransferConsent` / `ServerAiTransferConsent` (`lib/features/legal/`). La primera vez que se abre la pregunta en la guía, `ensureAiTransferConsent` lo consulta y, si falta, muestra `AiTransferConsentDialog` (qué se manda, a quién, que es opcional; casilla sin marcar). Una vez confirmado, `AppServices.aiTransferGranted` evita volver a preguntar en esa ejecución. Retiro: interruptor en Perfil > Privacidad y datos. El 403 se muestra como `CoachAskFailure.consentRequired`.
- **Qué va a Anthropic:** texto de la pregunta, nombre y pasos del look y lo que midió la guía (`_stateForAi`). Nunca imágenes, email, nombre ni tono de piel.
- Tests: `test/features/legal/ai_transfer_consent_test.dart`, `test/features/coach/coach_assistant_test.dart`.

## Recuperar la contraseña (2026-12-10)

Login → "¿Olvidaste tu contraseña?" (`ForgotPasswordScreen`) o la web (`/cuenta` → "¿Olvidaste tu contraseña?"). Mismo flujo en los dos lados:

1. `POST /v1/auth/password/forgot` `{email, locale}` (web: `/api/web/auth/password/forgot`). Responde `{ok:true}` exista o no la cuenta (no enumera emails) y el mail sale sin esperar. Si existe, manda un código de 6 dígitos en el idioma de la app: vence a los 15 min, 5 intentos, otro pedido antes de 60 s no manda otro mail; el nuevo reemplaza al viejo. El servidor guarda solo el HMAC del código (`password_resets`, migración v2 de la web).
2. `POST /v1/auth/password/reset` `{email, code, newPassword}`: cambia la contraseña, desbloquea el login y cierra **todas** las sesiones (app y web). La app entra sola con la contraseña nueva. Código malo, vencido o usado: 400 `invalid_code`.

Mails por SMTP con nodemailer (casilla del dominio; `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `MAIL_FROM` en el `.env` de la web). Sin `SMTP_HOST`: en desarrollo el mail se escribe en la consola del servidor; en producción `forgot` responde 503 `mail_disabled` y la app lo explica. El mail no lleva enlaces (el código se escribe a mano): un mail falso con un link no se parece al nuestro.

Sin `AI_SERVER_URL` (cuentas solo locales) no hay recuperación: no hay cómo probar que el email es de quien lo pide; la pantalla lo explica. En la app: dominio `IPasswordReset` (`auth/domain/password_reset.dart`), adaptador `ServerPasswordReset` (valida email, código y contraseña antes de llamar, así un error de tipeo no gasta intentos), `AppServices.passwordReset`. Tests: `test/features/auth/{data/server_password_reset,presentation/forgot_password_screen}_test.dart`; en la web, `server/test/password_reset.test.ts`.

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
