# Glamur iOS — pendientes para App Store

Actualizado: 2026-12-20. Este documento resume el estado del repo; no certifica cumplimiento legal ni aprobación de Apple.

## Estado al 2026-12-20: enviada a revisión

- Versión 1.0 (build 3, commit `9d8100f`, tag `testflight-3`, `LEGAL_REVIEWED=true`) enviada a App Review el 20/12/2026; publicación **manual** después de la aprobación.
- Disponible solo en **Argentina** (sin China ni UE: no hacen falta los certificados de China ni el estado de comerciante del DSA mientras no se amplíe).
- Categorías: Estilo de vida / Foto y vídeo. Derechos de contenido: sí, con derechos (portadas de Pexels). Clasificación por edad: respuestas «ninguno» (4+) con reemplazo manual a **16+** por la edad mínima de los términos.
- Exportación (build 3): algoritmos estándar además de los del sistema (AES de la base local), no se distribuye en Francia.
- Capturas en español con la UI real en modo iOS: `flutter test tool/screenshots/store_shots_test.dart --dart-define=SHOTS_DIR=<carpeta>` (iPhone 1206×2622 e iPad 2064×2752). Las del simulador estaban en inglés y mostraban el bloqueo y un error.
- Descripción de la tienda sin Guíame ni VIP (no están en iOS 1.0).
- Pendiente: probar el build 3 en un iPhone real por TestFlight antes de tocar «Publicar»; aviso ITMS-90725 (desde abril de 2027 hace falta Xcode 27 / SDK iOS 27 para subir).

## Ya preparado en el repo

- Bundle ID `site.glamur.app`, nombre `Glamur`, deployment target iOS 15.
- App Store privacy manifest y textos de permisos localizados.
- Workflow de GitHub Actions para compilar y subir a TestFlight: `.github/workflows/ios_testflight.yml`.
- Datos provistos por Paola cargados en `env/legal.json` (ignorado por Git): responsable, CUIT, domicilio, `privacidad@glamur.site` para privacidad y soporte, edad mínima 16, jurisdicción CABA y vigencia 15/12/2026. Versión `v1.0 - 2026-12-15`.
- `LEGAL_REVIEWED=false`: los textos deben seguir identificándose como borrador hasta revisión profesional.

## Bloqueos antes de enviar una versión pública

1. **Revisión legal y operación del servicio** — Paola/abogado y servidor de producción.
   - Confirmar edad mínima 16, términos, tratamiento de menores, transferencia a Anthropic, hosting y retención.
   - Resolver inscripción/obligaciones ante AAIP y documentar el DPA/términos comerciales aplicables a Anthropic.
   - Confirmar que las promesas sobre arrepentimiento, baja, reembolso y aviso previo de cambios existen realmente en el sitio/servidor.
   - Retirar DNI y sus huellas del servidor de producción y apagar/eliminar `DNI_PEPPER`, si todavía existen. El cliente ya no pide DNI.
   - Implementar en producción el consentimiento de IA (`/v1/account/consents/ai`) y rechazar llamadas a IA sin consentimiento (`403 consent_required`), además de reflejar retiros.
   - Completar y publicar URLs accesibles de privacidad y solicitud de borrado de cuenta. La política tiene que estar también accesible dentro de la app.

2. **Modelo VIP de la versión iOS 1.0 — decidido**.
   - Hasta integrar StoreKit, en iOS el catálogo y los tutoriales quedan disponibles sin pago; se ocultan el distintivo/estado VIP y la guía «Guíame» que consulta el servicio VIP. La web y Android conservan su modelo actual.
   - No mostrar enlaces, precios ni mensajes que dirijan a comprar VIP fuera de la app. Para volver a ofrecer funciones VIP en iOS, implementar compras dentro de la app y ofrecer las mismas prestaciones mediante StoreKit.

3. **Cuenta, firma y registro de la app** — titular de Apple Developer.
   - App ID `site.glamur.app` y ficha Glamur de iOS ya están creados en App Store Connect.
   - Falta emitir Apple Distribution certificate, perfil de distribución y clave API de App Store Connect; cargar los secretos del workflow conforme a `docs/ar_engine/IOS_TESTFLIGHT.md`.
   - La ficha y la declaración de privacidad están cargadas; las credenciales y notas de revisión se actualizaron el 18/12/2026. Faltan capturas válidas de la versión final y asociar una compilación. Verificar clasificación por edad, categoría, disponibilidad y contrato antes del envío.
   - Declarar App Privacy según el flujo real del cliente, servidor, hosting y Anthropic; revisar y completar el privacy report de los pods.
   - Responder la declaración de cifrado/exportación (usa HTTPS y cifrado de la base local).

