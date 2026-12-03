// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'App Maquillage AR';

  @override
  String get discoverLooks => 'Découvrir des Looks';

  @override
  String get searchHint => 'Rechercher des filtres ou marques...';

  @override
  String get categoryAll => 'Tout';

  @override
  String get categoryLips => 'Lèvres';

  @override
  String get categoryEyes => 'Yeux';

  @override
  String get categoryComplexion => 'Teint';

  @override
  String noLooksFound(Object category) {
    return 'Aucun look trouvé dans la catégorie $category.';
  }

  @override
  String noResultsFor(Object category, Object query) {
    return 'Aucun résultat pour \"$query\" dans $category.';
  }

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get loginSubtitle =>
      'Veuillez entrer vos identifiants pour vous connecter.';

  @override
  String get emailOrUser => 'E-mail ou Utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get logIn => 'CONNEXION';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ? ';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get createProfile => 'Créez votre Profil';

  @override
  String get joinSubtitle =>
      'Rejoignez GLAMOUR pour une expérience cosmétique unique.';

  @override
  String get fullName => 'Nom Complet';

  @override
  String get email => 'Adresse E-mail';

  @override
  String get dob => 'Date de Naissance';

  @override
  String get skinType => 'Type de Peau';

  @override
  String get skinTone => 'Teint de Peau';

  @override
  String get personalTastes => 'Goûts Personnels';

  @override
  String get createAccount => 'Créer un Compte';

  @override
  String get editProfile => 'Modifier le Profil';

  @override
  String get updateProfile => 'Mettre à jour le Profil';

  @override
  String get skinTypeLabel => 'TYPE DE PEAU';

  @override
  String get toneLabel => 'TEINT';

  @override
  String get savedLooks => 'Looks\nSauvegardés';

  @override
  String get tutorials => 'Tutoriels';

  @override
  String get favorites => 'Favoris';

  @override
  String get mySavedLooks => 'Mes Looks Sauvegardés';

  @override
  String get viewAll => 'Voir Tout >';

  @override
  String get settings => 'Paramètres';

  @override
  String get accountSettings => 'Paramètres du Compte';

  @override
  String get appLanguage => 'Langue de l\'app';

  @override
  String get logOut => 'Se Déconnecter';

  @override
  String get security => 'Sécurité';

  @override
  String get changePassword => 'Changer le Mot de Passe';

  @override
  String get changePasswordDesc =>
      'Saisissez votre mot de passe actuel et choisissez-en un nouveau.';

  @override
  String get dangerZone => 'Zone de Danger';

  @override
  String get deleteAccount => 'Supprimer le Compte';

  @override
  String get deleteAccountDesc =>
      'Cela efface de ce téléphone votre compte, votre profil, votre photo, vos looks enregistrés et Mes looks. C\'est irréversible. Si vous êtes VIP, supprimer le compte ne résilie pas l\'abonnement : résiliez-le dans la boutique.';

  @override
  String get deleteMyAccountBtn => 'Supprimer Mon Compte';

  @override
  String get selectLanguageTitle => 'Langue / Language';

  @override
  String get selectLanguageDesc =>
      'Sélectionnez votre langue préférée pour l\'application.';

  @override
  String get saved => 'Sauvegardé';

  @override
  String get save => 'Sauvegarder';

  @override
  String get tutorial => 'Tutoriel';

  @override
  String get effectOn => 'Effet Act.';

  @override
  String get effectOff => 'Effet Désact.';

  @override
  String get profileUpdated => 'Profil mis à jour avec succès !';

  @override
  String get errorSaving => 'Erreur lors de la sauvegarde :';

  @override
  String get loginFirst => 'Veuillez d\'abord vous connecter.';

  @override
  String get noSavedLooks =>
      'Vous n\'avez pas encore sauvegardé de looks.\nExplorez le catalogue pour trouver vos favoris !';

  @override
  String get unknownLook => 'Look Inconnu';

  @override
  String get explore => 'Explorer';

  @override
  String get profile => 'Profil';

  @override
  String get mirror => 'Miroir';

  @override
  String get viewTutorial => 'Voir le tutoriel';

  @override
  String get testFilterNone => 'Sans filtre';

  @override
  String get testFilterIntensity => 'Intensité';

  @override
  String get testFilterNote =>
      'Nouveau moteur (bêta) : chaque look est appliqué en entier avec le suivi du visage. La première fois, le chargement prend quelques secondes.';

  @override
  String get testFilterShowPoints => 'Voir les points';

  @override
  String get testFilterZoneAll => 'Tout';

  @override
  String get testFilterZoneLips => 'Lèvres';

  @override
  String get testFilterZoneEyes => 'Yeux';

  @override
  String get testFilterZoneCheeks => 'Joues';

  @override
  String get testFilterZoneSkin => 'Peau';

  @override
  String get testFilterUnavailable =>
      'Le maquillage en direct n\'est pas disponible sur cet appareil. Affichage du miroir normal.';

  @override
  String get testFilterScreenCaptured =>
      'Par confidentialité, la caméra est masquée pendant l\'enregistrement ou la recopie de l\'écran.';

  @override
  String get testFilterCompare => 'Maintenir pour comparer';

  @override
  String get testFilterFinishMatte => 'Mat';

  @override
  String get testFilterFinishSatin => 'Satiné';

  @override
  String get testFilterFinishGloss => 'Brillant';

  @override
  String get testFilterFinishShimmer => 'Scintillant';

  @override
  String get fillRequiredFields =>
      'Veuillez remplir tous les champs obligatoires';

  @override
  String get registrationError => 'Erreur d\'inscription';

  @override
  String get stepByStepTitle => 'Guide Étape par Étape';

  @override
  String get stepLabel => 'ÉTAPE';

  @override
  String get backBtn => 'Retour';

  @override
  String get finishBtn => 'Terminer';

  @override
  String get nextStepBtn => 'Suivant';

  @override
  String get tutStep1Title => 'Luminous Foundation';

  @override
  String get tutStep1Desc =>
      'Appliquez quelques gouttes de fond de teint au centre de votre visage. Estompez vers l\'extérieur à l\'aide d\'un pinceau ou d\'une éponge humide pour une finition naturelle, éclatante et uniforme.';

  @override
  String get tutStep2Title => 'Velvet Liquid Blush';

  @override
  String get tutStep2Desc =>
      'Placez trois petits points de fard à joues liquide sur vos pommettes. Estompez rapidement par de légers tapotements vers vos tempes pour un effet lifting spectaculaire.';

  @override
  String get tutStep3Title => 'Gold Highlighter';

  @override
  String get tutStep3Desc =>
      'Appliquez doucement l\'illuminateur sur les points hauts de votre visage : haut des pommettes, arête du nez et arc de cupidon pour un éclat éblouissant.';

  @override
  String get tryOnAr => 'Essayer en RA';

  @override
  String get studioTitle => 'Studio IA';

  @override
  String get studioMenuStudio => 'Créer avec l\'IA (Studio)';

  @override
  String get studioMenuSteps => 'Modifier les étapes du tutoriel';

  @override
  String get studioPromptHint =>
      'Décrivez le look (ex. : lèvres gothiques et blush orange)';

  @override
  String get studioGenerate => 'Générer';

  @override
  String get studioRemixHint =>
      'Ajustement (ex. : plus naturel, tons plus chauds)';

  @override
  String get studioRemix => 'Remix';

  @override
  String get studioNote =>
      'Studio : choisissez une variante et ajustez-la avant de publier.';

  @override
  String get studioEmpty => 'Écrivez une demande et touchez Générer.';

  @override
  String get studioSaveDraft => 'Enregistrer le brouillon';

  @override
  String get studioPublish => 'Publier';

  @override
  String get studioDrafts => 'Brouillons';

  @override
  String get studioNoDrafts => 'Aucun brouillon.';

  @override
  String get studioDeleteDraft => 'Supprimer le brouillon';

  @override
  String get studioSaved => 'Brouillon enregistré.';

  @override
  String get studioPublished => 'Look publié dans le catalogue.';

  @override
  String get studioSaveError =>
      'Échec de l\'enregistrement. Vérifiez la connexion.';

  @override
  String get studioName => 'Nom';

  @override
  String get studioCategory => 'Catégorie';

  @override
  String get studioImageUrl => 'URL de l\'image (facultatif)';

  @override
  String get studioCancel => 'Annuler';

  @override
  String get studioAccept => 'OK';

  @override
  String get studioRemove => 'Retirer';

  @override
  String get studioColorHex => 'Couleur (#RRGGBB)';

  @override
  String get studioFinish => 'Fini';

  @override
  String get studioLayerLips => 'Rouge à lèvres';

  @override
  String get studioLayerLipLiner => 'Crayon à lèvres';

  @override
  String get studioLayerCheeks => 'Blush';

  @override
  String get studioLayerFoundation => 'Fond de teint';

  @override
  String get studioLayerContour => 'Contouring';

  @override
  String get studioLayerHighlight => 'Enlumineur';

  @override
  String get studioLayerEyeLiner => 'Eye-liner';

  @override
  String get studioLayerLashes => 'Cils';

  @override
  String studioLayerShadow(int index) {
    return 'Fard $index';
  }

  @override
  String get studioFallback =>
      'L\'IA n\'a renvoyé aucune variante valide : affichage du preset le plus proche.';

  @override
  String get studioErrorAuth => 'Connectez-vous pour utiliser le Studio.';

  @override
  String get studioErrorAdmin =>
      'Seuls les administrateurs peuvent générer des looks.';

  @override
  String get studioErrorInput =>
      'La demande doit contenir entre 1 et 300 caractères.';

  @override
  String get studioErrorQuota =>
      'Le quota du jour est épuisé. Réessayez demain.';

  @override
  String get studioErrorUnavailable =>
      'Le générateur ne répond pas. Réessayez plus tard.';

  @override
  String get studioErrorAppCheck =>
      'L\'app n\'a pas passé la vérification (App Check).';

  @override
  String get studioErrorUnknown => 'Échec de la génération.';

  @override
  String get studioFromPhoto => 'Depuis une photo';

  @override
  String get studioPalette => 'Palette produit';

  @override
  String get studioPhotoNoticeTitle => 'Photo de référence';

  @override
  String get studioPhotoNotice =>
      'La photo est analysée sur ce téléphone : elle n’est ni envoyée ni enregistrée. Utilisez vos propres photos ou des photos autorisées par la personne qui y figure.';

  @override
  String get studioContinue => 'Continuer';

  @override
  String get studioPhotoNoFace => 'Aucun visage trouvé sur la photo.';

  @override
  String get studioPhotoSmall =>
      'Le visage est trop petit : utilisez une photo plus rapprochée.';

  @override
  String get studioPhotoProfile =>
      'Le visage est tourné : utilisez une photo de face.';

  @override
  String get studioPhotoBad => 'La photo n’a pas pu être analysée.';

  @override
  String get studioPhotoFaithful => 'Photo · fidèle';

  @override
  String get studioPhotoBolder => 'Photo · intense';

  @override
  String get studioPhotoSubtler => 'Photo · subtile';

  @override
  String get studioPhotoRough =>
      'Correspondance approximative : vérifiez les couleurs dans l’aperçu.';

  @override
  String studioRegionConfidence(String layer, int percent) {
    return '$layer : $percent %';
  }

  @override
  String get studioPaletteEmpty => 'Aucune couleur trouvée sur la photo.';

  @override
  String get studioPalettePickLayer => 'Où va cette couleur ?';

  @override
  String get studioNewShadow => 'Nouvelle ombre';

  @override
  String get studioQaTitle => 'Contrôle qualité';

  @override
  String get studioQaVisibility => 'Visibilité';

  @override
  String get studioQaClipping => 'Saturation';

  @override
  String get studioQaConsistency => 'Teintes de peau';

  @override
  String get studioQaCoverage => 'Couvrance';

  @override
  String get studioQaCost => 'Performance';

  @override
  String get studioQaOk => 'OK';

  @override
  String get studioQaCostOk =>
      'Dans les limites mesurées sur le téléphone de référence';

  @override
  String studioQaInvisible(String layer) {
    return '$layer : invisible sur toutes les peaux';
  }

  @override
  String studioQaSubtle(String layer) {
    return '$layer : à peine visible';
  }

  @override
  String studioQaWashedOut(String layer) {
    return '$layer : couleur très saturée, délavée à la lumière';
  }

  @override
  String studioQaChalky(String layer) {
    return '$layer : aspect plâtreux sur peau foncée';
  }

  @override
  String studioQaAshy(String layer) {
    return '$layer : aspect cendré sur peau foncée';
  }

  @override
  String studioQaFades(String layer) {
    return '$layer : invisible sur certaines teintes';
  }

  @override
  String get studioQaExtremeLiner => 'Eye-liner et wing au maximum';

  @override
  String get studioQaMaskFoundation =>
      'Fond de teint très couvrant (effet masque)';

  @override
  String get studioQaHeavyBlush => 'Blush très grand et intense';

  @override
  String get studioQaEffects =>
      '3 effets à la fois : non mesuré sur le téléphone de référence';

  @override
  String get studioQaBlocked => 'Corrigez les points en rouge pour publier.';

  @override
  String get studioLayerIris => 'Iris (lentilles de couleur)';

  @override
  String get studioLayerBrows => 'Sourcils';

  @override
  String get myAiLooksTitle => 'Mes looks IA';

  @override
  String get myAiLooksPromptHint =>
      'Décrivez le look (ex. : lèvres rouges et eye-liner graphique)';

  @override
  String myAiLooksWeeklyLimit(int count) {
    return 'Jusqu\'à $count par semaine avec le VIP';
  }

  @override
  String get myAiLooksGenerate => 'Générer';

  @override
  String get myAiLooksVariants => 'Choisissez une variante';

  @override
  String get myAiLooksSuggestion => 'Suggestion';

  @override
  String get myAiLooksTry => 'Essayer';

  @override
  String get myAiLooksSave => 'Enregistrer';

  @override
  String get myAiLooksSaved => 'Enregistré dans vos looks';

  @override
  String get myAiLooksSavedTitle => 'Enregistrés';

  @override
  String get myAiLooksEmpty => 'Vous n\'avez encore enregistré aucun look IA.';

  @override
  String get myAiLooksDelete => 'Supprimer';

  @override
  String myAiLooksDeleteConfirm(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String myAiLooksErrorQuota(int count) {
    return 'Vous avez déjà créé vos $count looks IA de la semaine. Ils se renouvellent le lundi.';
  }

  @override
  String myAiLooksErrorFull(int count) {
    return 'Vous avez déjà $count looks enregistrés. Supprimez-en un pour en ajouter un autre.';
  }

  @override
  String get myAiLooksErrorLogin => 'Connectez-vous pour créer des looks.';

  @override
  String get myAiLooksErrorGeneric => 'Impossible de terminer. Réessayez.';

  @override
  String get myAiLooksFallback =>
      'L\'IA n\'a pas répondu : voici un look similaire.';

  @override
  String myAiLooksInvalidPrompt(int max) {
    return 'Écrivez entre 1 et $max caractères.';
  }

  @override
  String loginError(String details) {
    return 'Connexion impossible : $details';
  }

  @override
  String errorWithDetails(String details) {
    return 'Erreur : $details';
  }

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get catalogCreateLookTooltip => 'Créer un look (admin)';

  @override
  String catalogLoadError(String details) {
    return 'Impossible de charger les looks : $details';
  }

  @override
  String get filterEditorNewTitle => 'Nouveau look';

  @override
  String get filterEditorEditTitle => 'Modifier le look';

  @override
  String get filterEditorDefaultName => 'Nouveau look';

  @override
  String get filterEditorSaved => 'Look enregistré ! 🚀';

  @override
  String filterEditorSaveError(String details) {
    return 'Impossible d\'enregistrer le look : $details';
  }

  @override
  String get filterEditorDeleteTitle => 'Supprimer le look ?';

  @override
  String get filterEditorDeleteBody => 'Cette action est irréversible.';

  @override
  String get filterEditorDeleted => 'Look supprimé 🗑️';

  @override
  String get filterEditorAdminOnly =>
      'Seul un administrateur peut créer ou modifier des looks.';

  @override
  String get filterEditorDeleteTooltip => 'Supprimer le look';

  @override
  String get filterEditorName => 'Nom du look';

  @override
  String get filterEditorCategory => 'Catégorie';

  @override
  String get filterEditorCoverUrl =>
      'URL de l\'image de couverture (facultatif)';

  @override
  String get filterEditorVideoUrl =>
      'URL de la vidéo du tutoriel (facultatif, VIP uniquement)';

  @override
  String get filterEditorSteps => 'Étapes du tutoriel';

  @override
  String get filterEditorAddStep => 'Ajouter une étape';

  @override
  String get filterEditorNoSteps => 'Aucune étape pour l\'instant.';

  @override
  String filterEditorStep(int number) {
    return 'Étape $number';
  }

  @override
  String get filterEditorRemoveStep => 'Supprimer l\'étape';

  @override
  String get filterEditorStepTitle => 'Titre';

  @override
  String get filterEditorStepImage => 'URL de l\'image (facultatif)';

  @override
  String get filterEditorStepDescription => 'Description / instructions';

  @override
  String get stepsEmpty => 'Il n\'y a pas encore d\'étapes pour ce look.';

  @override
  String get tutorialNoVideoTitle => 'Pas de vidéo pour ce look';

  @override
  String get tutorialNoVideoBody =>
      'Nous n\'avons pas encore de vidéo pour ce tutoriel.';

  @override
  String get tutorialVipTitle => 'Tutoriel VIP';

  @override
  String get tutorialVipBody => 'Découvrez les secrets de ce look.';

  @override
  String get becomeVip => 'Devenez VIP';

  @override
  String profileLoadError(String details) {
    return 'Impossible de charger le profil : $details';
  }

  @override
  String get profileNoData => 'Données du profil introuvables.';

  @override
  String profilePreferences(String list) {
    return 'Préférences : $list';
  }

  @override
  String get profileDefaultBio =>
      'À la découverte d\'esthétiques élégantes et minimalistes.';

  @override
  String get skinTypeCombined => 'Mixte';

  @override
  String get skinTypeOily => 'Grasse';

  @override
  String get skinTypeDry => 'Sèche';

  @override
  String get skinTypeSensitive => 'Sensible';

  @override
  String get skinToneLight => 'Claire';

  @override
  String get skinToneMedium => 'Moyenne';

  @override
  String get skinToneTan => 'Mate';

  @override
  String get skinToneDeep => 'Foncée';

  @override
  String get prefNatural => 'Naturel';

  @override
  String get prefGlamour => 'Glamour';

  @override
  String get prefMinimalist => 'Minimaliste';

  @override
  String get prefBold => 'Audacieux';

  @override
  String get prefSkincare => 'Soin de la peau';

  @override
  String get vipUnavailable =>
      'Le VIP n\'est pas disponible dans cette version.';

  @override
  String vipLoadError(String details) {
    return 'Impossible de charger les offres VIP.\n$details';
  }

  @override
  String get vipPurchased =>
      'C\'est fait, vous êtes VIP ! 🎉 Activation dans quelques secondes.';

  @override
  String vipPurchaseError(String details) {
    return 'Impossible de finaliser l\'achat : $details';
  }

  @override
  String get vipRestored =>
      'Abonnement VIP retrouvé ! 🎉 Activation dans quelques secondes.';

  @override
  String get vipNothingToRestore => 'Aucun achat à restaurer.';

  @override
  String get vipRestore => 'Restaurer les achats';

  @override
  String get vipNoPlans => 'Aucune offre VIP n\'est encore configurée.';

  @override
  String get vipHeadline =>
      'Débloquez l\'IA (créer des looks et interroger le guide) et les vidéos des tutoriels';

  @override
  String get signupPhotoFailed =>
      'Votre compte a été créé, mais la photo n\'a pas pu être enregistrée. Vous pourrez l\'ajouter plus tard depuis votre profil.';

  @override
  String get startupError =>
      'Impossible de démarrer l\'application. Vérifiez votre connexion.';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get coachGuideMe => 'Guide-moi';

  @override
  String get coachTitle => 'Guide maquillage';

  @override
  String get coachIntroTitle => 'Avant de commencer';

  @override
  String get coachIntroBody =>
      'Pour plus de précision, commence avec le visage démaquillé et prends une référence. Tout est mesuré sur le téléphone : aucune image n’est enregistrée ni envoyée.';

  @override
  String get coachTakeReference => 'Prendre la référence';

  @override
  String get coachSkip => 'Passer';

  @override
  String get coachTakingReference => 'Reste immobile en regardant la caméra…';

  @override
  String get coachReferenceFailed =>
      'Impossible de prendre la référence. On continue sans.';

  @override
  String get coachHoldTarget => 'Maintiens pour voir le look';

  @override
  String get coachMute => 'Couper le son';

  @override
  String get coachUnmute => 'Activer la voix';

  @override
  String get coachVoiceUnavailable =>
      'Ton téléphone n’a pas de voix pour cette langue : les conseils restent à l’écran.';

  @override
  String get coachNoZones =>
      'Ce look n’a pas de zones que le guide peut vérifier.';

  @override
  String get coachStarting => 'Regarde la caméra pour commencer.';

  @override
  String get coachDone => 'C’est fait ! Ton maquillage correspond au look.';

  @override
  String get coachLookAtCamera => 'Regarde la caméra de face.';

  @override
  String get coachComeCloser => 'Rapproche-toi un peu de la caméra.';

  @override
  String get coachMoreLight =>
      'Pas assez de lumière : cherche une lumière uniforme sur le visage.';

  @override
  String coachVerdictOk(String zone) {
    return '$zone : parfait !';
  }

  @override
  String coachTooLittle(String zone) {
    return '$zone : il manque de la couleur, ajoute-en un peu.';
  }

  @override
  String coachTooMuch(String zone) {
    return '$zone : il y en a trop, estompe ou retire un peu.';
  }

  @override
  String coachTooDark(String zone) {
    return '$zone : plus foncé que le look.';
  }

  @override
  String coachTooLight(String zone) {
    return '$zone : plus clair que le look.';
  }

  @override
  String coachOtherTone(String zone) {
    return '$zone : la teinte ne correspond pas au look.';
  }

  @override
  String coachNotVisible(String zone) {
    return '$zone : on ne la voit pas bien, tourne-toi un peu vers la caméra.';
  }

  @override
  String get coachLinerMissing =>
      'Eye-liner : il manque, trace le long des cils.';

  @override
  String get coachLinerThin => 'Eye-liner : trop fin, épaissis-le un peu.';

  @override
  String get coachLinerThick => 'Eye-liner : trop épais, affine-le.';

  @override
  String get coachWingShort =>
      'Eye-liner : la virgule est courte, allonge-la vers l’extérieur.';

  @override
  String get coachWingLong =>
      'Eye-liner : la virgule est longue, raccourcis-la.';

  @override
  String get coachLinerTooFar =>
      'Rapproche-toi de la caméra pour vérifier l’eye-liner.';

  @override
  String get coachStepsTitle => 'Étapes du look';

  @override
  String get coachStepsIntro =>
      'Impossible d’ouvrir la caméra pour te suivre. Suis les étapes dans l’ordre et touche « Fait » après chacune.';

  @override
  String coachStepColor(String zone, String amount) {
    return '$zone : applique la couleur de l’échantillon $amount.';
  }

  @override
  String get coachAmountLight => 'en couche légère';

  @override
  String get coachAmountMedium => 'en quantité moyenne';

  @override
  String get coachAmountStrong => 'bien couvrant';

  @override
  String coachStepLiner(String width) {
    return 'Eye-liner : trace la ligne des cils d’un trait $width.';
  }

  @override
  String coachStepLinerWing(String width) {
    return 'Eye-liner : trace la ligne des cils d’un trait $width et termine par une virgule vers l’extérieur.';
  }

  @override
  String get coachLinerWidthThin => 'fin';

  @override
  String get coachLinerWidthMedium => 'moyen';

  @override
  String get coachLinerWidthThick => 'épais';

  @override
  String coachStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get coachStepNext => 'Fait, suivant';

  @override
  String get coachStepBack => 'Précédent';

  @override
  String get coachStepsFinished => 'Tu as terminé toutes les étapes du look !';

  @override
  String get coachStepsRestart => 'Recommencer';

  @override
  String get coachZoneLips => 'Lèvres';

  @override
  String get coachZoneLipLiner => 'Crayon à lèvres';

  @override
  String get coachZoneCheeks => 'Blush';

  @override
  String get coachZoneEyeLiner => 'Eye-liner';

  @override
  String get coachZoneShadowLid => 'Fard de paupière';

  @override
  String get coachZoneShadowCrease => 'Fard du creux';

  @override
  String get coachZoneShadowOuterV => 'Fard en V externe';

  @override
  String get coachZoneShadowInnerCorner => 'Coin interne';

  @override
  String get coachZoneShadowBrowBone => 'Sous le sourcil';

  @override
  String get coachZonePrimer => 'Base lissante';

  @override
  String get coachZoneFoundation => 'Fond de teint';

  @override
  String get coachZoneConcealer => 'Anticernes';

  @override
  String get coachZoneBrows => 'Sourcils';

  @override
  String get coachZoneLashes => 'Mascara';

  @override
  String get coachZoneContour => 'Contouring';

  @override
  String get coachZoneHighlight => 'Enlumineur';

  @override
  String get coachZoneSetting => 'Fixation';

  @override
  String get coachStepPrimer =>
      'Base lissante : sur une peau propre et hydratée, applique une fine couche de base sur tout le visage.';

  @override
  String get coachStepConcealer =>
      'Anticernes : couvre les cernes et les imperfections avec une teinte égale ou légèrement plus claire que le fond de teint, et estompe les bords.';

  @override
  String get coachStepSetting =>
      'Fixation : applique une poudre translucide sur la zone T ou vaporise un spray fixateur à environ 20 cm du visage.';

  @override
  String coachStepBrows(String amount) {
    return 'Sourcils : comble les trous avec la couleur de l’échantillon $amount, par petits traits dans le sens des poils, puis brosse-les.';
  }

  @override
  String coachStepLashes(String coats) {
    return 'Mascara : $coats, de la racine vers les pointes.';
  }

  @override
  String get coachLashCoatsOne => 'une couche';

  @override
  String get coachLashCoatsTwo => 'deux couches';

  @override
  String get coachLashCoatsMany =>
      'deux ou trois couches, en peignant entre chacune';

  @override
  String coachStepContour(String amount) {
    return 'Contouring : applique la couleur de l’échantillon $amount sous la pommette, sur les tempes, le long de la mâchoire et sur les côtés du nez, puis estompe.';
  }

  @override
  String coachStepHighlight(String amount) {
    return 'Enlumineur : applique la couleur de l’échantillon $amount sur le haut de la pommette, l’arête du nez, l’arc de Cupidon, le centre du front et le menton.';
  }

  @override
  String get coachManualDone => 'Fait';

  @override
  String get coachSkipZone => 'Passer';

  @override
  String get coachSkipZoneHint =>
      'Passer à l’étape suivante sans vérifier celle-ci';

  @override
  String get studioLocalOnly =>
      'L\'IA n\'est pas encore connectée : voici le preset le plus proche de votre demande.';

  @override
  String get myAiLooksLocalOnly =>
      'L\'IA n\'est pas encore connectée : voici un look similaire.';

  @override
  String get authErrorInvalidEmail => 'Cet e-mail n\'est pas valide.';

  @override
  String authErrorWeakPassword(int min) {
    return 'Le mot de passe doit contenir au moins $min caractères.';
  }

  @override
  String get authErrorEmailInUse => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get authErrorWrongCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get passwordChanged => 'Mot de passe modifié.';

  @override
  String get changeBtn => 'Modifier';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfService => 'Conditions générales';

  @override
  String get thirdPartyLicenses => 'Licences tierces';

  @override
  String get legalDraftBanner =>
      'BROUILLON — ne pas publier : il manque les données du responsable ou la relecture juridique.';

  @override
  String get legalLoadError => 'Impossible d\'ouvrir le document.';

  @override
  String get privacyCenterTitle => 'Confidentialité et données';

  @override
  String get privacyCenterIntro =>
      'Votre compte et votre profil sont conservés uniquement sur ce téléphone. La caméra et les photos choisies sont traitées sur le téléphone et ne sont pas envoyées.';

  @override
  String get privacyYourData => 'Vos données sur ce téléphone';

  @override
  String get privacyCopyData => 'Copier mes données';

  @override
  String get privacyDataCopied =>
      'Vos données ont été copiées dans le presse-papiers.';

  @override
  String get privacyRightsTitle => 'Vos droits';

  @override
  String privacyRightsBody(String contact) {
    return 'Ici, vous pouvez voir et copier vos données ; les corriger dans Modifier le profil et les effacer avec Supprimer le compte. Pour d\'autres demandes, écrivez à : $contact';
  }

  @override
  String get manageSubscription => 'Gérer ou résilier l\'abonnement';

  @override
  String get manageSubscriptionAndroid =>
      'Ouvrez Google Play > votre profil > Paiements et abonnements > Abonnements, choisissez cette application et appuyez sur Résilier l\'abonnement.';

  @override
  String get manageSubscriptionIos =>
      'Ouvrez Réglages > votre nom > Abonnements, choisissez cette application et touchez Annuler l\'abonnement.';

  @override
  String get manageSubscriptionNote =>
      'Supprimer le compte ou désinstaller l\'application ne résilie pas l\'abonnement.';

  @override
  String get manageSubscriptionLink => 'Lien de la boutique';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien copié.';

  @override
  String get signupAcceptLegal =>
      'J\'ai lu et j\'accepte la politique de confidentialité et les conditions générales.';

  @override
  String get signupMustAccept =>
      'Pour créer un compte, vous devez accepter la politique de confidentialité et les conditions.';

  @override
  String signupUnderMinimumAge(int age) {
    return 'Vous devez avoir au moins $age ans pour créer un compte.';
  }

  @override
  String get signupLocalNotice =>
      'Votre compte est conservé uniquement sur ce téléphone. Sans serveur, pas de récupération du mot de passe par e-mail.';

  @override
  String get profilePhotoNotice =>
      'Facultatif. Conservée uniquement sur ce téléphone, réduite et sans données de localisation.';

  @override
  String get profilePhotoA11y => 'Photo de profil. Touchez pour la changer.';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get deleteAccountPartial =>
      'Votre compte a été supprimé, mais la photo de profil n\'a pas pu être effacée. Désinstaller l\'application l\'efface.';

  @override
  String get deleteAccountError =>
      'Le compte n\'a pas pu être supprimé. Rien n\'a été modifié ; réessayez.';

  @override
  String vipPricePerPeriod(String price, String period) {
    return '$price par $period';
  }

  @override
  String vipOneTime(String price) {
    return '$price, paiement unique';
  }

  @override
  String vipFreeTrial(String duration) {
    return 'Essai gratuit : $duration';
  }

  @override
  String vipIntroOffer(String price, String duration) {
    return 'Prix de lancement : $price pendant $duration';
  }

  @override
  String vipAutoRenewNotice(String store) {
    return 'Les abonnements se renouvellent automatiquement à la fin de chaque période, au prix indiqué, jusqu\'à leur résiliation dans $store. Le paiement est débité de votre compte $store à la confirmation de l\'achat. Résiliez avant le renouvellement pour ne pas être débité de la période suivante. Supprimer le compte ou l\'application ne résilie pas l\'abonnement.';
  }

  @override
  String vipPeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: 'semaine',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: 'mois',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: 'an',
    );
    return '$_temp0';
  }

  @override
  String get cameraRationaleTitle => 'Accès à la caméra';

  @override
  String get cameraRationaleBody =>
      'La caméra affiche en direct le maquillage virtuel et le guide de maquillage. Les images sont traitées sur ce téléphone : elles ne sont ni enregistrées ni envoyées.';

  @override
  String get cameraRationaleContinue => 'Continuer';

  @override
  String get cameraRationaleNotNow => 'Pas maintenant';

  @override
  String get cameraDeniedBody =>
      'Sans accès à la caméra, le maquillage en direct ne peut pas être affiché. Vous pouvez l\'autoriser quand vous voulez.';

  @override
  String get cameraAllow => 'Autoriser la caméra';

  @override
  String get cameraOpenSettings => 'Ouvrir les réglages';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get saveLookTooltip => 'Enregistrer le look';

  @override
  String get unsaveLookTooltip => 'Retirer des favoris';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Jour';

  @override
  String get themeDark => 'Nuit';

  @override
  String get appearanceDesc =>
      'Choisissez le mode jour ou nuit, ou suivez celui du téléphone.';

  @override
  String coachTooVivid(String zone) {
    return '$zone : la couleur est trop intense.';
  }

  @override
  String coachTooMuted(String zone) {
    return '$zone : la couleur est trop terne.';
  }

  @override
  String get coachTipLipsMore =>
      'Ajoutez une fine couche et pressez les lèvres avec un mouchoir.';

  @override
  String get coachTipLipsLess =>
      'Pressez un mouchoir sur les lèvres pour retirer l’excédent.';

  @override
  String get coachTipLipsVivid =>
      'Tamponnez avec un mouchoir et estompez le contour du bout du doigt.';

  @override
  String get coachTipLipsMuted =>
      'Appliquez directement le rouge à lèvres, sans estomper.';

  @override
  String get coachTipCheeksMore =>
      'Prenez peu de produit sur le pinceau et superposez petit à petit.';

  @override
  String get coachTipCheeksLess =>
      'Estompez au pinceau propre en cercles vers la tempe.';

  @override
  String get coachTipCheeksVivid =>
      'Passez l’éponge avec un peu de fond de teint pour l’adoucir.';

  @override
  String get coachTipCheeksMuted => 'Ajoutez un léger passage du même produit.';

  @override
  String get coachTipEyesMore =>
      'Prenez plus de produit et appliquez-le en tapotant.';

  @override
  String get coachTipEyesLess => 'Estompez le bord avec un pinceau propre.';

  @override
  String get coachTipEyesVivid =>
      'Estompez au pinceau propre avec une teinte chair par-dessus.';

  @override
  String get coachTipEyesMuted =>
      'Humidifiez légèrement le pinceau pour intensifier la couleur.';

  @override
  String get coachTipLinerMissing =>
      'Tracez la ligne par petits traits, de l’intérieur vers l’extérieur.';

  @override
  String get coachTipLinerThin =>
      'Repassez au ras des cils, par petits traits.';

  @override
  String get coachTipLinerThick =>
      'Nettoyez le bord supérieur avec un coton-tige.';

  @override
  String get coachTipWingShort =>
      'Allongez la pointe dans le prolongement de la paupière inférieure.';

  @override
  String get coachTipWingLong =>
      'Raccourcissez la pointe avec un coton-tige et un peu de démaquillant.';

  @override
  String get coachTipBrowsMore =>
      'Remplissez par petits traits dans le sens du poil.';

  @override
  String get coachTipBrowsLess => 'Brossez le sourcil pour l’adoucir.';

  @override
  String get coachTipBaseMore =>
      'Ajoutez une fine couche avec l’éponge humide.';

  @override
  String get coachTipBaseLess =>
      'Passez l’éponge humide propre pour retirer l’excédent.';

  @override
  String get coachTipTooDark =>
      'Essayez une teinte plus claire, ou appliquez moins et estompez.';

  @override
  String get coachTipTooLight =>
      'Essayez une teinte plus foncée, ou superposez petit à petit.';

  @override
  String get coachTipOtherTone =>
      'Vérifiez que le produit est de la même teinte que le look.';

  @override
  String get coachSummaryTitle => 'Résumé';

  @override
  String get coachOutcomeRightAway => 'réussi du premier coup';

  @override
  String get coachOutcomeCorrected => 'corrigé';

  @override
  String get coachOutcomeSkipped => 'passé sans vérifier';

  @override
  String get coachOutcomeManual => 'fait à la main';

  @override
  String get coachOutcomePending => 'en attente';

  @override
  String get coachBackToLook => 'Retour au look';

  @override
  String coachHeavierLeft(String zone) {
    return '$zone : plus chargé du côté gauche.';
  }

  @override
  String coachHeavierRight(String zone) {
    return '$zone : plus chargé du côté droit.';
  }

  @override
  String get coachTipUneven =>
      'Estompez ce côté ou ajoutez-en un peu de l’autre jusqu’à ce qu’ils soient égaux.';

  @override
  String get coachZoneShadowLowerLid => 'Paupière inférieure';

  @override
  String get studioLayerConcealer => 'Anticernes';

  @override
  String get studioLayerLipGradient => 'Dégradé des lèvres';

  @override
  String studioSparkleColor(String layer) {
    return 'Paillettes : $layer';
  }

  @override
  String get studioSparkleWhite => 'Paillettes blanches';

  @override
  String get studioEffectGlitter => 'Paillettes';

  @override
  String get ageScanTitle => 'Vérification de l\'âge';

  @override
  String get ageScanConsentBody =>
      'L\'application est réservée aux plus de 18 ans. Pour le vérifier, la caméra estime votre âge pendant quelques secondes. C\'est une donnée biométrique : elle est traitée uniquement sur ce téléphone, ni l\'image ni le résultat ne sont conservés et rien ne quitte le téléphone. Seul le oui ou non sert à créer votre compte. Pendant l\'utilisation de la caméra, la même vérification se répète toutes les quelques secondes.';

  @override
  String get ageScanAccept => 'J\'accepte, commencer';

  @override
  String get ageScanCancel => 'Annuler';

  @override
  String get ageScanLook =>
      'Regardez la caméra avec une bonne lumière, le visage découvert.';

  @override
  String ageScanProgress(int done, int total) {
    return 'Lecture… $done sur $total';
  }

  @override
  String get ageScanTimedOut =>
      'Nous n\'avons pas bien vu votre visage. Essayez avec plus de lumière, face à la caméra.';

  @override
  String get ageScanRetry => 'Réessayer';

  @override
  String get ageScanDeclined =>
      'Sans la vérification de l\'âge, le compte ne peut pas être créé.';

  @override
  String get ageScanMinor =>
      'Nous ne pouvons pas créer le compte : la vérification indique que vous pourriez avoir moins de 18 ans. L\'estimation peut se tromper, mais pour l\'instant il n\'y a pas d\'autre moyen de vérifier l\'âge.';

  @override
  String get ageBlockedLive =>
      'La caméra a été fermée : la vérification indique que vous pourriez avoir moins de 18 ans. L\'application est réservée aux adultes.';

  @override
  String get ageBlockedBack => 'Retour';

  @override
  String get privacyAgeCheck =>
      'Vérification de l\'âge : avec votre consentement, la caméra estime sur le téléphone si vous pourriez avoir moins de 18 ans. Ni l\'image ni le résultat ne sont conservés : ils n\'apparaissent donc pas parmi vos données.';

  @override
  String get appLockTitle => 'App verrouillée';

  @override
  String get appLockMessage =>
      'Déverrouillez avec l\'empreinte, le visage, le schéma ou le code du téléphone pour continuer.';

  @override
  String get appLockUnlock => 'Déverrouiller';

  @override
  String get appLockReason => 'Déverrouillez pour ouvrir l\'app';

  @override
  String get appLockCameraReason => 'Déverrouillez pour ouvrir la caméra';

  @override
  String get appLockCameraLocked =>
      'La caméra est verrouillée. Déverrouillez avec le verrouillage du téléphone pour l\'utiliser.';

  @override
  String get appLockNotConfigured =>
      'Votre téléphone n\'a pas de verrouillage d\'écran : configurez-en un pour protéger l\'app.';

  @override
  String get appLockSetting => 'Verrouiller avec le verrouillage du téléphone';

  @override
  String get appLockSettingDesc =>
      'Demande l\'empreinte, le visage, le schéma ou le code à l\'ouverture de l\'app, au retour après 30 secondes et à l\'ouverture de la caméra. L\'app ne voit jamais ces données : le téléphone répond seulement oui ou non.';

  @override
  String get appLockDisableReason =>
      'Déverrouillez pour désactiver le verrouillage';

  @override
  String myAiLooksWeeklyLeft(int left, int total) {
    return 'Il en reste $left sur $total cette semaine';
  }

  @override
  String get myAiLooksUnlimited => 'Sans limite (admin)';

  @override
  String get myAiLooksNeedVip =>
      'Créer des looks avec l\'IA fait partie du VIP.';

  @override
  String get aiBecomeVip => 'Devenir VIP';

  @override
  String get aiContinue => 'Continuer';

  @override
  String get coachAskTooltip => 'Demander à l\'IA';

  @override
  String get coachAskTitle => 'Demandez au guide';

  @override
  String get coachAskIntro =>
      'Posez toutes vos questions sur ce look. L\'IA (Claude) reçoit votre question et ce que le guide a mesuré, jamais l\'image de la caméra.';

  @override
  String get coachAskHint => 'Écrivez votre question';

  @override
  String get coachAskSend => 'Envoyer';

  @override
  String get coachAskListen => 'Demander à voix haute';

  @override
  String get coachAskStopListening => 'Arrêter l\'écoute';

  @override
  String get coachAskListening => 'Je vous écoute…';

  @override
  String get coachAskThinking => 'Réflexion…';

  @override
  String get coachAskYou => 'Vous';

  @override
  String get coachAskAi => 'Guide IA';

  @override
  String coachAskLeft(int count) {
    return 'Il vous reste $count questions aujourd\'hui';
  }

  @override
  String get coachAskQuota =>
      'Vous avez utilisé les questions du jour. Le guide continue ses indications.';

  @override
  String get coachAskNeedVip => 'Interroger l\'IA fait partie du VIP.';

  @override
  String get coachAskOffline =>
      'Pas de connexion avec l\'IA. Le guide continue ses indications.';

  @override
  String get coachAskUnavailable =>
      'L\'IA n\'est pas disponible pour le moment. Réessayez plus tard.';

  @override
  String get coachAskRefused =>
      'L\'IA n\'a pas pu répondre à cela. Essayez de reformuler.';

  @override
  String get coachAskError => 'La question n\'a pas pu être envoyée.';

  @override
  String get coachMicPermission =>
      'Pour poser une question à voix haute, il faut l\'autorisation du micro. Ce que vous dites est converti en texte par la reconnaissance vocale du téléphone et seul le texte est envoyé ; l\'app n\'enregistre pas d\'audio.';

  @override
  String get coachMicDenied =>
      'Pas d’autorisation du micro : écrivez la question.';

  @override
  String get coachMicNoMatch => 'Je n\'ai pas bien entendu. Réessayez.';

  @override
  String get coachMicUnavailable =>
      'La reconnaissance vocale n\'est pas disponible sur ce téléphone : écrivez la question.';

  @override
  String get coachMicNetwork =>
      'La reconnaissance vocale a besoin d’une connexion.';
}
