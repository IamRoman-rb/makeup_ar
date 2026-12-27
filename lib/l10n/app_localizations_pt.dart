// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'App Maquiagem AR';

  @override
  String get discoverLooks => 'Descobrir Looks';

  @override
  String get searchHint => 'Pesquisar filtros ou marcas...';

  @override
  String get categoryAll => 'Tudo';

  @override
  String get categoryLips => 'Lábios';

  @override
  String get categoryEyes => 'Olhos';

  @override
  String get categoryComplexion => 'Pele';

  @override
  String get categoryDay => 'Dia';

  @override
  String get categoryNight => 'Noite de festa';

  @override
  String get categoryCocktail => 'Coquetel';

  @override
  String get categoryGothic => 'Gótico';

  @override
  String noLooksFound(Object category) {
    return 'Nenhum look encontrado na categoria $category.';
  }

  @override
  String noResultsFor(Object category, Object query) {
    return 'Nenhum resultado para \"$query\" em $category.';
  }

  @override
  String get welcomeBack => 'Bem-vindo de volta';

  @override
  String get loginSubtitle => 'Insira seus dados para entrar.';

  @override
  String get emailOrUser => 'E-mail ou Usuário';

  @override
  String get password => 'Senha';

  @override
  String get forgotPassword => 'Esqueceu sua senha?';

  @override
  String get forgotPasswordTitle => 'Recuperar a senha';

  @override
  String get forgotPasswordIntro =>
      'Digite o e-mail da sua conta e enviamos um código para criar uma senha nova. Você também pode fazer isso no site do Glamur.';

  @override
  String get forgotPasswordSendCode => 'Enviar o código';

  @override
  String forgotPasswordCodeSent(String email) {
    return 'Se $email tiver uma conta, enviamos um código de 6 números. Confira também o spam.';
  }

  @override
  String get forgotPasswordCode => 'Código de 6 números';

  @override
  String get forgotPasswordNewPassword => 'Senha nova';

  @override
  String get forgotPasswordConfirm => 'Repita a senha nova';

  @override
  String get forgotPasswordMismatch => 'As senhas não coincidem.';

  @override
  String get forgotPasswordChange => 'Trocar a senha';

  @override
  String get forgotPasswordResend => 'Enviar outro código';

  @override
  String get forgotPasswordResent =>
      'Se passou mais de um minuto, enviamos um código novo (o anterior deixa de valer).';

  @override
  String get forgotPasswordOtherEmail => 'Usar outro e-mail';

  @override
  String get forgotPasswordInvalidCode =>
      'O código não é válido ou já venceu. Peça um novo.';

  @override
  String get forgotPasswordMalformedCode => 'O código tem 6 números.';

  @override
  String get forgotPasswordUnavailable =>
      'Agora não é possível recuperar a senha. Tente mais tarde ou fale com o suporte.';

  @override
  String get forgotPasswordNoServer =>
      'As contas desta versão ficam só no celular: não há um servidor que possa enviar o código.';

  @override
  String get forgotPasswordDone =>
      'Pronto: você trocou a senha. Encerramos as sessões abertas em outros dispositivos.';

  @override
  String get logIn => 'ENTRAR';

  @override
  String get noAccount => 'Não tem uma conta? ';

  @override
  String get signUp => 'Cadastre-se';

  @override
  String get createProfile => 'Crie seu Perfil';

  @override
  String get joinSubtitle =>
      'Junte-se ao GLAMUR para uma experiência cosmética única.';

  @override
  String get fullName => 'Nome Completo';

  @override
  String get email => 'E-mail';

  @override
  String get dob => 'Data de Nascimento';

  @override
  String get skinType => 'Tipo de Pele';

  @override
  String get skinTone => 'Tom de Pele';

  @override
  String get personalTastes => 'Gostos Pessoais';

  @override
  String get createAccount => 'Criar Conta';

  @override
  String get editProfile => 'Editar Perfil';

  @override
  String get updateProfile => 'Atualizar Perfil';

  @override
  String get skinTypeLabel => 'TIPO DE PELE';

  @override
  String get toneLabel => 'TOM';

  @override
  String get savedLooks => 'Looks\nSalvos';

  @override
  String get tutorials => 'Tutoriais';

  @override
  String get favorites => 'Favoritos';

  @override
  String get mySavedLooks => 'Meus Looks Salvos';

  @override
  String get viewAll => 'Ver Todos >';

  @override
  String get settings => 'Configurações';

  @override
  String get accountSettings => 'Configurações da Conta';

  @override
  String get appLanguage => 'Idioma do App';

  @override
  String get logOut => 'Sair';

  @override
  String get security => 'Segurança';

  @override
  String get changePassword => 'Mudar Senha';

  @override
  String get changePasswordDesc => 'Digite sua senha atual e escolha uma nova.';

  @override
  String get dangerZone => 'Zona de Perigo';

  @override
  String get deleteAccount => 'Excluir Conta';

  @override
  String get deleteAccountDesc =>
      'São apagados deste telefone sua conta, seu perfil, sua foto, seus looks salvos e Meus looks. Não é possível desfazer. Se você tem VIP, ele se perde com a conta.';

  @override
  String get deleteMyAccountBtn => 'Excluir Minha Conta';

  @override
  String get selectLanguageTitle => 'Idioma / Language';

  @override
  String get selectLanguageDesc =>
      'Selecione seu idioma preferido para o aplicativo.';

  @override
  String get saved => 'Salvo';

  @override
  String get save => 'Salvar';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get effectOn => 'Efeito Ativ.';

  @override
  String get effectOff => 'Efeito Desat.';

  @override
  String get profileUpdated => 'Perfil atualizado com sucesso!';

  @override
  String get errorSaving => 'Erro ao salvar:';

  @override
  String get loginFirst => 'Por favor, faça login primeiro.';

  @override
  String get noSavedLooks =>
      'Você ainda não salvou nenhum look.\nExplore o catálogo para encontrar seus favoritos!';

  @override
  String get unknownLook => 'Look desconhecido';

  @override
  String get explore => 'Explorar';

  @override
  String get profile => 'Perfil';

  @override
  String get mirror => 'Espelho';

  @override
  String get viewTutorial => 'Ver tutorial';

  @override
  String get testFilterNone => 'Sem filtro';

  @override
  String get testFilterIntensity => 'Intensidade';

  @override
  String get testFilterNote =>
      'Motor novo (beta): cada look é aplicado por completo com rastreamento facial. Na primeira vez leva alguns segundos para carregar.';

  @override
  String get testFilterShowPoints => 'Ver pontos';

  @override
  String get testFilterZoneAll => 'Tudo';

  @override
  String get testFilterZoneLips => 'Lábios';

  @override
  String get testFilterZoneEyes => 'Olhos';

  @override
  String get testFilterZoneCheeks => 'Bochechas';

  @override
  String get testFilterZoneSkin => 'Pele';

  @override
  String get testFilterUnavailable =>
      'A maquiagem ao vivo não está disponível neste aparelho. Mostrando o espelho normal.';

  @override
  String get cameraNotAvailable =>
      'Não foi possível abrir a câmera deste aparelho.';

  @override
  String get testFilterScreenCaptured =>
      'Por privacidade, a câmera fica oculta enquanto a tela é gravada ou espelhada.';

  @override
  String get testFilterCompare => 'Segure para comparar';

  @override
  String get testFilterFinishMatte => 'Matte';

  @override
  String get testFilterFinishSatin => 'Acetinado';

  @override
  String get testFilterFinishGloss => 'Brilho';

  @override
  String get testFilterFinishShimmer => 'Cintilante';

  @override
  String get fillRequiredFields =>
      'Por favor, preencha todos os campos obrigatórios';

  @override
  String get registrationError => 'Erro de registro';

  @override
  String get stepByStepTitle => 'Guia Passo a Passo';

  @override
  String get stepLabel => 'PASSO';

  @override
  String get backBtn => 'Voltar';

  @override
  String get finishBtn => 'Terminar';

  @override
  String get nextStepBtn => 'Próximo';

  @override
  String get tutStep1Title => 'Luminous Foundation';

  @override
  String get tutStep1Desc =>
      'Aplique algumas gotas da base no centro do rosto. Esfume para fora usando um pincel ou esponja úmida para um acabamento natural, radiante e uniforme.';

  @override
  String get tutStep2Title => 'Velvet Liquid Blush';

  @override
  String get tutStep2Desc =>
      'Coloque três pequenos pontos de blush líquido nas maçãs do rosto. Esfume rapidamente com leves batidinhas em direção às têmporas para um efeito lifting espetacular.';

  @override
  String get tutStep3Title => 'Gold Highlighter';

  @override
  String get tutStep3Desc =>
      'Aplique suavemente o iluminador nos pontos altos do rosto: parte superior das maçãs do rosto, ponte do nariz e arco do cupido para um brilho deslumbrante.';

  @override
  String get tryOnAr => 'Experimentar em RA';

  @override
  String get studioCancel => 'Cancelar';

  @override
  String loginError(String details) {
    return 'Não foi possível entrar: $details';
  }

  @override
  String errorWithDetails(String details) {
    return 'Erro: $details';
  }

  @override
  String catalogLoadError(String details) {
    return 'Erro ao carregar os looks: $details';
  }

  @override
  String get stepsEmpty => 'Ainda não há passos para este look.';

  @override
  String profileLoadError(String details) {
    return 'Erro ao carregar o perfil: $details';
  }

  @override
  String get profileNoData => 'Não encontramos os dados do seu perfil.';

  @override
  String profilePreferences(String list) {
    return 'Preferências: $list';
  }

  @override
  String get profileDefaultBio =>
      'Explorando estéticas elegantes e minimalistas.';

  @override
  String get skinTypeCombined => 'Mista';

  @override
  String get skinTypeOily => 'Oleosa';

  @override
  String get skinTypeDry => 'Seca';

  @override
  String get skinTypeSensitive => 'Sensível';

  @override
  String get skinToneLight => 'Clara';

  @override
  String get skinToneMedium => 'Média';

  @override
  String get skinToneTan => 'Morena';

  @override
  String get skinToneDeep => 'Escura';

  @override
  String get prefNatural => 'Natural';

  @override
  String get prefGlamour => 'Glamour';

  @override
  String get prefMinimalist => 'Minimalista';

  @override
  String get prefBold => 'Ousado';

  @override
  String get prefSkincare => 'Foco em skincare';

  @override
  String get signupPhotoFailed =>
      'Sua conta foi criada, mas não conseguimos salvar a foto. Você pode adicioná-la depois pelo seu perfil.';

  @override
  String get startupError =>
      'Não foi possível iniciar o app. Verifique sua conexão.';

  @override
  String get commonRetry => 'Tentar de novo';

  @override
  String get coachGuideMe => 'Me guie';

  @override
  String get coachTitle => 'Guia de maquiagem';

  @override
  String get coachIntroTitle => 'Antes de começar';

  @override
  String get coachIntroBody =>
      'Para mais precisão, comece com o rosto limpo e tire uma referência. Tudo é medido no celular: nenhuma imagem é salva ou enviada.';

  @override
  String get coachTakeReference => 'Tirar referência';

  @override
  String get coachSkip => 'Pular';

  @override
  String get coachTakingReference => 'Fique parada olhando para a câmera…';

  @override
  String get coachReferenceFailed =>
      'Não foi possível tirar a referência. Seguimos sem ela.';

  @override
  String get coachHoldTarget => 'Segure para ver o look';

  @override
  String get coachMute => 'Silenciar';

  @override
  String get coachUnmute => 'Ativar voz';

  @override
  String get coachVoiceUnavailable =>
      'Seu celular não tem voz para este idioma: as dicas ficam na tela.';

  @override
  String get coachNoZones =>
      'Este look não tem áreas que o guia possa revisar.';

  @override
  String get coachStarting => 'Olhe para a câmera para começar.';

  @override
  String get coachDone => 'Pronto! Sua maquiagem combina com o look.';

  @override
  String get coachLookAtCamera => 'Olhe de frente para a câmera.';

  @override
  String get coachComeCloser => 'Chegue um pouco mais perto da câmera.';

  @override
  String get coachMoreLight => 'Falta luz: procure uma luz uniforme no rosto.';

  @override
  String coachVerdictOk(String zone) {
    return '$zone: ótimo!';
  }

  @override
  String coachTooLittle(String zone) {
    return '$zone: falta cor, aplique um pouco mais.';
  }

  @override
  String coachTooMuch(String zone) {
    return '$zone: tem demais, esfume ou tire um pouco.';
  }

  @override
  String coachTooDark(String zone) {
    return '$zone: ficou mais escuro que o look.';
  }

  @override
  String coachTooLight(String zone) {
    return '$zone: ficou mais claro que o look.';
  }

  @override
  String coachOtherTone(String zone) {
    return '$zone: o tom não é o do look.';
  }

  @override
  String coachNotVisible(String zone) {
    return '$zone: não dá para ver bem, vire um pouco para a câmera.';
  }

  @override
  String get coachLinerMissing =>
      'Delineado: falta, marque a linha dos cílios.';

  @override
  String get coachLinerThin => 'Delineado: ficou fino, engrosse um pouco.';

  @override
  String get coachLinerThick => 'Delineado: ficou grosso, afine.';

  @override
  String get coachWingShort =>
      'Delineado: o gatinho ficou curto, alongue para fora.';

  @override
  String get coachWingLong => 'Delineado: o gatinho ficou longo, encurte.';

  @override
  String get coachLinerTooFar =>
      'Chegue mais perto da câmera para revisar o delineado.';

  @override
  String get coachStepsTitle => 'Passos do look';

  @override
  String get coachStepsIntro =>
      'Não foi possível abrir a câmera para te acompanhar. Siga os passos em ordem e toque em “Feito” ao terminar cada um.';

  @override
  String coachStepColor(String zone, String amount) {
    return '$zone: aplique a cor da amostra $amount.';
  }

  @override
  String get coachAmountLight => 'em uma camada leve';

  @override
  String get coachAmountMedium => 'em quantidade média';

  @override
  String get coachAmountStrong => 'com boa cobertura';

  @override
  String coachStepLiner(String width) {
    return 'Delineado: marque a linha dos cílios com um traço $width.';
  }

  @override
  String coachStepLinerWing(String width) {
    return 'Delineado: marque a linha dos cílios com um traço $width e termine com um gatinho para fora.';
  }

  @override
  String get coachLinerWidthThin => 'fino';

  @override
  String get coachLinerWidthMedium => 'médio';

  @override
  String get coachLinerWidthThick => 'grosso';

  @override
  String coachStepProgress(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get coachStepNext => 'Feito, próximo';

  @override
  String get coachStepBack => 'Anterior';

  @override
  String get coachStepsFinished => 'Você terminou todos os passos do look!';

  @override
  String get coachStepsRestart => 'Começar de novo';

  @override
  String get coachZoneLips => 'Lábios';

  @override
  String get coachZoneLipLiner => 'Contorno labial';

  @override
  String get coachZoneCheeks => 'Blush';

  @override
  String get coachZoneEyeLiner => 'Delineado';

  @override
  String get coachZoneShadowLid => 'Sombra da pálpebra';

  @override
  String get coachZoneShadowCrease => 'Sombra do côncavo';

  @override
  String get coachZoneShadowOuterV => 'Sombra no V externo';

  @override
  String get coachZoneShadowInnerCorner => 'Canto interno';

  @override
  String get coachZoneShadowBrowBone => 'Abaixo da sobrancelha';

  @override
  String get coachZonePrimer => 'Primer';

  @override
  String get coachZoneFoundation => 'Base';

  @override
  String get coachZoneConcealer => 'Corretivo';

  @override
  String get coachZoneBrows => 'Sobrancelhas';

  @override
  String get coachZoneLashes => 'Máscara de cílios';

  @override
  String get coachZoneContour => 'Contorno';

  @override
  String get coachZoneHighlight => 'Iluminador';

  @override
  String get coachZoneSetting => 'Fixação';

  @override
  String get coachStepPrimer =>
      'Primer: com a pele limpa e hidratada, aplique uma camada fina de primer no rosto todo.';

  @override
  String get coachStepConcealer =>
      'Corretivo: cubra olheiras e imperfeições com um tom igual ou um pouco mais claro que a base e esfume as bordas.';

  @override
  String get coachStepSetting =>
      'Fixação: aplique pó translúcido na zona T ou borrife spray fixador a uns 20 cm do rosto.';

  @override
  String coachStepBrows(String amount) {
    return 'Sobrancelhas: preencha as falhas com a cor da amostra $amount, com traços curtos na direção dos pelos, e penteie.';
  }

  @override
  String coachStepLashes(String coats) {
    return 'Máscara de cílios: $coats, da raiz até as pontas.';
  }

  @override
  String get coachLashCoatsOne => 'uma camada';

  @override
  String get coachLashCoatsTwo => 'duas camadas';

  @override
  String get coachLashCoatsMany =>
      'duas ou três camadas, penteando entre uma e outra';

  @override
  String coachStepContour(String amount) {
    return 'Contorno: aplique a cor da amostra $amount abaixo da maçã do rosto, nas têmporas, ao longo da mandíbula e nas laterais do nariz, e esfume.';
  }

  @override
  String coachStepHighlight(String amount) {
    return 'Iluminador: aplique a cor da amostra $amount no alto da maçã do rosto, no dorso do nariz, no arco do cupido, no centro da testa e no queixo.';
  }

  @override
  String get coachManualDone => 'Feito';

  @override
  String get coachSkipZone => 'Pular';

  @override
  String get coachSkipZoneHint =>
      'Pular para a próxima etapa sem verificar esta';

  @override
  String get authErrorInvalidEmail => 'O e-mail não é válido.';

  @override
  String authErrorWeakPassword(int min) {
    return 'A senha deve ter pelo menos $min caracteres, com letras e números.';
  }

  @override
  String get authErrorEmailInUse => 'Já existe uma conta com esse e-mail.';

  @override
  String get authErrorWrongCredentials => 'E-mail ou senha incorretos.';

  @override
  String get authErrorMissingBirthDate => 'Falta sua data de nascimento.';

  @override
  String get authErrorMigrationRequired =>
      'Sua conta precisa passar para o nosso servidor para você continuar usando.';

  @override
  String get authErrorTooYoung =>
      'Você não tem a idade mínima para criar uma conta.';

  @override
  String get authErrorOffline =>
      'Sem conexão. Verifique a internet e tente de novo.';

  @override
  String get authErrorUnavailable =>
      'O servidor não respondeu. Tente de novo daqui a pouco.';

  @override
  String get authErrorRateLimited =>
      'Tentativas demais. Espere alguns minutos.';

  @override
  String get authErrorSessionExpired => 'Sua sessão expirou. Entre de novo.';

  @override
  String get authSessionReset => 'Atualizamos as contas: entre de novo.';

  @override
  String get migrateTitle => 'Atualize sua conta';

  @override
  String get migrateBody =>
      'As contas agora ficam no nosso servidor, para você usar em outro telefone. Seus looks salvos continuam neste telefone.';

  @override
  String migrateNewPassword(int min) {
    return 'Senha nova ($min ou mais caracteres, com letras e números)';
  }

  @override
  String get migrateSubmit => 'Atualizar e entrar';

  @override
  String get deleteAccountServerDesc =>
      'São apagados sua conta e seu perfil do nosso servidor e, deste telefone, sua foto, seus looks salvos e Meus looks. Não é possível desfazer.';

  @override
  String get deleteAccountPasswordHint => 'Para confirmar, digite sua senha.';

  @override
  String get deleteAccountWrongPassword => 'Senha incorreta. Nada foi apagado.';

  @override
  String get deleteAccountOffline =>
      'Sem conexão: nada foi apagado. Tente de novo.';

  @override
  String get completeIdentityTitle => 'Complete seus dados';

  @override
  String get completeIdentityBody =>
      'Para continuar usando o app precisamos da sua data de nascimento: com ela verificamos a idade mínima.';

  @override
  String get completeIdentitySave => 'Salvar e continuar';

  @override
  String get completeIdentitySignOut => 'Sair';

  @override
  String get currentPassword => 'Senha atual';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get passwordChanged => 'Senha alterada.';

  @override
  String get changeBtn => 'Alterar';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get termsOfService => 'Termos e condições';

  @override
  String get policyUpdateTitle =>
      'Atualizamos os termos e a política de privacidade';

  @override
  String policyUpdateBody(String version) {
    return 'Para continuar usando o Glamur, leia as mudanças e aceite a versão $version. Guardamos qual versão você aceitou e quando.';
  }

  @override
  String get policyUpdateAccept => 'Li e aceito';

  @override
  String get policyUpdateError =>
      'Não conseguimos salvar sua aceitação. Verifique a conexão e tente de novo.';

  @override
  String get thirdPartyLicenses => 'Licenças de terceiros';

  @override
  String get legalDraftBanner =>
      'RASCUNHO — não publicar: faltam dados do responsável ou a revisão jurídica.';

  @override
  String get legalLoadError => 'Não foi possível abrir o documento.';

  @override
  String get privacyCenterTitle => 'Privacidade e dados';

  @override
  String get privacyCenterIntro =>
      'Sua conta e seu perfil ficam guardados só neste telefone. A câmera e as fotos que você escolhe são processadas no telefone e não são enviadas.';

  @override
  String get privacyYourData => 'Seus dados neste telefone';

  @override
  String get privacyCopyData => 'Copiar meus dados';

  @override
  String get privacyDataCopied =>
      'Seus dados foram copiados para a área de transferência.';

  @override
  String get privacyRightsTitle => 'Seus direitos';

  @override
  String privacyRightsBody(String contact) {
    return 'Aqui você pode ver e copiar seus dados; corrigi-los em Editar perfil e apagá-los com Excluir conta. Para outros pedidos escreva para: $contact';
  }

  @override
  String get signupMustAccept =>
      'Para criar a conta você precisa aceitar a política de privacidade e os termos.';

  @override
  String signupUnderMinimumAge(int age) {
    return 'Para criar uma conta você precisa ter pelo menos $age anos.';
  }

  @override
  String get signupLocalNotice =>
      'Sua conta fica guardada só neste telefone. Sem servidor não há recuperação de senha por e-mail.';

  @override
  String get profilePhotoNotice =>
      'Opcional. Fica só neste telefone, reduzida e sem dados de localização.';

  @override
  String get profilePhotoA11y => 'Foto de perfil. Toque para trocá-la.';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String get deleteAccountPartial =>
      'Sua conta foi excluída, mas não foi possível remover a foto de perfil. Desinstalar o app a apaga.';

  @override
  String get deleteAccountError =>
      'Não foi possível excluir a conta. Nada foi alterado; tente de novo.';

  @override
  String get cameraRationaleTitle => 'Acesso à câmera';

  @override
  String get cameraRationaleBody =>
      'A câmera mostra ao vivo a maquiagem virtual e o guia de maquiagem. As imagens são processadas neste telefone: não são gravadas nem enviadas.';

  @override
  String get cameraRationaleContinue => 'Continuar';

  @override
  String get cameraRationaleNotNow => 'Agora não';

  @override
  String get cameraDeniedBody =>
      'Sem acesso à câmera não é possível mostrar a maquiagem ao vivo. Você pode permitir quando quiser.';

  @override
  String get cameraAllow => 'Permitir câmera';

  @override
  String get cameraOpenSettings => 'Abrir ajustes';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get saveLookTooltip => 'Salvar look';

  @override
  String get unsaveLookTooltip => 'Remover dos salvos';

  @override
  String get appearance => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Dia';

  @override
  String get themeDark => 'Noite';

  @override
  String get appearanceDesc =>
      'Escolha o modo dia ou noite, ou siga o do celular.';

  @override
  String coachTooVivid(String zone) {
    return '$zone: a cor ficou intensa demais.';
  }

  @override
  String coachTooMuted(String zone) {
    return '$zone: a cor ficou apagada.';
  }

  @override
  String get coachTipLipsMore =>
      'Passe mais uma camada fina e pressione os lábios com um lenço.';

  @override
  String get coachTipLipsLess =>
      'Pressione um lenço nos lábios para tirar o excesso.';

  @override
  String get coachTipLipsVivid =>
      'Pressione um lenço e esfume a borda com a ponta do dedo.';

  @override
  String get coachTipLipsMuted => 'Aplique direto do batom, sem esfumar.';

  @override
  String get coachTipCheeksMore =>
      'Pegue pouco produto no pincel e vá aumentando aos poucos.';

  @override
  String get coachTipCheeksLess =>
      'Esfume com o pincel limpo em círculos em direção à têmpora.';

  @override
  String get coachTipCheeksVivid =>
      'Passe a esponja com um pouco de base para suavizar.';

  @override
  String get coachTipCheeksMuted =>
      'Passe mais uma camada leve do mesmo produto.';

  @override
  String get coachTipEyesMore => 'Pegue mais produto e aplique com batidinhas.';

  @override
  String get coachTipEyesLess => 'Esfume a borda com um pincel limpo.';

  @override
  String get coachTipEyesVivid =>
      'Esfume com um pincel limpo e um tom de pele por cima.';

  @override
  String get coachTipEyesMuted =>
      'Umedeça levemente o pincel para a cor render mais.';

  @override
  String get coachTipLinerMissing =>
      'Marque a linha em traços curtos, de dentro para fora.';

  @override
  String get coachTipLinerThin => 'Repasse rente aos cílios, em traços curtos.';

  @override
  String get coachTipLinerThick => 'Limpe a borda de cima com um cotonete.';

  @override
  String get coachTipWingShort =>
      'Alongue o gatinho seguindo a linha da pálpebra inferior.';

  @override
  String get coachTipWingLong =>
      'Encurte a ponta com um cotonete e um pouco de demaquilante.';

  @override
  String get coachTipBrowsMore =>
      'Preencha com traços curtos na direção dos pelos.';

  @override
  String get coachTipBrowsLess =>
      'Penteie a sobrancelha com a escovinha para suavizar.';

  @override
  String get coachTipBaseMore =>
      'Aplique mais uma camada fina com a esponja úmida.';

  @override
  String get coachTipBaseLess =>
      'Passe a esponja úmida limpa para tirar o excesso.';

  @override
  String get coachTipTooDark =>
      'Experimente um tom mais claro, ou aplique menos e esfume.';

  @override
  String get coachTipTooLight =>
      'Experimente um tom mais escuro, ou aumente o produto aos poucos.';

  @override
  String get coachTipOtherTone =>
      'Confira se o produto é do mesmo tom do look.';

  @override
  String get coachSummaryTitle => 'Resumo';

  @override
  String get coachOutcomeRightAway => 'certo de primeira';

  @override
  String get coachOutcomeCorrected => 'corrigido';

  @override
  String get coachOutcomeSkipped => 'pulado sem verificar';

  @override
  String get coachOutcomeManual => 'feito à mão';

  @override
  String get coachOutcomePending => 'pendente';

  @override
  String get coachBackToLook => 'Voltar ao look';

  @override
  String coachHeavierLeft(String zone) {
    return '$zone: ficou mais carregado do lado esquerdo.';
  }

  @override
  String coachHeavierRight(String zone) {
    return '$zone: ficou mais carregado do lado direito.';
  }

  @override
  String get coachTipUneven =>
      'Esfume esse lado ou aplique um pouco no outro até ficarem iguais.';

  @override
  String get coachZoneShadowLowerLid => 'Pálpebra inferior';

  @override
  String get privacyAgeCheck =>
      'Verificação de idade: com seu consentimento, a câmera estima no celular se você pode ter menos de 18 anos. A imagem e o resultado não são guardados, por isso não aparecem entre seus dados.';

  @override
  String get appLockTitle => 'Olá de novo';

  @override
  String get appLockMessage =>
      'Para proteger sua conta, o Glamur pede o rosto, a digital ou o código do celular sempre que você entra. Você pode desativar em Perfil → Configurações da Conta.';

  @override
  String get appLockUnlock => 'Entrar';

  @override
  String get appLockReason => 'Desbloqueie para entrar no app';

  @override
  String get appLockNotConfigured =>
      'Seu celular não tem bloqueio de tela: configure um para proteger o app.';

  @override
  String get appLockSetting => 'Bloquear com o bloqueio do celular';

  @override
  String get appLockSettingDesc =>
      'Pede a digital, o rosto, o padrão ou o PIN ao abrir o app e ao voltar depois de 30 segundos. O app não vê esses dados: o celular só responde sim ou não.';

  @override
  String get appLockDisableReason => 'Desbloqueie para desligar o bloqueio';

  @override
  String get aiContinue => 'Continuar';

  @override
  String get coachAskTooltip => 'Perguntar à IA';

  @override
  String get coachAskTitle => 'Pergunte ao guia';

  @override
  String get coachAskIntro =>
      'Pergunte o que precisar sobre este look. A IA (Claude) recebe sua pergunta e o que o guia mediu, nunca a imagem da câmera.';

  @override
  String get coachAskHint => 'Escreva sua pergunta';

  @override
  String get coachAskSend => 'Enviar';

  @override
  String get coachAskListen => 'Perguntar por voz';

  @override
  String get coachAskStopListening => 'Parar de ouvir';

  @override
  String get coachAskListening => 'Estou ouvindo…';

  @override
  String get coachAskThinking => 'Pensando…';

  @override
  String get coachAskYou => 'Você';

  @override
  String get coachAskAi => 'Guia com IA';

  @override
  String coachAskLeft(int count) {
    return 'Restam $count perguntas hoje';
  }

  @override
  String get coachAskQuota =>
      'Você já usou as perguntas de hoje. O guia continua com suas indicações.';

  @override
  String get coachAskNeedVip => 'Perguntar à IA faz parte do VIP.';

  @override
  String vipActiveUntil(String date) {
    return 'VIP ativo até $date';
  }

  @override
  String get coachAskOffline =>
      'Sem conexão com a IA. O guia continua com suas indicações.';

  @override
  String get coachAskUnavailable =>
      'A IA não está disponível agora. Tente daqui a pouco.';

  @override
  String get coachAskRefused =>
      'A IA não conseguiu responder isso. Tente perguntar de outra forma.';

  @override
  String get coachAskError => 'Não foi possível enviar a pergunta.';

  @override
  String get coachMicPermission =>
      'Para perguntar por voz é preciso a permissão do microfone. O que você disser vira texto com o reconhecimento de voz do celular e só o texto é enviado; o app não grava áudio.';

  @override
  String get coachMicDenied =>
      'Sem permissão do microfone: escreva a pergunta.';

  @override
  String get coachMicNoMatch => 'Não entendi bem. Tente de novo.';

  @override
  String get coachMicUnavailable =>
      'O reconhecimento de voz não está disponível neste celular: escreva a pergunta.';

  @override
  String get coachMicNetwork => 'O reconhecimento de voz precisa de conexão.';

  @override
  String get lookVipOnly => 'Este look faz parte do VIP.';

  @override
  String get lookVipBadge => 'VIP';

  @override
  String get signupAcceptTerms => 'Aceito os termos e condições.';

  @override
  String get signupAcceptPrivacy => 'Aceito a política de privacidade.';

  @override
  String get skinToneOptionalNotice =>
      'Opcional. Fica guardado só neste telefone e nunca é enviado ao nosso servidor. Toque de novo para tirar.';

  @override
  String get skinToneUnset => 'Não definido';

  @override
  String deleteAccountVipWarning(String date) {
    return 'Você tem VIP até $date. Ao apagar a conta, o VIP deixa de funcionar. Se ele se renova sozinho, cancele onde contratou para não ser cobrado de novo. Apagar a conta não afeta seu direito de arrependimento.';
  }

  @override
  String get aiConsentTitle => 'Antes de usar Me guie';

  @override
  String get aiConsentBody =>
      'Me guie responde com a IA Claude, da Anthropic, PBC, que fica nos Estados Unidos. A autoridade argentina de proteção de dados (AAIP) não considera que os Estados Unidos tenham um nível de proteção adequado.\n\nQuando você pergunta, enviamos à Anthropic o texto da sua pergunta, o nome e os passos do look e o que a guia mediu (por exemplo, \"falta cor nos lábios\"). Nunca enviamos imagens, seu email, seu nome nem seu tom de pele. A Anthropic usa esses dados só para nos responder, não para treinar seus modelos.\n\nÉ opcional: se você não aceitar, o app funciona igual, sem Me guie. Você pode retirar quando quiser em Perfil > Privacidade e dados.';

  @override
  String get aiConsentCheckbox =>
      'Aceito que minhas perguntas ao Me guie sejam enviadas à Anthropic, nos Estados Unidos.';

  @override
  String get aiConsentAccept => 'Aceitar';

  @override
  String get aiConsentDecline => 'Agora não';

  @override
  String get aiConsentError =>
      'Não conseguimos verificar seu consentimento. Confira a conexão e tente de novo.';

  @override
  String get aiConsentRequired =>
      'Para usar Me guie você precisa aceitar que suas perguntas sejam enviadas à Anthropic. Feche e abra a pergunta de novo.';

  @override
  String get privacyAiConsentLabel =>
      'Me guie: enviar minhas perguntas à Anthropic (EUA)';

  @override
  String get privacyAiConsentDesc =>
      'Se você desligar, não enviamos mais suas perguntas e o Me guie fica desativado.';

  @override
  String get privacyAiConsentWithdrawn =>
      'Pronto: você retirou seu consentimento. Não enviamos mais suas perguntas à Anthropic.';
}
