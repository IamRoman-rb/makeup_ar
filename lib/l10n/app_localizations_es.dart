// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'App Maquillaje AR';

  @override
  String get discoverLooks => 'Descubrir Looks';

  @override
  String get searchHint => 'Busca filtros o marcas...';

  @override
  String get categoryAll => 'Todo';

  @override
  String get categoryLips => 'Labios';

  @override
  String get categoryEyes => 'Ojos';

  @override
  String get categoryComplexion => 'Rostro';

  @override
  String noLooksFound(Object category) {
    return 'No se encontraron looks en la categoría $category.';
  }

  @override
  String noResultsFor(Object category, Object query) {
    return 'No hay resultados para \"$query\" en $category.';
  }

  @override
  String get welcomeBack => 'Bienvenido de nuevo';

  @override
  String get loginSubtitle => 'Ingresa tus datos para iniciar sesión.';

  @override
  String get emailOrUser => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get logIn => 'INICIAR SESIÓN';

  @override
  String get noAccount => '¿No tienes una cuenta? ';

  @override
  String get signUp => 'Regístrate';

  @override
  String get createProfile => 'Crea tu Perfil';

  @override
  String get joinSubtitle =>
      'Únete a GLAMOUR para una experiencia cosmética única.';

  @override
  String get fullName => 'Nombre y Apellido';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get dob => 'Fecha de Nacimiento';

  @override
  String get skinType => 'Tipo de Piel';

  @override
  String get skinTone => 'Tono de Piel';

  @override
  String get personalTastes => 'Gustos Personales';

  @override
  String get createAccount => 'Crear Cuenta';

  @override
  String get editProfile => 'Editar Perfil';

  @override
  String get updateProfile => 'Actualizar Perfil';

  @override
  String get skinTypeLabel => 'TIPO PIEL';

  @override
  String get toneLabel => 'TONO';

  @override
  String get savedLooks => 'Looks\nGuardados';

  @override
  String get tutorials => 'Tutoriales';

  @override
  String get favorites => 'Favoritos';

  @override
  String get mySavedLooks => 'Mis Looks Guardados';

  @override
  String get viewAll => 'Ver Todos >';

  @override
  String get settings => 'Configuración';

  @override
  String get accountSettings => 'Ajustes de la cuenta';

  @override
  String get appLanguage => 'Idioma de la app';

  @override
  String get logOut => 'Cerrar Sesión';

  @override
  String get security => 'Seguridad';

  @override
  String get changePassword => 'Cambiar Contraseña';

  @override
  String get changePasswordDesc =>
      'Ingresá tu contraseña actual y elegí una nueva.';

  @override
  String get dangerZone => 'Zona de Peligro';

  @override
  String get deleteAccount => 'Eliminar Cuenta';

  @override
  String get deleteAccountDesc =>
      'Se borran de este teléfono tu cuenta, tu perfil, tu foto, tus looks guardados y Mis looks. No se puede deshacer. Si tenés VIP, borrar la cuenta no cancela la suscripción: cancelala en la tienda.';

  @override
  String get deleteMyAccountBtn => 'Eliminar Mi Cuenta';

  @override
  String get selectLanguageTitle => 'Idioma / Language';

  @override
  String get selectLanguageDesc =>
      'Selecciona tu idioma preferido para la aplicación.';

  @override
  String get saved => 'Guardado';

  @override
  String get save => 'Guardar';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get effectOn => 'Efecto Act.';

  @override
  String get effectOff => 'Efecto Inact.';

  @override
  String get profileUpdated => '¡Perfil actualizado con éxito!';

  @override
  String get errorSaving => 'Error al guardar:';

  @override
  String get loginFirst => 'Por favor, inicia sesión primero.';

  @override
  String get noSavedLooks =>
      'Aún no has guardado ningún look.\n¡Explora el catálogo para encontrar tus favoritos!';

  @override
  String get unknownLook => 'Look desconocido';

  @override
  String get explore => 'Explorar';

  @override
  String get profile => 'Perfil';

  @override
  String get mirror => 'Espejo';

  @override
  String get viewTutorial => 'Ver tutorial';

  @override
  String get testFilterNone => 'Sin filtro';

  @override
  String get testFilterIntensity => 'Intensidad';

  @override
  String get testFilterNote =>
      'Motor nuevo (beta): cada look se aplica completo con seguimiento facial. La primera vez tarda unos segundos en cargar.';

  @override
  String get testFilterShowPoints => 'Ver puntos';

  @override
  String get testFilterZoneAll => 'Todo';

  @override
  String get testFilterZoneLips => 'Labios';

  @override
  String get testFilterZoneEyes => 'Ojos';

  @override
  String get testFilterZoneCheeks => 'Mejillas';

  @override
  String get testFilterZoneSkin => 'Piel';

  @override
  String get testFilterUnavailable =>
      'El maquillaje en vivo no está disponible en este equipo. Se muestra el espejo normal.';

  @override
  String get testFilterScreenCaptured =>
      'Por privacidad, la cámara se oculta mientras la pantalla se graba o se duplica.';

  @override
  String get testFilterCompare => 'Mantené para comparar';

  @override
  String get testFilterFinishMatte => 'Mate';

  @override
  String get testFilterFinishSatin => 'Satinado';

  @override
  String get testFilterFinishGloss => 'Brillo';

  @override
  String get testFilterFinishShimmer => 'Shimmer';

  @override
  String get fillRequiredFields =>
      'Por favor completa todos los campos requeridos';

  @override
  String get registrationError => 'Error de registro';

  @override
  String get stepByStepTitle => 'Guía Paso a Paso';

  @override
  String get stepLabel => 'PASO';

  @override
  String get backBtn => 'Atrás';

  @override
  String get finishBtn => 'Terminar';

  @override
  String get nextStepBtn => 'Siguiente';

  @override
  String get tutStep1Title => 'Luminous Foundation';

  @override
  String get tutStep1Desc =>
      'Aplica unas gotas de la base en el centro de tu rostro. Difumina hacia afuera usando una brocha o esponja húmeda para lograr un acabado natural, radiante y uniforme.';

  @override
  String get tutStep2Title => 'Velvet Liquid Blush';

  @override
  String get tutStep2Desc =>
      'Coloca tres pequeños puntos de rubor líquido en los pómulos altos. Difumina rápidamente con ligeros toques hacia las sienes para conseguir un efecto lifting espectacular.';

  @override
  String get tutStep3Title => 'Gold Highlighter';

  @override
  String get tutStep3Desc =>
      'Aplica suavemente el iluminador en los puntos altos de tu rostro: parte superior de los pómulos, puente de la nariz y arco de cupido para un brillo deslumbrante.';

  @override
  String get tryOnAr => 'Probar en AR';

  @override
  String get studioTitle => 'Studio IA';

  @override
  String get studioMenuStudio => 'Crear con IA (Studio)';

  @override
  String get studioMenuSteps => 'Editar pasos del tutorial';

  @override
  String get studioPromptHint =>
      'Describí el look (ej.: labios góticos y rubor naranja)';

  @override
  String get studioGenerate => 'Generar';

  @override
  String get studioRemixHint => 'Ajuste (ej.: más natural, tonos más cálidos)';

  @override
  String get studioRemix => 'Remix';

  @override
  String get studioNote =>
      'Studio: elegí una variante y ajustala antes de publicar.';

  @override
  String get studioEmpty => 'Escribí un pedido y tocá Generar.';

  @override
  String get studioSaveDraft => 'Guardar borrador';

  @override
  String get studioPublish => 'Publicar';

  @override
  String get studioDrafts => 'Borradores';

  @override
  String get studioNoDrafts => 'No hay borradores.';

  @override
  String get studioDeleteDraft => 'Borrar borrador';

  @override
  String get studioSaved => 'Borrador guardado.';

  @override
  String get studioPublished => 'Look publicado en el catálogo.';

  @override
  String get studioSaveError => 'No se pudo guardar. Revisá la conexión.';

  @override
  String get studioName => 'Nombre';

  @override
  String get studioCategory => 'Categoría';

  @override
  String get studioImageUrl => 'URL de la imagen (opcional)';

  @override
  String get studioCancel => 'Cancelar';

  @override
  String get studioAccept => 'Aceptar';

  @override
  String get studioRemove => 'Quitar';

  @override
  String get studioColorHex => 'Color (#RRGGBB)';

  @override
  String get studioFinish => 'Acabado';

  @override
  String get studioLayerLips => 'Labial';

  @override
  String get studioLayerLipLiner => 'Delineado de labios';

  @override
  String get studioLayerCheeks => 'Rubor';

  @override
  String get studioLayerFoundation => 'Base';

  @override
  String get studioLayerContour => 'Contorno';

  @override
  String get studioLayerHighlight => 'Iluminador';

  @override
  String get studioLayerEyeLiner => 'Delineado';

  @override
  String get studioLayerLashes => 'Pestañas';

  @override
  String studioLayerShadow(int index) {
    return 'Sombra $index';
  }

  @override
  String get studioFallback =>
      'La IA no devolvió variantes válidas: se muestra el preset más parecido.';

  @override
  String get studioErrorAuth => 'Iniciá sesión para usar el Studio.';

  @override
  String get studioErrorAdmin =>
      'Solo los administradores pueden generar looks.';

  @override
  String get studioErrorInput =>
      'El pedido tiene que tener entre 1 y 300 caracteres.';

  @override
  String get studioErrorQuota => 'Se agotó la cuota de hoy. Probá mañana.';

  @override
  String get studioErrorUnavailable =>
      'El generador no responde. Probá de nuevo en un rato.';

  @override
  String get studioErrorAppCheck =>
      'La app no pasó la verificación (App Check).';

  @override
  String get studioErrorUnknown => 'No se pudo generar.';

  @override
  String get studioFromPhoto => 'Desde foto';

  @override
  String get studioPalette => 'Paleta de producto';

  @override
  String get studioPhotoNoticeTitle => 'Foto de referencia';

  @override
  String get studioPhotoNotice =>
      'La foto se analiza en este teléfono: no se sube ni se guarda. Usá fotos propias o con permiso de la persona que aparece.';

  @override
  String get studioContinue => 'Continuar';

  @override
  String get studioPhotoNoFace => 'No se encontró una cara en la foto.';

  @override
  String get studioPhotoSmall =>
      'La cara es muy chica: usá una foto más cercana.';

  @override
  String get studioPhotoProfile =>
      'La cara está girada: usá una foto de frente.';

  @override
  String get studioPhotoBad => 'No se pudo analizar la foto.';

  @override
  String get studioPhotoFaithful => 'Foto · fiel';

  @override
  String get studioPhotoBolder => 'Foto · intensa';

  @override
  String get studioPhotoSubtler => 'Foto · sutil';

  @override
  String get studioPhotoRough =>
      'Ajuste aproximado: revisá los colores en la vista previa.';

  @override
  String studioRegionConfidence(String layer, int percent) {
    return '$layer: $percent %';
  }

  @override
  String get studioPaletteEmpty => 'No se encontraron colores en la foto.';

  @override
  String get studioPalettePickLayer => '¿Dónde va este color?';

  @override
  String get studioNewShadow => 'Sombra nueva';

  @override
  String get studioQaTitle => 'Control de calidad';

  @override
  String get studioQaVisibility => 'Visibilidad';

  @override
  String get studioQaClipping => 'Saturación';

  @override
  String get studioQaConsistency => 'Tonos de piel';

  @override
  String get studioQaCoverage => 'Cobertura';

  @override
  String get studioQaCost => 'Rendimiento';

  @override
  String get studioQaOk => 'Bien';

  @override
  String get studioQaCostOk =>
      'Dentro de lo medido en el teléfono de referencia';

  @override
  String studioQaInvisible(String layer) {
    return '$layer: no se nota en ninguna piel';
  }

  @override
  String studioQaSubtle(String layer) {
    return '$layer: apenas se nota';
  }

  @override
  String studioQaWashedOut(String layer) {
    return '$layer: color muy saturado, se lava con la luz';
  }

  @override
  String studioQaChalky(String layer) {
    return '$layer: queda como tiza en piel profunda';
  }

  @override
  String studioQaAshy(String layer) {
    return '$layer: se ve ceniza en piel profunda';
  }

  @override
  String studioQaFades(String layer) {
    return '$layer: no se nota en algunos tonos';
  }

  @override
  String get studioQaExtremeLiner => 'Delineado y wing al máximo';

  @override
  String get studioQaMaskFoundation => 'Base muy cubritiva (efecto máscara)';

  @override
  String get studioQaHeavyBlush => 'Rubor muy grande e intenso';

  @override
  String get studioQaEffects =>
      '3 efectos a la vez: combinación no medida en el teléfono de referencia';

  @override
  String get studioQaBlocked => 'Corregí lo marcado en rojo para publicar.';

  @override
  String get studioLayerIris => 'Iris (lentes de color)';

  @override
  String get studioLayerBrows => 'Cejas';

  @override
  String get myAiLooksTitle => 'Mis looks con IA';

  @override
  String get myAiLooksPromptHint =>
      'Describí el look (ej.: labios rojos y delineado gráfico)';

  @override
  String myAiLooksWeeklyLimit(int count) {
    return 'Hasta $count por semana con el VIP';
  }

  @override
  String get myAiLooksGenerate => 'Generar';

  @override
  String get myAiLooksVariants => 'Elegí una variante';

  @override
  String get myAiLooksSuggestion => 'Sugerencia';

  @override
  String get myAiLooksTry => 'Probar';

  @override
  String get myAiLooksSave => 'Guardar';

  @override
  String get myAiLooksSaved => 'Guardado en tus looks';

  @override
  String get myAiLooksSavedTitle => 'Guardados';

  @override
  String get myAiLooksEmpty => 'Todavía no guardaste looks con IA.';

  @override
  String get myAiLooksDelete => 'Borrar';

  @override
  String myAiLooksDeleteConfirm(String name) {
    return '¿Borrar \"$name\"?';
  }

  @override
  String myAiLooksErrorQuota(int count) {
    return 'Ya creaste tus $count looks con IA de esta semana. Se renuevan el lunes.';
  }

  @override
  String myAiLooksErrorFull(int count) {
    return 'Ya tenés $count looks guardados. Borrá uno para guardar otro.';
  }

  @override
  String get myAiLooksErrorLogin => 'Iniciá sesión para crear looks.';

  @override
  String get myAiLooksErrorGeneric => 'No se pudo completar. Probá de nuevo.';

  @override
  String get myAiLooksFallback =>
      'La IA no respondió: te sugerimos un look parecido.';

  @override
  String myAiLooksInvalidPrompt(int max) {
    return 'Escribí entre 1 y $max caracteres.';
  }

  @override
  String loginError(String details) {
    return 'No se pudo iniciar sesión: $details';
  }

  @override
  String errorWithDetails(String details) {
    return 'Error: $details';
  }

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get catalogCreateLookTooltip => 'Crear look (admin)';

  @override
  String catalogLoadError(String details) {
    return 'Error al cargar los looks: $details';
  }

  @override
  String get filterEditorNewTitle => 'Nuevo look';

  @override
  String get filterEditorEditTitle => 'Editar look';

  @override
  String get filterEditorDefaultName => 'Nuevo look';

  @override
  String get filterEditorSaved => '¡Look guardado con éxito! 🚀';

  @override
  String filterEditorSaveError(String details) {
    return 'No se pudo guardar el look: $details';
  }

  @override
  String get filterEditorDeleteTitle => '¿Eliminar look?';

  @override
  String get filterEditorDeleteBody => 'Esta acción no se puede deshacer.';

  @override
  String get filterEditorDeleted => 'Look eliminado 🗑️';

  @override
  String get filterEditorAdminOnly =>
      'Solo un administrador puede crear o editar looks.';

  @override
  String get filterEditorDeleteTooltip => 'Eliminar look';

  @override
  String get filterEditorName => 'Nombre del look';

  @override
  String get filterEditorCategory => 'Categoría';

  @override
  String get filterEditorCoverUrl => 'URL de imagen de portada (opcional)';

  @override
  String get filterEditorVideoUrl =>
      'URL del video del tutorial (opcional, solo VIP)';

  @override
  String get filterEditorSteps => 'Pasos del tutorial';

  @override
  String get filterEditorAddStep => 'Agregar paso';

  @override
  String get filterEditorNoSteps => 'Todavía no hay pasos.';

  @override
  String filterEditorStep(int number) {
    return 'Paso $number';
  }

  @override
  String get filterEditorRemoveStep => 'Eliminar paso';

  @override
  String get filterEditorStepTitle => 'Título';

  @override
  String get filterEditorStepImage => 'URL de imagen (opcional)';

  @override
  String get filterEditorStepDescription => 'Descripción / instrucciones';

  @override
  String get stepsEmpty => 'Todavía no hay pasos cargados para este look.';

  @override
  String get tutorialNoVideoTitle => 'Sin video para este look';

  @override
  String get tutorialNoVideoBody =>
      'Todavía no cargamos un video para este tutorial.';

  @override
  String get tutorialVipTitle => 'Tutorial VIP';

  @override
  String get tutorialVipBody => 'Desbloquea los secretos de este look.';

  @override
  String get becomeVip => 'Hazte VIP';

  @override
  String profileLoadError(String details) {
    return 'Error al cargar el perfil: $details';
  }

  @override
  String get profileNoData => 'No encontramos los datos de tu perfil.';

  @override
  String profilePreferences(String list) {
    return 'Preferencias: $list';
  }

  @override
  String get profileDefaultBio =>
      'Explorando estéticas elegantes y minimalistas.';

  @override
  String get skinTypeCombined => 'Mixta';

  @override
  String get skinTypeOily => 'Grasa';

  @override
  String get skinTypeDry => 'Seca';

  @override
  String get skinTypeSensitive => 'Sensible';

  @override
  String get skinToneLight => 'Clara';

  @override
  String get skinToneMedium => 'Media';

  @override
  String get skinToneTan => 'Trigueña';

  @override
  String get skinToneDeep => 'Oscura';

  @override
  String get prefNatural => 'Natural';

  @override
  String get prefGlamour => 'Glamour';

  @override
  String get prefMinimalist => 'Minimalista';

  @override
  String get prefBold => 'Audaz';

  @override
  String get prefSkincare => 'Cuidado de la piel';

  @override
  String get vipUnavailable => 'El VIP no está disponible en esta versión.';

  @override
  String vipLoadError(String details) {
    return 'No se pudo cargar el catálogo VIP.\n$details';
  }

  @override
  String get vipPurchased =>
      '¡Listo, ya eres VIP! 🎉 Se activa en unos segundos.';

  @override
  String vipPurchaseError(String details) {
    return 'No se pudo completar la compra: $details';
  }

  @override
  String get vipRestored =>
      '¡Encontramos tu suscripción VIP! 🎉 Se activa en unos segundos.';

  @override
  String get vipNothingToRestore =>
      'No encontramos ninguna compra para restaurar.';

  @override
  String get vipRestore => 'Restaurar compras';

  @override
  String get vipNoPlans => 'Todavía no hay ningún plan VIP configurado.';

  @override
  String get vipHeadline =>
      'Desbloqueá la IA (crear looks y preguntarle a la guía) y los videos de los tutoriales';

  @override
  String get signupPhotoFailed =>
      'Tu cuenta se creó, pero no pudimos guardar la foto. Puedes agregarla después desde tu perfil.';

  @override
  String get startupError => 'No se pudo iniciar la app. Revisa tu conexión.';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get coachGuideMe => 'Guíame';

  @override
  String get coachTitle => 'Guía de maquillaje';

  @override
  String get coachIntroTitle => 'Antes de empezar';

  @override
  String get coachIntroBody =>
      'Para más precisión, empezá con la cara lavada y tomá una referencia. Todo se mide en el teléfono: no se guarda ni se sube ninguna imagen.';

  @override
  String get coachTakeReference => 'Tomar referencia';

  @override
  String get coachSkip => 'Saltear';

  @override
  String get coachTakingReference => 'Quedate quieta mirando a la cámara…';

  @override
  String get coachReferenceFailed =>
      'No se pudo tomar la referencia. Seguimos sin ella.';

  @override
  String get coachHoldTarget => 'Mantené para ver el look';

  @override
  String get coachMute => 'Silenciar';

  @override
  String get coachUnmute => 'Activar voz';

  @override
  String get coachVoiceUnavailable =>
      'Tu teléfono no tiene voz para este idioma: las indicaciones quedan en pantalla.';

  @override
  String get coachNoZones =>
      'Este look no tiene zonas que la guía pueda revisar.';

  @override
  String get coachStarting => 'Mirá a la cámara para empezar.';

  @override
  String get coachDone => '¡Listo! Tu maquillaje coincide con el look.';

  @override
  String get coachLookAtCamera => 'Mirá de frente a la cámara.';

  @override
  String get coachComeCloser => 'Acercate un poco a la cámara.';

  @override
  String get coachMoreLight => 'Falta luz: buscá una luz pareja sobre la cara.';

  @override
  String coachVerdictOk(String zone) {
    return '$zone: ¡bien!';
  }

  @override
  String coachTooLittle(String zone) {
    return '$zone: falta color, sumá un poco más.';
  }

  @override
  String coachTooMuch(String zone) {
    return '$zone: hay de más, difuminá o quitá un poco.';
  }

  @override
  String coachTooDark(String zone) {
    return '$zone: quedó más oscuro que el look.';
  }

  @override
  String coachTooLight(String zone) {
    return '$zone: quedó más claro que el look.';
  }

  @override
  String coachOtherTone(String zone) {
    return '$zone: el tono no es el del look.';
  }

  @override
  String coachNotVisible(String zone) {
    return '$zone: no se ve bien, girá un poco hacia la cámara.';
  }

  @override
  String get coachLinerMissing =>
      'Delineado: falta, marcá la línea de las pestañas.';

  @override
  String get coachLinerThin => 'Delineado: quedó fino, engrosalo un poco.';

  @override
  String get coachLinerThick => 'Delineado: quedó grueso, afinalo.';

  @override
  String get coachWingShort =>
      'Delineado: la cola quedó corta, alargala hacia afuera.';

  @override
  String get coachWingLong => 'Delineado: la cola quedó larga, acortala.';

  @override
  String get coachLinerTooFar =>
      'Acercate a la cámara para revisar el delineado.';

  @override
  String get coachStepsTitle => 'Pasos del look';

  @override
  String get coachStepsIntro =>
      'No se pudo abrir la cámara para revisarte. Seguí los pasos en orden y tocá «Hecho» al terminar cada uno.';

  @override
  String coachStepColor(String zone, String amount) {
    return '$zone: aplicá el color de la muestra $amount.';
  }

  @override
  String get coachAmountLight => 'en una capa suave';

  @override
  String get coachAmountMedium => 'en cantidad media';

  @override
  String get coachAmountStrong => 'bien cubriente';

  @override
  String coachStepLiner(String width) {
    return 'Delineado: marcá la línea de las pestañas con un trazo $width.';
  }

  @override
  String coachStepLinerWing(String width) {
    return 'Delineado: marcá la línea de las pestañas con un trazo $width y terminá con una cola hacia afuera.';
  }

  @override
  String get coachLinerWidthThin => 'fino';

  @override
  String get coachLinerWidthMedium => 'medio';

  @override
  String get coachLinerWidthThick => 'grueso';

  @override
  String coachStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get coachStepNext => 'Hecho, siguiente';

  @override
  String get coachStepBack => 'Anterior';

  @override
  String get coachStepsFinished => '¡Terminaste todos los pasos del look!';

  @override
  String get coachStepsRestart => 'Empezar de nuevo';

  @override
  String get coachZoneLips => 'Labios';

  @override
  String get coachZoneLipLiner => 'Delineado de labios';

  @override
  String get coachZoneCheeks => 'Rubor';

  @override
  String get coachZoneEyeLiner => 'Delineado';

  @override
  String get coachZoneShadowLid => 'Sombra del párpado';

  @override
  String get coachZoneShadowCrease => 'Sombra del pliegue';

  @override
  String get coachZoneShadowOuterV => 'Sombra en la V externa';

  @override
  String get coachZoneShadowInnerCorner => 'Lagrimal';

  @override
  String get coachZoneShadowBrowBone => 'Bajo la ceja';

  @override
  String get coachZonePrimer => 'Primer';

  @override
  String get coachZoneFoundation => 'Base';

  @override
  String get coachZoneConcealer => 'Corrector';

  @override
  String get coachZoneBrows => 'Cejas';

  @override
  String get coachZoneLashes => 'Máscara de pestañas';

  @override
  String get coachZoneContour => 'Contorno';

  @override
  String get coachZoneHighlight => 'Iluminador';

  @override
  String get coachZoneSetting => 'Sellado';

  @override
  String get coachStepPrimer =>
      'Primer: con la piel limpia e hidratada, aplicá una capa fina de primer en toda la cara.';

  @override
  String get coachStepConcealer =>
      'Corrector: cubrí ojeras e imperfecciones con un tono igual o apenas más claro que la base y difuminá los bordes.';

  @override
  String get coachStepSetting =>
      'Sellado: aplicá polvo traslúcido en la zona T o rociá spray fijador a unos 20 cm de la cara.';

  @override
  String coachStepBrows(String amount) {
    return 'Cejas: rellená los huecos con el color de la muestra $amount, con trazos cortos en la dirección del vello, y peinalas.';
  }

  @override
  String coachStepLashes(String coats) {
    return 'Máscara de pestañas: $coats, desde la raíz hacia las puntas.';
  }

  @override
  String get coachLashCoatsOne => 'una capa';

  @override
  String get coachLashCoatsTwo => 'dos capas';

  @override
  String get coachLashCoatsMany =>
      'dos o tres capas, peinando entre una y otra';

  @override
  String coachStepContour(String amount) {
    return 'Contorno: aplicá el color de la muestra $amount bajo el pómulo, en las sienes, a lo largo de la mandíbula y a los lados de la nariz, y difuminá.';
  }

  @override
  String coachStepHighlight(String amount) {
    return 'Iluminador: aplicá el color de la muestra $amount en lo alto del pómulo, el puente de la nariz, el arco de cupido, el centro de la frente y el mentón.';
  }

  @override
  String get coachManualDone => 'Hecho';

  @override
  String get coachSkipZone => 'Pasar';

  @override
  String get coachSkipZoneHint =>
      'Pasar a la fase siguiente sin verificar esta';

  @override
  String get studioLocalOnly =>
      'La IA todavía no está conectada: se muestra el preset más parecido a tu pedido.';

  @override
  String get myAiLooksLocalOnly =>
      'La IA todavía no está conectada: te sugerimos un look parecido.';

  @override
  String get authErrorInvalidEmail => 'El correo no es válido.';

  @override
  String authErrorWeakPassword(int min) {
    return 'La contraseña debe tener al menos $min caracteres.';
  }

  @override
  String get authErrorEmailInUse => 'Ya hay una cuenta con ese correo.';

  @override
  String get authErrorWrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPassword => 'Contraseña nueva';

  @override
  String get passwordChanged => 'Contraseña cambiada.';

  @override
  String get changeBtn => 'Cambiar';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get termsOfService => 'Términos y condiciones';

  @override
  String get thirdPartyLicenses => 'Licencias de terceros';

  @override
  String get legalDraftBanner =>
      'BORRADOR — no publicar: faltan datos del responsable o la revisión legal.';

  @override
  String get legalLoadError => 'No se pudo abrir el documento.';

  @override
  String get privacyCenterTitle => 'Privacidad y datos';

  @override
  String get privacyCenterIntro =>
      'Tu cuenta y tu perfil se guardan solo en este teléfono. La cámara y las fotos que elegís se procesan en el teléfono y no se suben.';

  @override
  String get privacyYourData => 'Tus datos en este teléfono';

  @override
  String get privacyCopyData => 'Copiar mis datos';

  @override
  String get privacyDataCopied => 'Tus datos se copiaron al portapapeles.';

  @override
  String get privacyRightsTitle => 'Tus derechos';

  @override
  String privacyRightsBody(String contact) {
    return 'Acá podés ver y copiar tus datos; corregirlos en Editar perfil y borrarlos con Eliminar cuenta. Para otros pedidos escribí a: $contact';
  }

  @override
  String get manageSubscription => 'Gestionar o cancelar la suscripción';

  @override
  String get manageSubscriptionAndroid =>
      'Abrí Google Play > tu perfil > Pagos y suscripciones > Suscripciones, elegí esta app y tocá Cancelar suscripción.';

  @override
  String get manageSubscriptionIos =>
      'Abrí Ajustes > tu nombre > Suscripciones, elegí esta app y tocá Cancelar suscripción.';

  @override
  String get manageSubscriptionNote =>
      'Borrar la cuenta o desinstalar la app no cancela la suscripción.';

  @override
  String get manageSubscriptionLink => 'Enlace de la tienda';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace copiado.';

  @override
  String get signupAcceptLegal =>
      'Leí y acepto la política de privacidad y los términos y condiciones.';

  @override
  String get signupMustAccept =>
      'Para crear la cuenta tenés que aceptar la política de privacidad y los términos.';

  @override
  String signupUnderMinimumAge(int age) {
    return 'Para crear una cuenta tenés que tener al menos $age años.';
  }

  @override
  String get signupLocalNotice =>
      'Tu cuenta se guarda solo en este teléfono. Sin servidor no hay recuperación de contraseña por email.';

  @override
  String get profilePhotoNotice =>
      'Opcional. Se guarda solo en este teléfono, achicada y sin datos de ubicación.';

  @override
  String get profilePhotoA11y => 'Foto de perfil. Tocá para cambiarla.';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get deleteAccountPartial =>
      'Tu cuenta se borró, pero no se pudo quitar la foto de perfil. Desinstalar la app la borra.';

  @override
  String get deleteAccountError =>
      'No se pudo borrar la cuenta. No se cambió nada; probá de nuevo.';

  @override
  String vipPricePerPeriod(String price, String period) {
    return '$price cada $period';
  }

  @override
  String vipOneTime(String price) {
    return '$price, pago único';
  }

  @override
  String vipFreeTrial(String duration) {
    return 'Prueba gratis: $duration';
  }

  @override
  String vipIntroOffer(String price, String duration) {
    return 'Precio de introducción: $price durante $duration';
  }

  @override
  String vipAutoRenewNotice(String store) {
    return 'Las suscripciones se renuevan solas al final de cada período, al precio indicado, hasta que las canceles en $store. El cobro se hace en tu cuenta de $store al confirmar la compra. Cancelá antes de la renovación para que no se cobre el período siguiente. Borrar la cuenta o la app no cancela la suscripción.';
  }

  @override
  String vipPeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: 'día',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: 'semana',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: 'mes',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: 'año',
    );
    return '$_temp0';
  }

  @override
  String get cameraRationaleTitle => 'Acceso a la cámara';

  @override
  String get cameraRationaleBody =>
      'La cámara muestra en vivo el maquillaje virtual y la guía de maquillaje. Las imágenes se procesan en este teléfono: no se graban ni se envían.';

  @override
  String get cameraRationaleContinue => 'Continuar';

  @override
  String get cameraRationaleNotNow => 'Ahora no';

  @override
  String get cameraDeniedBody =>
      'Sin acceso a la cámara no se puede mostrar el maquillaje en vivo. Podés permitirlo cuando quieras.';

  @override
  String get cameraAllow => 'Permitir cámara';

  @override
  String get cameraOpenSettings => 'Abrir ajustes';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get saveLookTooltip => 'Guardar look';

  @override
  String get unsaveLookTooltip => 'Quitar de guardados';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Día';

  @override
  String get themeDark => 'Noche';

  @override
  String get appearanceDesc =>
      'Elegí el modo día o noche, o seguí el del teléfono.';

  @override
  String coachTooVivid(String zone) {
    return '$zone: el color quedó muy intenso.';
  }

  @override
  String coachTooMuted(String zone) {
    return '$zone: el color quedó apagado.';
  }

  @override
  String get coachTipLipsMore =>
      'Sumá otra capa fina y presioná los labios con un pañuelo.';

  @override
  String get coachTipLipsLess =>
      'Presioná un pañuelo sobre los labios para retirar el exceso.';

  @override
  String get coachTipLipsVivid =>
      'Presioná un pañuelo y difuminá el borde con la yema del dedo.';

  @override
  String get coachTipLipsMuted => 'Aplicá directo del labial, sin difuminar.';

  @override
  String get coachTipCheeksMore =>
      'Cargá poco producto en la brocha y sumalo de a poco.';

  @override
  String get coachTipCheeksLess =>
      'Difuminá con la brocha limpia en círculos hacia la sien.';

  @override
  String get coachTipCheeksVivid =>
      'Pasá la esponja con un poco de base para suavizarlo.';

  @override
  String get coachTipCheeksMuted =>
      'Sumá otra pasada suave del mismo producto.';

  @override
  String get coachTipEyesMore =>
      'Tomá más producto y aplicalo dando toquecitos.';

  @override
  String get coachTipEyesLess => 'Difuminá el borde con un pincel limpio.';

  @override
  String get coachTipEyesVivid =>
      'Difuminá con un pincel limpio y un tono piel encima.';

  @override
  String get coachTipEyesMuted =>
      'Humedecé apenas el pincel para que el color rinda más.';

  @override
  String get coachTipLinerMissing =>
      'Marcá la línea en trazos cortos, de adentro hacia afuera.';

  @override
  String get coachTipLinerThin =>
      'Repasá pegado a las pestañas, en trazos cortos.';

  @override
  String get coachTipLinerThick => 'Limpiá el borde de arriba con un hisopo.';

  @override
  String get coachTipWingShort =>
      'Alargá la cola siguiendo la línea del párpado inferior.';

  @override
  String get coachTipWingLong =>
      'Acortá la punta con un hisopo y un poco de desmaquillante.';

  @override
  String get coachTipBrowsMore =>
      'Rellená con trazos cortos en la dirección del pelo.';

  @override
  String get coachTipBrowsLess =>
      'Peiná la ceja con el cepillo para suavizarla.';

  @override
  String get coachTipBaseMore => 'Sumá otra capa fina con la esponja húmeda.';

  @override
  String get coachTipBaseLess =>
      'Pasá la esponja húmeda limpia para retirar el exceso.';

  @override
  String get coachTipTooDark =>
      'Probá un tono más claro, o aplicá menos y difuminá.';

  @override
  String get coachTipTooLight =>
      'Probá un tono más oscuro, o sumá producto de a poco.';

  @override
  String get coachTipOtherTone =>
      'Revisá que el producto sea del mismo tono que el look.';

  @override
  String get coachSummaryTitle => 'Resumen';

  @override
  String get coachOutcomeRightAway => 'bien de entrada';

  @override
  String get coachOutcomeCorrected => 'corregido';

  @override
  String get coachOutcomeSkipped => 'pasado sin verificar';

  @override
  String get coachOutcomeManual => 'a mano';

  @override
  String get coachOutcomePending => 'pendiente';

  @override
  String get coachBackToLook => 'Volver al look';

  @override
  String coachHeavierLeft(String zone) {
    return '$zone: quedó más cargado del lado izquierdo.';
  }

  @override
  String coachHeavierRight(String zone) {
    return '$zone: quedó más cargado del lado derecho.';
  }

  @override
  String get coachTipUneven =>
      'Difuminá ese lado o sumá un poco del otro hasta que se vean iguales.';

  @override
  String get coachZoneShadowLowerLid => 'Párpado inferior';

  @override
  String get studioLayerConcealer => 'Corrector';

  @override
  String get studioLayerLipGradient => 'Degradé de labios';

  @override
  String studioSparkleColor(String layer) {
    return 'Destellos: $layer';
  }

  @override
  String get studioSparkleWhite => 'Destellos blancos';

  @override
  String get studioEffectGlitter => 'Glitter';

  @override
  String get ageScanTitle => 'Verificación de edad';

  @override
  String get ageScanConsentBody =>
      'La app es solo para mayores de 18 años. Para comprobarlo, la cámara estima tu edad durante unos segundos. Es un dato biométrico: se procesa solo en este teléfono, no se guardan la imagen ni el resultado y nada sale del teléfono. Solo se usa el sí o el no para crear tu cuenta. Mientras uses la cámara, el mismo control se repite cada pocos segundos.';

  @override
  String get ageScanAccept => 'Acepto, empezar';

  @override
  String get ageScanCancel => 'Cancelar';

  @override
  String get ageScanLook =>
      'Mirá a la cámara con buena luz y la cara descubierta.';

  @override
  String ageScanProgress(int done, int total) {
    return 'Leyendo… $done de $total';
  }

  @override
  String get ageScanTimedOut =>
      'No pudimos ver bien tu cara. Probá con más luz y de frente a la cámara.';

  @override
  String get ageScanRetry => 'Reintentar';

  @override
  String get ageScanDeclined =>
      'Sin la verificación de edad no se puede crear la cuenta.';

  @override
  String get ageScanMinor =>
      'No podemos crear la cuenta: el control de edad indica que podrías ser menor de 18 años. La estimación puede equivocarse, pero por ahora no hay otra forma de verificar la edad.';

  @override
  String get ageBlockedLive =>
      'La cámara se cerró: el control de edad indica que podrías ser menor de 18 años. La app es solo para personas adultas.';

  @override
  String get ageBlockedBack => 'Volver';

  @override
  String get privacyAgeCheck =>
      'Control de edad: con tu consentimiento, la cámara estima en el teléfono si podrías ser menor de 18 años. No se guardan la imagen ni el resultado, por eso no aparece entre tus datos.';

  @override
  String get appLockTitle => 'App bloqueada';

  @override
  String get appLockMessage =>
      'Desbloqueá con la huella, la cara, el patrón o el PIN del teléfono para entrar.';

  @override
  String get appLockUnlock => 'Desbloquear';

  @override
  String get appLockReason => 'Desbloqueá para entrar a la app';

  @override
  String get appLockCameraReason => 'Desbloqueá para abrir la cámara';

  @override
  String get appLockCameraLocked =>
      'La cámara está bloqueada. Desbloqueá con el bloqueo del teléfono para usarla.';

  @override
  String get appLockNotConfigured =>
      'Tu teléfono no tiene bloqueo de pantalla: configurá uno para proteger la app.';

  @override
  String get appLockSetting => 'Bloquear con el bloqueo del teléfono';

  @override
  String get appLockSettingDesc =>
      'Pide la huella, la cara, el patrón o el PIN al abrir la app, al volver después de 30 segundos y al abrir la cámara. La app no ve esos datos: el teléfono solo responde sí o no.';

  @override
  String get appLockDisableReason => 'Desbloqueá para apagar el bloqueo';

  @override
  String myAiLooksWeeklyLeft(int left, int total) {
    return 'Te quedan $left de $total esta semana';
  }

  @override
  String get myAiLooksUnlimited => 'Sin límite (admin)';

  @override
  String get myAiLooksNeedVip => 'Crear looks con IA es parte del VIP.';

  @override
  String get aiBecomeVip => 'Hacete VIP';

  @override
  String get aiContinue => 'Continuar';

  @override
  String get coachAskTooltip => 'Preguntarle a la IA';

  @override
  String get coachAskTitle => 'Preguntale a la guía';

  @override
  String get coachAskIntro =>
      'Preguntá lo que necesites sobre este look. La IA (Claude) recibe tu pregunta y lo que midió la guía, nunca la imagen de la cámara.';

  @override
  String get coachAskHint => 'Escribí tu pregunta';

  @override
  String get coachAskSend => 'Enviar';

  @override
  String get coachAskListen => 'Preguntar por voz';

  @override
  String get coachAskStopListening => 'Dejar de escuchar';

  @override
  String get coachAskListening => 'Te escucho…';

  @override
  String get coachAskThinking => 'Pensando…';

  @override
  String get coachAskYou => 'Vos';

  @override
  String get coachAskAi => 'Guía con IA';

  @override
  String coachAskLeft(int count) {
    return 'Te quedan $count preguntas hoy';
  }

  @override
  String get coachAskQuota =>
      'Ya usaste las preguntas de hoy. La guía sigue con sus indicaciones.';

  @override
  String get coachAskNeedVip => 'Preguntarle a la IA es parte del VIP.';

  @override
  String get coachAskOffline =>
      'Sin conexión con la IA. La guía sigue con sus indicaciones.';

  @override
  String get coachAskUnavailable =>
      'La IA no está disponible ahora. Probá en un rato.';

  @override
  String get coachAskRefused =>
      'La IA no pudo responder eso. Probá preguntarlo de otra forma.';

  @override
  String get coachAskError => 'No se pudo enviar la pregunta.';

  @override
  String get coachMicPermission =>
      'Para preguntar por voz hace falta el permiso del micrófono. Lo que digas se pasa a texto con el reconocimiento de voz del teléfono y solo se envía el texto; la app no graba audio.';

  @override
  String get coachMicDenied =>
      'Sin permiso del micrófono: escribí la pregunta.';

  @override
  String get coachMicNoMatch => 'No te escuché bien. Probá de nuevo.';

  @override
  String get coachMicUnavailable =>
      'El reconocimiento de voz no está disponible en este teléfono: escribí la pregunta.';

  @override
  String get coachMicNetwork => 'El reconocimiento de voz necesita conexión.';
}
