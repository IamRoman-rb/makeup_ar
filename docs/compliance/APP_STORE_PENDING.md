# Glamur iOS — pendientes para App Store

Actualizado: 2026-12-18. Este documento resume el estado del repo; no certifica cumplimiento legal ni aprobación de Apple.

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

2. **Decidir el modelo VIP** — Paola, con revisión de Apple antes de publicación.
   - Hoy el VIP se contrata fuera de la app y desbloquea funcionalidad digital (Guíame/IA). La regla general de Apple exige In-App Purchase para desbloquear funciones o contenido digital. Revisar elegibilidad para una excepción/programa según storefront y el diseño concreto, o migrar el VIP a StoreKit; no enviar la app a revisión hasta decidirlo.
   - Si se usa StoreKit, configurar productos, precios, duración, restauración, términos y textos de suscripción en App Store Connect.

3. **Cuenta, firma y registro de la app** — titular de Apple Developer.
   - Crear/confirmar App ID explícito `site.glamur.app`, aceptar contratos vigentes y crear la ficha de iOS en App Store Connect.
   - Emitir Apple Distribution certificate, perfil App Store Connect y clave API con rol App Manager; cargar los secretos/variables del workflow mediante la guía `docs/ar_engine/IOS_TESTFLIGHT.md`.
   - Configurar ficha: nombre disponible, descripción, categoría, palabras clave, soporte, URL de privacidad, clasificación por edad, capturas para dispositivos requeridos, copyright y notas/referencias de revisión; proporcionar cuenta de prueba si el registro requiere login.
   - Declarar App Privacy según el flujo real del cliente, servidor, hosting y Anthropic; revisar y completar el privacy report de los pods.
   - Responder la declaración de cifrado/exportación (usa HTTPS y cifrado de la base local).

4. **Build y validación en dispositivos Apple** — requiere GitHub Actions con Mac y testers con iPhone.
   - Verificar que el runner seleccionado tenga Xcode 26+ y SDK iOS 26; Apple exige ese SDK para subidas desde 28/04/2026.
   - Ejecutar el workflow firmado y resolver errores de CocoaPods/Swift/firma. El proyecto indica que Swift aún no se compiló con Xcode.
   - Instalar desde TestFlight en un iPhone real: registro/login, cámara frontal, seguimiento AR, Face ID/bloqueo, base cifrada, Guíame/consentimiento, borrar cuenta y rendimiento/estabilidad.
   - Revisar el Privacy Report de Xcode y corregir APIs declaradas por dependencias si faltan.

5. **Envío final** — titular de App Store Connect.
   - Completar App Privacy, edad y export compliance; seleccionar build, responder preguntas de revisión y enviar.
   - Resolver observaciones de Apple. La aprobación/publicación no se puede garantizar por anticipado.

## Inconsistencias que requieren actualizarse tras comprobar producción

- `docs/compliance/DATA_INVENTORY.md`, `LEGAL_MATRIX.md`, `RELEASE_CHECKLIST.md` e `IOS_TESTFLIGHT.md` todavía incluyen referencias viejas a DNI, tono de piel enviado al servidor y/o flujos no confirmados. No tratar esas afirmaciones como evidencia de estado de producción hasta verificar servidor y web.
- Revisar que los formularios de tienda describan los datos del servicio desplegado, no solo el estado del código local.
