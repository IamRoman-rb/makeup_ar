# Pedido al servidor de la web (2026-12-17)

Para el agente o la persona que trabaja en `D:\proyectos\web_ar_make_up`. La app (rama `feat/legal-final`) ya hace su parte. Los textos legales finales están en `assets/legal/*_es.md` y la web tiene que publicar los mismos.

## 1. Sacar el DNI

- `POST /v1/auth/register` tiene que aceptar el registro **sin** `dni`. La app ya no lo manda.
- Sacar `/v1/identity/dni` y `DELETE /v1/identity/:userId`.
- Borrar las huellas HMAC guardadas y la variable `DNI_PEPPER`.
- Sacar el DNI de la web, si aparece en algún formulario.

## 2. El tono de piel no se guarda más

- La app ya no manda `skinTone` en el registro ni en `PATCH /v1/account`.
- Dejar de guardarlo y borrar los valores que ya están en la base (es dato sensible).

## 3. Consentimiento de Guíame (transferencia a Anthropic, EE.UU.)

- `GET /v1/account/consents/ai` devuelve `{ai: null}` si nunca lo dio, o `{ai: {status: "granted" | "withdrawn", version, at}}`.
- `POST /v1/account/consents/ai` con `{version}` lo da y devuelve lo mismo que el GET.
- `DELETE /v1/account/consents/ai` lo retira.
- El historial solo agrega filas, como en `consents`. Se borra con la cuenta y se incluye en `GET /v1/account/export`.
- Si no hay consentimiento vigente, `POST /v1/coach/chat` responde **403 `{error: "consent_required"}`** y **no** llama a Anthropic.

## 4. VIP en la web (Disp. 954/2025, Ley 24.240)

- Poner un link "BOTÓN DE ARREPENTIMIENTO" y otro "BOTÓN DE BAJA DE SERVICIO".
  - Tienen que estar visibles desde el primer acceso y funcionar sin login ni pasos extra.
  - Cada pedido manda un código de seguimiento en 24 h por el mismo medio.
- La compra del VIP queda solo para mayores de 18.
- La baja, y también borrar la cuenta, cancela la suscripción en Mercado Pago.
- Armar un proceso de reembolso proporcional de lo que no se usó, cuando alguien no acepta un cambio de los términos.
- Publicar un canal de atención: si es por email o teléfono, que atienda al menos 8 horas por día hábil.

## 5. Avisos y textos

- Mandar un email de aviso al menos 15 días antes de que cambien los términos o la política.
- Que la política y los términos de la web digan lo mismo que los de la app. Puntos clave:
  - sin DNI;
  - el tono de piel queda solo en el teléfono;
  - casillas separadas para los términos y la política;
  - consentimiento aparte para Guíame;
  - los derechos se responden en 10 días corridos (acceso) y 5 días hábiles (rectificación o borrado).
- El borrado de la cuenta también borra los registros de consentimiento, porque la política dice que se borran con la cuenta.