4. **Build y validación en dispositivos Apple** — requiere GitHub Actions con Mac y testers con iPhone.
   - Verificar que el runner seleccionado tenga Xcode 26+ y SDK iOS 26; Apple exige ese SDK para subidas desde 28/04/2026.
   - Los workflows de simulador y build iOS sin firma están corriendo sobre la rama `codex/appstore-prep-2026-12`; usar sus resultados para corregir errores antes de producir la compilación firmada.
   - Instalar desde TestFlight en un iPhone real: registro/login, cámara frontal y seguimiento AR, Face ID/bloqueo, base cifrada, baja de cuenta y estabilidad. «Guíame» no forma parte de la versión iOS 1.0.
   - Revisar el Privacy Report de Xcode y corregir APIs declaradas por dependencias si faltan.

5. **Envío final** — titular de App Store Connect.
   - Completar App Privacy, edad y export compliance; seleccionar build, responder preguntas de revisión y enviar.
   - Resolver observaciones de Apple. La aprobación/publicación no se puede garantizar por anticipado.

## Inconsistencias que requieren actualizarse tras comprobar producción

- `docs/compliance/DATA_INVENTORY.md`, `LEGAL_MATRIX.md`, `RELEASE_CHECKLIST.md` e `IOS_TESTFLIGHT.md` todavía incluyen referencias viejas a DNI, tono de piel enviado al servidor y/o flujos no confirmados. No tratar esas afirmaciones como evidencia de estado de producción hasta verificar servidor y web.
- Revisar que los formularios de tienda describan los datos del servicio desplegado, no solo el estado del código local.

## 2026-12-21: Apple pidió más información (Guideline 2.1, Information Needed)

Apple no rechazó por un error: pide un **video grabado en un iPhone físico con el iOS más nuevo** y respuestas sobre la app. Hecho:

- Respuestas 2–7 (propósito, acceso, servicios externos, regiones, material de terceros, sin compras) agregadas en inglés a las **Notas** de «Información para el equipo de revisión» (se conservó la cuenta de revisión).
- Build 4 (`testflight-4`, commit `a725636`): endurecimiento del cliente del servidor (pentest 2026-12-20).
- Se decidió **mantener el nombre Glamur** («Glamour» es marca de Condé Nast y el nombre está ocupado en la tienda).

Falta (lo tiene que hacer una persona con iPhone):

1. Instalar el build 4 desde TestFlight (Usuarios y acceso → agregarse como tester interno) y probarlo entero.
2. Grabar la pantalla (Centro de control → Grabar pantalla), en un iPhone con el iOS más nuevo, sin cortes:
   1. Abrir Glamur desde la pantalla de inicio (el video empieza con la app cerrada).
   2. «Regístrate»: crear una cuenta nueva de prueba.
   3. Cerrar sesión e iniciar sesión con esa cuenta.
   4. Catálogo → elegir un look → «Probar en AR» → aceptar la cámara → mostrar el maquillaje en vivo moviendo la cara; cambiar de look.
   5. «Guía Paso a Paso» de un look, avanzar algunos pasos.
   6. Perfil → bloqueo con Face ID (opcional) → Ajustes de la cuenta → **Eliminar Cuenta** → confirmar con la contraseña → la app vuelve al inicio de sesión.
3. Responder a App Review en App Store Connect adjuntando el video y el texto de abajo, elegir el build 4 y reenviar.

Texto de la respuesta (inglés):

> Hello, thank you for the review. The attached screen recording was captured on a physical iPhone running the latest iOS and shows launch, sign-up, sign-in, the AR makeup try-on, the step-by-step tutorial and account deletion. The answers to items 2–7 are in the App Review Notes (purpose and audience, access with the demo account, external services, regions, third-party material and no In-App Purchases). This version has no user-generated content and no paid content. We also attached a new build (4) with security improvements.

### TestFlight externo (2026-12-21)

- Grupo interno «Equipo» (vacío; Apple lo exige antes de habilitar las pruebas externas) y grupo externo «Pruebas» con **enlace público** (máximo 5 testers): `https://testflight.apple.com/join/fNe156Qf`. El enlace funciona recién cuando Apple aprueba la revisión beta.
- Build 3 enviado a la revisión beta. Información de prueba cargada: descripción, comentarios a `privacidad@glamur.site`, política `https://glamur.site/legal/privacidad`, contacto y notas (cualquiera puede registrarse; no se cargó la cuenta demo).
- Paola recibió por WhatsApp los pasos y el guion del video. 2026-12-23: Apple aprobó la beta (el enlace público acepta testers); el build 4 tiene la exportación respondida igual que el 3, está en «Pruebas» (aprobado) y elegido en la versión 1.0 (guardado, sin reenviar). Falta el video para responder a App Review y reenviar.
