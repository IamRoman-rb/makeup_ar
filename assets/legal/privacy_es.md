# Política de privacidad (BORRADOR)

Vigencia: {{effectiveDate}}. Este texto es un borrador técnico que describe lo que hace la app. No es asesoramiento legal y debe revisarlo un abogado antes de publicarse.

## Responsable

{{controllerName}}, CUIT {{controllerTaxId}}, con domicilio en {{controllerAddress}}. Contacto para temas de datos personales: {{privacyEmail}}.

## Dónde se guardan tus datos

Tu cuenta y tu perfil se guardan en nuestro servidor, para que puedas entrar desde otro teléfono, y una copia queda en este teléfono para usar la app sin conexión. Tu foto de perfil, tus looks guardados y "Mis looks" se guardan solo en este teléfono, en el almacenamiento privado de la app. [COMPLETAR: proveedor y país del servidor.]

## Qué datos usamos y para qué

- Cuenta: email, nombre, fecha de nacimiento, DNI y una contraseña. La contraseña la guarda nuestro servidor transformada (hash), nunca en texto claro; el teléfono guarda solo una credencial de sesión (que vence y se renueva) en el almacenamiento seguro del sistema (Keystore o Keychain). Sirven para abrir tu cuenta, calcular tu edad (con la fecha) y evitar cuentas repetidas (con el DNI). El DNI no se puede cambiar después del registro.
- Perfil (opcional): tipo y tono de piel y gustos de maquillaje. Sirven para personalizar la app. [REVISAR: si el tono de piel puede considerarse dato sensible según el art. 2 de la Ley 25.326 y qué consentimiento requiere.]
- Foto de perfil (opcional): la elegís de tu galería. La guardamos achicada y sin metadatos (ubicación, cámara, fecha) en la carpeta de la app.
- Cámara en vivo: la imagen se procesa en el teléfono para ubicar puntos de la cara (ojos, labios, contorno) y dibujar el maquillaje virtual. No se graban fotos ni videos, no se envían a ningún lado y no se usan para reconocer quién sos: no se crean plantillas para identificar personas.
- Guía de maquillaje: mide colores y posiciones de tu cara en el teléfono durante la sesión. No se guarda ninguna imagen.
- Fotos de referencia y de producto (Studio): se analizan en el teléfono y solo quedan números (colores e intensidades). La foto no se guarda ni se sube. Usá fotos tuyas o con permiso de la persona que aparece.
- Looks guardados y "Mis looks": las recetas de maquillaje que guardás.
- DNI: al registrarte, la app envía tu DNI a nuestro servidor solo para comprobar que no esté en otra cuenta. El servidor no guarda el número: guarda una huella (HMAC con una clave secreta del servidor) junto a tu cuenta. Al borrar tu cuenta se borra esa huella. [REVISAR: DNI como dato personal (Ley 25.326), base legal, finalidad y plazo de conservación.]
- Guía con IA (VIP): cuando le preguntás algo a la guía, enviamos a nuestro servidor el texto de tu pregunta, el identificador aleatorio de tu cuenta (para verificar el VIP y contar tu cupo), el nombre y los pasos del look y lo que la guía midió en ese momento (por ejemplo, "falta color en los labios"). Nunca enviamos imágenes de la cámara ni de tu cara. Nuestro servidor no guarda tus textos ni las respuestas: solo cuántas veces usaste la IA en la semana y en el día, para los límites. No escribas datos personales en tus preguntas.
- Preguntas por voz (opcional, Android): si tocás el micrófono en la guía, la app te pide permiso para usarlo. Lo que decís lo pasa a texto el reconocimiento de voz del teléfono (según el teléfono, puede hacerlo el propio teléfono o los servidores de Google). La app no graba ni guarda audio: solo usa el texto, como si lo hubieras escrito.

## Terceros que reciben datos

- VIP: la app no procesa pagos ni ve datos de tarjetas. Para saber si tenés VIP, la app le pregunta a nuestro servidor con el identificador de tu cuenta.
- IA: las preguntas a la guía las procesa Anthropic, PBC (Claude), a través de nuestro servidor. Anthropic recibe el texto y el contexto descritos arriba, nunca imágenes ni tu email o nombre. [REVISAR: Anthropic como encargado del tratamiento, transferencia internacional (art. 12 Ley 25.326), plazos de retención de Anthropic y contrato.] Nuestro servidor está en [COMPLETAR: proveedor y país del servidor].
- Tipografías: la app descarga sus fuentes de los servidores de Google Fonts la primera vez que las usa. Google recibe la dirección IP y datos técnicos del pedido.
- Imágenes del catálogo: las portadas de los filtros vienen dentro de la app y no se piden a internet. Si un look tiene una imagen alojada en internet, el servidor que la aloja recibe tu dirección IP al mostrarla.
- Copia de seguridad del sistema: si tenés activada la copia de seguridad de Android o de iCloud, el sistema operativo puede incluir los datos de la app en tu copia, bajo tu cuenta de Google o de Apple.

No vendemos tus datos ni los usamos para publicidad. La app no incluye herramientas de analítica ni de publicidad.

## Consentimiento

Al crear la cuenta aceptás esta política. Podés retirar tu consentimiento en cualquier momento borrando tu cuenta. [REVISAR: forma del consentimiento según los arts. 5 y 6 de la Ley 25.326.]

## Cuánto tiempo se guardan

- En el teléfono: mientras exista tu cuenta. Al borrar la cuenta se borran tu perfil, tu foto, tus looks guardados y "Mis looks". Si desinstalás la app, el sistema borra sus datos.
- En nuestro servidor: tu cuenta y tu perfil, mientras exista la cuenta; al borrarla se borran (también la huella del DNI). Además, cuántas veces usaste la IA por semana y por día, para aplicar los límites. [COMPLETAR: plazo de borrado de esos contadores y de los registros técnicos del servidor.]

## Tus derechos

Podés acceder a tus datos, rectificarlos, actualizarlos y pedir que se borren (arts. 14, 15 y 16 de la Ley 25.326):

- Desde la app: Perfil > Privacidad y datos (ver y copiar tus datos), Editar perfil (corregir) y Configuración de la cuenta > Eliminar cuenta (borrar).
- Por email a {{privacyEmail}}.

El titular de los datos personales tiene la facultad de ejercer el derecho de acceso a los mismos en forma gratuita a intervalos no inferiores a seis meses, salvo que se acredite un interés legítimo al efecto conforme lo establecido en el artículo 14, inciso 3 de la Ley N° 25.326. La Agencia de Acceso a la Información Pública, en su carácter de Órgano de Control de la Ley N° 25.326, tiene la atribución de atender las denuncias y reclamos que interpongan quienes resulten afectados en sus derechos por incumplimiento de las normas vigentes en materia de protección de datos personales. [REVISAR: texto vigente de la leyenda exigida por la AAIP e inscripción de la base de datos en el Registro Nacional.]

## Menores de edad

Para crear una cuenta hay que tener al menos {{minimumAge}} años. [REVISAR: edad mínima, consentimiento de padres o tutores (art. 26 del Código Civil y Comercial) y Ley 26.061.]

La edad se calcula con la fecha de nacimiento que declarás.

## Seguridad

Los datos están en el almacenamiento privado de la app, al que otras apps no pueden acceder. La contraseña se guarda con hash y sal. La base de datos del teléfono está cifrada (ChaCha20-Poly1305) con una clave que guarda el sistema (Android Keystore o Keychain de iOS) y que no sale del teléfono: una copia del archivo no se puede leer. Quien tenga tu teléfono desbloqueado con la app abierta sí podría ver tus datos. Usá un bloqueo de pantalla.

## Cambios

Si cambiamos esta política, vamos a publicar la nueva versión con su fecha de vigencia. [REVISAR: cómo se avisa y si hay que volver a pedir la aceptación; hoy la app no guarda qué versión aceptaste.]

## Contacto

{{controllerName}} · {{privacyEmail}} · Soporte: {{supportContact}}
