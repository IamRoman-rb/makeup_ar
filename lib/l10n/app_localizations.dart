import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AR Makeup App'**
  String get appTitle;

  /// No description provided for @discoverLooks.
  ///
  /// In en, this message translates to:
  /// **'Discover Looks'**
  String get discoverLooks;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for filters or brands...'**
  String get searchHint;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryLips.
  ///
  /// In en, this message translates to:
  /// **'Lips'**
  String get categoryLips;

  /// No description provided for @categoryEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get categoryEyes;

  /// No description provided for @categoryComplexion.
  ///
  /// In en, this message translates to:
  /// **'Complexion'**
  String get categoryComplexion;

  /// No description provided for @noLooksFound.
  ///
  /// In en, this message translates to:
  /// **'No looks found in {category} category.'**
  String noLooksFound(Object category);

  /// No description provided for @noResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\" in {category}.'**
  String noResultsFor(Object category, Object query);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter your details to sign in.'**
  String get loginSubtitle;

  /// No description provided for @emailOrUser.
  ///
  /// In en, this message translates to:
  /// **'Email or Username'**
  String get emailOrUser;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'LOG IN'**
  String get logIn;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get noAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Your Profile'**
  String get createProfile;

  /// No description provided for @joinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join GLAMOUR for a curated cosmetic experience.'**
  String get joinSubtitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @dob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dob;

  /// No description provided for @skinType.
  ///
  /// In en, this message translates to:
  /// **'Skin Type'**
  String get skinType;

  /// No description provided for @skinTone.
  ///
  /// In en, this message translates to:
  /// **'Skin Tone'**
  String get skinTone;

  /// No description provided for @personalTastes.
  ///
  /// In en, this message translates to:
  /// **'Personal Tastes'**
  String get personalTastes;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @skinTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'SKIN TYPE'**
  String get skinTypeLabel;

  /// No description provided for @toneLabel.
  ///
  /// In en, this message translates to:
  /// **'TONE'**
  String get toneLabel;

  /// No description provided for @savedLooks.
  ///
  /// In en, this message translates to:
  /// **'Saved\nLooks'**
  String get savedLooks;

  /// No description provided for @tutorials.
  ///
  /// In en, this message translates to:
  /// **'Tutorials'**
  String get tutorials;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @mySavedLooks.
  ///
  /// In en, this message translates to:
  /// **'My Saved Looks'**
  String get mySavedLooks;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All >'**
  String get viewAll;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @changePasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password and choose a new one.'**
  String get changePasswordDesc;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'This deletes from this phone your account, profile, photo, saved looks and My looks. It cannot be undone. If you have VIP, deleting the account does not cancel the subscription: cancel it in the store.'**
  String get deleteAccountDesc;

  /// No description provided for @deleteMyAccountBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account'**
  String get deleteMyAccountBtn;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language / Idioma'**
  String get selectLanguageTitle;

  /// No description provided for @selectLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for the application.'**
  String get selectLanguageDesc;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @tutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get tutorial;

  /// No description provided for @effectOn.
  ///
  /// In en, this message translates to:
  /// **'Effect On'**
  String get effectOn;

  /// No description provided for @effectOff.
  ///
  /// In en, this message translates to:
  /// **'Effect Off'**
  String get effectOff;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @errorSaving.
  ///
  /// In en, this message translates to:
  /// **'Error saving:'**
  String get errorSaving;

  /// No description provided for @loginFirst.
  ///
  /// In en, this message translates to:
  /// **'Please log in first.'**
  String get loginFirst;

  /// No description provided for @noSavedLooks.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any looks yet.\nExplore the catalog to find your favorites!'**
  String get noSavedLooks;

  /// No description provided for @unknownLook.
  ///
  /// In en, this message translates to:
  /// **'Unknown Look'**
  String get unknownLook;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @mirror.
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get mirror;

  /// No description provided for @viewTutorial.
  ///
  /// In en, this message translates to:
  /// **'View tutorial'**
  String get viewTutorial;

  /// No description provided for @testFilterNone.
  ///
  /// In en, this message translates to:
  /// **'No filter'**
  String get testFilterNone;

  /// No description provided for @testFilterIntensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get testFilterIntensity;

  /// No description provided for @testFilterNote.
  ///
  /// In en, this message translates to:
  /// **'New engine (beta): each look is applied in full with face tracking. The first time it takes a few seconds to load.'**
  String get testFilterNote;

  /// No description provided for @testFilterShowPoints.
  ///
  /// In en, this message translates to:
  /// **'Show points'**
  String get testFilterShowPoints;

  /// No description provided for @testFilterZoneAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get testFilterZoneAll;

  /// No description provided for @testFilterZoneLips.
  ///
  /// In en, this message translates to:
  /// **'Lips'**
  String get testFilterZoneLips;

  /// No description provided for @testFilterZoneEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get testFilterZoneEyes;

  /// No description provided for @testFilterZoneCheeks.
  ///
  /// In en, this message translates to:
  /// **'Cheeks'**
  String get testFilterZoneCheeks;

  /// No description provided for @testFilterZoneSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get testFilterZoneSkin;

  /// No description provided for @testFilterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live makeup isn\'t available on this device. Showing the regular mirror.'**
  String get testFilterUnavailable;

  /// No description provided for @testFilterScreenCaptured.
  ///
  /// In en, this message translates to:
  /// **'For privacy, the camera is hidden while the screen is being recorded or mirrored.'**
  String get testFilterScreenCaptured;

  /// No description provided for @testFilterCompare.
  ///
  /// In en, this message translates to:
  /// **'Hold to compare'**
  String get testFilterCompare;

  /// No description provided for @testFilterFinishMatte.
  ///
  /// In en, this message translates to:
  /// **'Matte'**
  String get testFilterFinishMatte;

  /// No description provided for @testFilterFinishSatin.
  ///
  /// In en, this message translates to:
  /// **'Satin'**
  String get testFilterFinishSatin;

  /// No description provided for @testFilterFinishGloss.
  ///
  /// In en, this message translates to:
  /// **'Gloss'**
  String get testFilterFinishGloss;

  /// No description provided for @testFilterFinishShimmer.
  ///
  /// In en, this message translates to:
  /// **'Shimmer'**
  String get testFilterFinishShimmer;

  /// No description provided for @fillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields'**
  String get fillRequiredFields;

  /// No description provided for @registrationError.
  ///
  /// In en, this message translates to:
  /// **'Registration error'**
  String get registrationError;

  /// No description provided for @stepByStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-Step Guide'**
  String get stepByStepTitle;

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'STEP'**
  String get stepLabel;

  /// No description provided for @backBtn.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backBtn;

  /// No description provided for @finishBtn.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishBtn;

  /// No description provided for @nextStepBtn.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get nextStepBtn;

  /// No description provided for @tutStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Luminous Foundation'**
  String get tutStep1Title;

  /// No description provided for @tutStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Apply a few drops of foundation to the center of your face. Blend outwards using a brush or damp sponge for a natural, radiant, and even finish.'**
  String get tutStep1Desc;

  /// No description provided for @tutStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Velvet Liquid Blush'**
  String get tutStep2Title;

  /// No description provided for @tutStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Place three small dots of liquid blush on your high cheekbones. Blend quickly with light taps towards your temples for a spectacular lifting effect.'**
  String get tutStep2Desc;

  /// No description provided for @tutStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Gold Highlighter'**
  String get tutStep3Title;

  /// No description provided for @tutStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Gently apply the highlighter to the high points of your face: tops of your cheekbones, bridge of your nose, and cupid\'s bow for a dazzling glow.'**
  String get tutStep3Desc;

  /// Botón que abre el espejo con el maquillaje del look.
  ///
  /// In en, this message translates to:
  /// **'Try on in AR'**
  String get tryOnAr;

  /// Título de la pantalla de creación de looks con IA (admin).
  ///
  /// In en, this message translates to:
  /// **'AI Studio'**
  String get studioTitle;

  /// Opción del menú de admin del catálogo.
  ///
  /// In en, this message translates to:
  /// **'Create with AI (Studio)'**
  String get studioMenuStudio;

  /// Opción del menú de admin del catálogo.
  ///
  /// In en, this message translates to:
  /// **'Edit tutorial steps'**
  String get studioMenuSteps;

  /// Ayuda del campo de texto del Studio.
  ///
  /// In en, this message translates to:
  /// **'Describe the look (e.g. gothic lips and orange blush)'**
  String get studioPromptHint;

  /// Botón que pide 3 variantes a la IA.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get studioGenerate;

  /// Ayuda del campo de remix.
  ///
  /// In en, this message translates to:
  /// **'Tweak (e.g. more natural, warmer tones)'**
  String get studioRemixHint;

  /// Botón que modifica la variante elegida con IA.
  ///
  /// In en, this message translates to:
  /// **'Remix'**
  String get studioRemix;

  /// Nota sobre la vista previa del Studio.
  ///
  /// In en, this message translates to:
  /// **'Studio: pick a variant and adjust it before publishing.'**
  String get studioNote;

  /// Estado inicial del Studio.
  ///
  /// In en, this message translates to:
  /// **'Write a request and tap Generate.'**
  String get studioEmpty;

  /// Botón del Studio.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get studioSaveDraft;

  /// Botón del Studio.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get studioPublish;

  /// Lista de borradores del Studio.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get studioDrafts;

  /// Lista de borradores vacía.
  ///
  /// In en, this message translates to:
  /// **'No drafts.'**
  String get studioNoDrafts;

  /// Acción sobre un borrador.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get studioDeleteDraft;

  /// Confirmación.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get studioSaved;

  /// Confirmación.
  ///
  /// In en, this message translates to:
  /// **'Look published to the catalog.'**
  String get studioPublished;

  /// Error al guardar o publicar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Check your connection.'**
  String get studioSaveError;

  /// Campo del nombre del look.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get studioName;

  /// Campo de categoría del look.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get studioCategory;

  /// Campo de imagen del catálogo.
  ///
  /// In en, this message translates to:
  /// **'Image URL (optional)'**
  String get studioImageUrl;

  /// Botón de diálogo.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get studioCancel;

  /// Botón de diálogo.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get studioAccept;

  /// Quitar una capa de la receta.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get studioRemove;

  /// Campo de color HEX.
  ///
  /// In en, this message translates to:
  /// **'Color (#RRGGBB)'**
  String get studioColorHex;

  /// Acabado del labial.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get studioFinish;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Lipstick'**
  String get studioLayerLips;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Lip liner'**
  String get studioLayerLipLiner;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get studioLayerCheeks;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get studioLayerFoundation;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Contour'**
  String get studioLayerContour;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get studioLayerHighlight;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner'**
  String get studioLayerEyeLiner;

  /// Capa editable.
  ///
  /// In en, this message translates to:
  /// **'Lashes'**
  String get studioLayerLashes;

  /// Capa editable (sombra de ojos número index).
  ///
  /// In en, this message translates to:
  /// **'Shadow {index}'**
  String studioLayerShadow(int index);

  /// Aviso de respaldo.
  ///
  /// In en, this message translates to:
  /// **'The AI returned no valid variants: showing the closest preset.'**
  String get studioFallback;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use the Studio.'**
  String get studioErrorAuth;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'Only admins can generate looks.'**
  String get studioErrorAdmin;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'The request must be 1 to 300 characters.'**
  String get studioErrorInput;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'Today\'s quota is used up. Try tomorrow.'**
  String get studioErrorQuota;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'The generator isn\'t responding. Try again later.'**
  String get studioErrorUnavailable;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'The app failed verification (App Check).'**
  String get studioErrorAppCheck;

  /// Error de generación.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t generate.'**
  String get studioErrorUnknown;

  /// No description provided for @studioFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From photo'**
  String get studioFromPhoto;

  /// No description provided for @studioPalette.
  ///
  /// In en, this message translates to:
  /// **'Product palette'**
  String get studioPalette;

  /// No description provided for @studioPhotoNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reference photo'**
  String get studioPhotoNoticeTitle;

  /// No description provided for @studioPhotoNotice.
  ///
  /// In en, this message translates to:
  /// **'The photo is analyzed on this phone: it is not uploaded or stored. Use your own photos or ones you have permission to use from the person shown.'**
  String get studioPhotoNotice;

  /// No description provided for @studioContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get studioContinue;

  /// No description provided for @studioPhotoNoFace.
  ///
  /// In en, this message translates to:
  /// **'No face was found in the photo.'**
  String get studioPhotoNoFace;

  /// No description provided for @studioPhotoSmall.
  ///
  /// In en, this message translates to:
  /// **'The face is too small: use a closer photo.'**
  String get studioPhotoSmall;

  /// No description provided for @studioPhotoProfile.
  ///
  /// In en, this message translates to:
  /// **'The face is turned: use a front-facing photo.'**
  String get studioPhotoProfile;

  /// No description provided for @studioPhotoBad.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be analyzed.'**
  String get studioPhotoBad;

  /// No description provided for @studioPhotoFaithful.
  ///
  /// In en, this message translates to:
  /// **'Photo · faithful'**
  String get studioPhotoFaithful;

  /// No description provided for @studioPhotoBolder.
  ///
  /// In en, this message translates to:
  /// **'Photo · bolder'**
  String get studioPhotoBolder;

  /// No description provided for @studioPhotoSubtler.
  ///
  /// In en, this message translates to:
  /// **'Photo · subtler'**
  String get studioPhotoSubtler;

  /// No description provided for @studioPhotoRough.
  ///
  /// In en, this message translates to:
  /// **'Approximate match: check the colors in the preview.'**
  String get studioPhotoRough;

  /// No description provided for @studioRegionConfidence.
  ///
  /// In en, this message translates to:
  /// **'{layer}: {percent}%'**
  String studioRegionConfidence(String layer, int percent);

  /// No description provided for @studioPaletteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No colors were found in the photo.'**
  String get studioPaletteEmpty;

  /// No description provided for @studioPalettePickLayer.
  ///
  /// In en, this message translates to:
  /// **'Where does this color go?'**
  String get studioPalettePickLayer;

  /// No description provided for @studioNewShadow.
  ///
  /// In en, this message translates to:
  /// **'New shadow'**
  String get studioNewShadow;

  /// No description provided for @studioQaTitle.
  ///
  /// In en, this message translates to:
  /// **'Quality check'**
  String get studioQaTitle;

  /// No description provided for @studioQaVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get studioQaVisibility;

  /// No description provided for @studioQaClipping.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get studioQaClipping;

  /// No description provided for @studioQaConsistency.
  ///
  /// In en, this message translates to:
  /// **'Skin tones'**
  String get studioQaConsistency;

  /// No description provided for @studioQaCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get studioQaCoverage;

  /// No description provided for @studioQaCost.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get studioQaCost;

  /// No description provided for @studioQaOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get studioQaOk;

  /// No description provided for @studioQaCostOk.
  ///
  /// In en, this message translates to:
  /// **'Within what was measured on the reference phone'**
  String get studioQaCostOk;

  /// No description provided for @studioQaInvisible.
  ///
  /// In en, this message translates to:
  /// **'{layer}: not visible on any skin tone'**
  String studioQaInvisible(String layer);

  /// No description provided for @studioQaSubtle.
  ///
  /// In en, this message translates to:
  /// **'{layer}: barely visible'**
  String studioQaSubtle(String layer);

  /// No description provided for @studioQaWashedOut.
  ///
  /// In en, this message translates to:
  /// **'{layer}: very saturated, washes out in light'**
  String studioQaWashedOut(String layer);

  /// No description provided for @studioQaChalky.
  ///
  /// In en, this message translates to:
  /// **'{layer}: looks chalky on deep skin'**
  String studioQaChalky(String layer);

  /// No description provided for @studioQaAshy.
  ///
  /// In en, this message translates to:
  /// **'{layer}: looks ashy on deep skin'**
  String studioQaAshy(String layer);

  /// No description provided for @studioQaFades.
  ///
  /// In en, this message translates to:
  /// **'{layer}: not visible on some skin tones'**
  String studioQaFades(String layer);

  /// No description provided for @studioQaExtremeLiner.
  ///
  /// In en, this message translates to:
  /// **'Liner and wing at maximum'**
  String get studioQaExtremeLiner;

  /// No description provided for @studioQaMaskFoundation.
  ///
  /// In en, this message translates to:
  /// **'Very heavy foundation (mask effect)'**
  String get studioQaMaskFoundation;

  /// No description provided for @studioQaHeavyBlush.
  ///
  /// In en, this message translates to:
  /// **'Very large, intense blush'**
  String get studioQaHeavyBlush;

  /// No description provided for @studioQaEffects.
  ///
  /// In en, this message translates to:
  /// **'3 effects at once: not measured on the reference phone'**
  String get studioQaEffects;

  /// No description provided for @studioQaBlocked.
  ///
  /// In en, this message translates to:
  /// **'Fix the items in red to publish.'**
  String get studioQaBlocked;

  /// No description provided for @studioLayerIris.
  ///
  /// In en, this message translates to:
  /// **'Iris (colored lenses)'**
  String get studioLayerIris;

  /// No description provided for @studioLayerBrows.
  ///
  /// In en, this message translates to:
  /// **'Brows'**
  String get studioLayerBrows;

  /// No description provided for @myAiLooksTitle.
  ///
  /// In en, this message translates to:
  /// **'My AI looks'**
  String get myAiLooksTitle;

  /// No description provided for @myAiLooksPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the look (e.g. red lips and graphic liner)'**
  String get myAiLooksPromptHint;

  /// No description provided for @myAiLooksWeeklyLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} per week with VIP'**
  String myAiLooksWeeklyLimit(int count);

  /// No description provided for @myAiLooksGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get myAiLooksGenerate;

  /// No description provided for @myAiLooksVariants.
  ///
  /// In en, this message translates to:
  /// **'Pick a variant'**
  String get myAiLooksVariants;

  /// No description provided for @myAiLooksSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get myAiLooksSuggestion;

  /// No description provided for @myAiLooksTry.
  ///
  /// In en, this message translates to:
  /// **'Try on'**
  String get myAiLooksTry;

  /// No description provided for @myAiLooksSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get myAiLooksSave;

  /// No description provided for @myAiLooksSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your looks'**
  String get myAiLooksSaved;

  /// No description provided for @myAiLooksSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get myAiLooksSavedTitle;

  /// No description provided for @myAiLooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any AI looks yet.'**
  String get myAiLooksEmpty;

  /// No description provided for @myAiLooksDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get myAiLooksDelete;

  /// No description provided for @myAiLooksDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String myAiLooksDeleteConfirm(String name);

  /// No description provided for @myAiLooksErrorQuota.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already created this week\'s {count} AI looks. They renew on Monday.'**
  String myAiLooksErrorQuota(int count);

  /// No description provided for @myAiLooksErrorFull.
  ///
  /// In en, this message translates to:
  /// **'You already have {count} saved looks. Delete one to save another.'**
  String myAiLooksErrorFull(int count);

  /// No description provided for @myAiLooksErrorLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create looks.'**
  String get myAiLooksErrorLogin;

  /// No description provided for @myAiLooksErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete. Please try again.'**
  String get myAiLooksErrorGeneric;

  /// No description provided for @myAiLooksFallback.
  ///
  /// In en, this message translates to:
  /// **'The AI didn\'t respond: here\'s a similar look.'**
  String get myAiLooksFallback;

  /// No description provided for @myAiLooksInvalidPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write between 1 and {max} characters.'**
  String myAiLooksInvalidPrompt(int max);

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in: {details}'**
  String loginError(String details);

  /// No description provided for @errorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {details}'**
  String errorWithDetails(String details);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @catalogCreateLookTooltip.
  ///
  /// In en, this message translates to:
  /// **'Create look (admin)'**
  String get catalogCreateLookTooltip;

  /// No description provided for @catalogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the looks: {details}'**
  String catalogLoadError(String details);

  /// No description provided for @filterEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New look'**
  String get filterEditorNewTitle;

  /// No description provided for @filterEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit look'**
  String get filterEditorEditTitle;

  /// No description provided for @filterEditorDefaultName.
  ///
  /// In en, this message translates to:
  /// **'New look'**
  String get filterEditorDefaultName;

  /// No description provided for @filterEditorSaved.
  ///
  /// In en, this message translates to:
  /// **'Look saved! 🚀'**
  String get filterEditorSaved;

  /// No description provided for @filterEditorSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the look: {details}'**
  String filterEditorSaveError(String details);

  /// No description provided for @filterEditorDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete look?'**
  String get filterEditorDeleteTitle;

  /// No description provided for @filterEditorDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get filterEditorDeleteBody;

  /// No description provided for @filterEditorDeleted.
  ///
  /// In en, this message translates to:
  /// **'Look deleted 🗑️'**
  String get filterEditorDeleted;

  /// No description provided for @filterEditorAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only an admin can create or edit looks.'**
  String get filterEditorAdminOnly;

  /// No description provided for @filterEditorDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete look'**
  String get filterEditorDeleteTooltip;

  /// No description provided for @filterEditorName.
  ///
  /// In en, this message translates to:
  /// **'Look name'**
  String get filterEditorName;

  /// No description provided for @filterEditorCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterEditorCategory;

  /// No description provided for @filterEditorCoverUrl.
  ///
  /// In en, this message translates to:
  /// **'Cover image URL (optional)'**
  String get filterEditorCoverUrl;

  /// No description provided for @filterEditorVideoUrl.
  ///
  /// In en, this message translates to:
  /// **'Tutorial video URL (optional, VIP only)'**
  String get filterEditorVideoUrl;

  /// No description provided for @filterEditorSteps.
  ///
  /// In en, this message translates to:
  /// **'Tutorial steps'**
  String get filterEditorSteps;

  /// No description provided for @filterEditorAddStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get filterEditorAddStep;

  /// No description provided for @filterEditorNoSteps.
  ///
  /// In en, this message translates to:
  /// **'No steps yet.'**
  String get filterEditorNoSteps;

  /// No description provided for @filterEditorStep.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String filterEditorStep(int number);

  /// No description provided for @filterEditorRemoveStep.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get filterEditorRemoveStep;

  /// No description provided for @filterEditorStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get filterEditorStepTitle;

  /// No description provided for @filterEditorStepImage.
  ///
  /// In en, this message translates to:
  /// **'Image URL (optional)'**
  String get filterEditorStepImage;

  /// No description provided for @filterEditorStepDescription.
  ///
  /// In en, this message translates to:
  /// **'Description / instructions'**
  String get filterEditorStepDescription;

  /// No description provided for @stepsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no steps for this look yet.'**
  String get stepsEmpty;

  /// No description provided for @tutorialNoVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'No video for this look'**
  String get tutorialNoVideoTitle;

  /// No description provided for @tutorialNoVideoBody.
  ///
  /// In en, this message translates to:
  /// **'We haven\'t uploaded a video for this tutorial yet.'**
  String get tutorialNoVideoBody;

  /// No description provided for @tutorialVipTitle.
  ///
  /// In en, this message translates to:
  /// **'VIP tutorial'**
  String get tutorialVipTitle;

  /// No description provided for @tutorialVipBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock the secrets of this look.'**
  String get tutorialVipBody;

  /// No description provided for @becomeVip.
  ///
  /// In en, this message translates to:
  /// **'Go VIP'**
  String get becomeVip;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile: {details}'**
  String profileLoadError(String details);

  /// No description provided for @profileNoData.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your profile data.'**
  String get profileNoData;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences: {list}'**
  String profilePreferences(String list);

  /// No description provided for @profileDefaultBio.
  ///
  /// In en, this message translates to:
  /// **'Exploring elegant, minimalist aesthetics.'**
  String get profileDefaultBio;

  /// No description provided for @skinTypeCombined.
  ///
  /// In en, this message translates to:
  /// **'Combination'**
  String get skinTypeCombined;

  /// No description provided for @skinTypeOily.
  ///
  /// In en, this message translates to:
  /// **'Oily'**
  String get skinTypeOily;

  /// No description provided for @skinTypeDry.
  ///
  /// In en, this message translates to:
  /// **'Dry'**
  String get skinTypeDry;

  /// No description provided for @skinTypeSensitive.
  ///
  /// In en, this message translates to:
  /// **'Sensitive'**
  String get skinTypeSensitive;

  /// No description provided for @skinToneLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get skinToneLight;

  /// No description provided for @skinToneMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get skinToneMedium;

  /// No description provided for @skinToneTan.
  ///
  /// In en, this message translates to:
  /// **'Tan'**
  String get skinToneTan;

  /// No description provided for @skinToneDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get skinToneDeep;

  /// No description provided for @prefNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get prefNatural;

  /// No description provided for @prefGlamour.
  ///
  /// In en, this message translates to:
  /// **'Glamour'**
  String get prefGlamour;

  /// No description provided for @prefMinimalist.
  ///
  /// In en, this message translates to:
  /// **'Minimalist'**
  String get prefMinimalist;

  /// No description provided for @prefBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get prefBold;

  /// No description provided for @prefSkincare.
  ///
  /// In en, this message translates to:
  /// **'Skincare focus'**
  String get prefSkincare;

  /// No description provided for @vipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'VIP isn\'t available in this version.'**
  String get vipUnavailable;

  /// No description provided for @vipLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the VIP plans.\n{details}'**
  String vipLoadError(String details);

  /// No description provided for @vipPurchased.
  ///
  /// In en, this message translates to:
  /// **'Done, you\'re VIP! 🎉 It activates in a few seconds.'**
  String get vipPurchased;

  /// No description provided for @vipPurchaseError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the purchase: {details}'**
  String vipPurchaseError(String details);

  /// No description provided for @vipRestored.
  ///
  /// In en, this message translates to:
  /// **'We found your VIP subscription! 🎉 It activates in a few seconds.'**
  String get vipRestored;

  /// No description provided for @vipNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No purchases to restore.'**
  String get vipNothingToRestore;

  /// No description provided for @vipRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get vipRestore;

  /// No description provided for @vipNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No VIP plan is set up yet.'**
  String get vipNoPlans;

  /// No description provided for @vipHeadline.
  ///
  /// In en, this message translates to:
  /// **'Unlock AI (create looks and ask the guide) and the tutorial videos'**
  String get vipHeadline;

  /// No description provided for @signupPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account was created, but we couldn\'t save the photo. You can add it later from your profile.'**
  String get signupPhotoFailed;

  /// No description provided for @startupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the app. Check your connection.'**
  String get startupError;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @coachGuideMe.
  ///
  /// In en, this message translates to:
  /// **'Guide me'**
  String get coachGuideMe;

  /// No description provided for @coachTitle.
  ///
  /// In en, this message translates to:
  /// **'Makeup guide'**
  String get coachTitle;

  /// No description provided for @coachIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get coachIntroTitle;

  /// No description provided for @coachIntroBody.
  ///
  /// In en, this message translates to:
  /// **'For better accuracy, start with a clean face and take a reference. Everything is measured on your phone: no image is saved or uploaded.'**
  String get coachIntroBody;

  /// No description provided for @coachTakeReference.
  ///
  /// In en, this message translates to:
  /// **'Take reference'**
  String get coachTakeReference;

  /// No description provided for @coachSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get coachSkip;

  /// No description provided for @coachTakingReference.
  ///
  /// In en, this message translates to:
  /// **'Hold still and look at the camera…'**
  String get coachTakingReference;

  /// No description provided for @coachReferenceFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t take the reference. Continuing without it.'**
  String get coachReferenceFailed;

  /// No description provided for @coachHoldTarget.
  ///
  /// In en, this message translates to:
  /// **'Hold to see the look'**
  String get coachHoldTarget;

  /// No description provided for @coachMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get coachMute;

  /// No description provided for @coachUnmute.
  ///
  /// In en, this message translates to:
  /// **'Turn voice on'**
  String get coachUnmute;

  /// No description provided for @coachVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your phone has no voice for this language: tips stay on screen.'**
  String get coachVoiceUnavailable;

  /// No description provided for @coachNoZones.
  ///
  /// In en, this message translates to:
  /// **'This look has no areas the guide can check.'**
  String get coachNoZones;

  /// No description provided for @coachStarting.
  ///
  /// In en, this message translates to:
  /// **'Look at the camera to start.'**
  String get coachStarting;

  /// No description provided for @coachDone.
  ///
  /// In en, this message translates to:
  /// **'Done! Your makeup matches the look.'**
  String get coachDone;

  /// No description provided for @coachLookAtCamera.
  ///
  /// In en, this message translates to:
  /// **'Face the camera.'**
  String get coachLookAtCamera;

  /// No description provided for @coachComeCloser.
  ///
  /// In en, this message translates to:
  /// **'Move a bit closer to the camera.'**
  String get coachComeCloser;

  /// No description provided for @coachMoreLight.
  ///
  /// In en, this message translates to:
  /// **'Not enough light: find even light on your face.'**
  String get coachMoreLight;

  /// No description provided for @coachVerdictOk.
  ///
  /// In en, this message translates to:
  /// **'{zone}: looks good!'**
  String coachVerdictOk(String zone);

  /// No description provided for @coachTooLittle.
  ///
  /// In en, this message translates to:
  /// **'{zone}: needs more color, add a bit more.'**
  String coachTooLittle(String zone);

  /// No description provided for @coachTooMuch.
  ///
  /// In en, this message translates to:
  /// **'{zone}: too much, blend or remove a little.'**
  String coachTooMuch(String zone);

  /// No description provided for @coachTooDark.
  ///
  /// In en, this message translates to:
  /// **'{zone}: darker than the look.'**
  String coachTooDark(String zone);

  /// No description provided for @coachTooLight.
  ///
  /// In en, this message translates to:
  /// **'{zone}: lighter than the look.'**
  String coachTooLight(String zone);

  /// No description provided for @coachOtherTone.
  ///
  /// In en, this message translates to:
  /// **'{zone}: the shade doesn’t match the look.'**
  String coachOtherTone(String zone);

  /// No description provided for @coachNotVisible.
  ///
  /// In en, this message translates to:
  /// **'{zone}: can’t see it well, turn a bit toward the camera.'**
  String coachNotVisible(String zone);

  /// No description provided for @coachLinerMissing.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: missing, trace along your lash line.'**
  String get coachLinerMissing;

  /// No description provided for @coachLinerThin.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: too thin, make it a bit thicker.'**
  String get coachLinerThin;

  /// No description provided for @coachLinerThick.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: too thick, make it thinner.'**
  String get coachLinerThick;

  /// No description provided for @coachWingShort.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: the wing is short, extend it outward.'**
  String get coachWingShort;

  /// No description provided for @coachWingLong.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: the wing is long, shorten it.'**
  String get coachWingLong;

  /// No description provided for @coachLinerTooFar.
  ///
  /// In en, this message translates to:
  /// **'Move closer to the camera to check your eyeliner.'**
  String get coachLinerTooFar;

  /// No description provided for @coachStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Look steps'**
  String get coachStepsTitle;

  /// No description provided for @coachStepsIntro.
  ///
  /// In en, this message translates to:
  /// **'The camera couldn’t be opened to check you. Follow the steps in order and tap “Done” after each one.'**
  String get coachStepsIntro;

  /// No description provided for @coachStepColor.
  ///
  /// In en, this message translates to:
  /// **'{zone}: apply the swatch color {amount}.'**
  String coachStepColor(String zone, String amount);

  /// No description provided for @coachAmountLight.
  ///
  /// In en, this message translates to:
  /// **'in a light layer'**
  String get coachAmountLight;

  /// No description provided for @coachAmountMedium.
  ///
  /// In en, this message translates to:
  /// **'in a medium amount'**
  String get coachAmountMedium;

  /// No description provided for @coachAmountStrong.
  ///
  /// In en, this message translates to:
  /// **'with full coverage'**
  String get coachAmountStrong;

  /// No description provided for @coachStepLiner.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: trace the lash line with a {width} line.'**
  String coachStepLiner(String width);

  /// No description provided for @coachStepLinerWing.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner: trace the lash line with a {width} line and finish with a wing outward.'**
  String coachStepLinerWing(String width);

  /// No description provided for @coachLinerWidthThin.
  ///
  /// In en, this message translates to:
  /// **'thin'**
  String get coachLinerWidthThin;

  /// No description provided for @coachLinerWidthMedium.
  ///
  /// In en, this message translates to:
  /// **'medium'**
  String get coachLinerWidthMedium;

  /// No description provided for @coachLinerWidthThick.
  ///
  /// In en, this message translates to:
  /// **'thick'**
  String get coachLinerWidthThick;

  /// No description provided for @coachStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String coachStepProgress(int current, int total);

  /// No description provided for @coachStepNext.
  ///
  /// In en, this message translates to:
  /// **'Done, next'**
  String get coachStepNext;

  /// No description provided for @coachStepBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get coachStepBack;

  /// No description provided for @coachStepsFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished all the steps of the look!'**
  String get coachStepsFinished;

  /// No description provided for @coachStepsRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get coachStepsRestart;

  /// No description provided for @coachZoneLips.
  ///
  /// In en, this message translates to:
  /// **'Lips'**
  String get coachZoneLips;

  /// No description provided for @coachZoneLipLiner.
  ///
  /// In en, this message translates to:
  /// **'Lip liner'**
  String get coachZoneLipLiner;

  /// No description provided for @coachZoneCheeks.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get coachZoneCheeks;

  /// No description provided for @coachZoneEyeLiner.
  ///
  /// In en, this message translates to:
  /// **'Eyeliner'**
  String get coachZoneEyeLiner;

  /// No description provided for @coachZoneShadowLid.
  ///
  /// In en, this message translates to:
  /// **'Lid shadow'**
  String get coachZoneShadowLid;

  /// No description provided for @coachZoneShadowCrease.
  ///
  /// In en, this message translates to:
  /// **'Crease shadow'**
  String get coachZoneShadowCrease;

  /// No description provided for @coachZoneShadowOuterV.
  ///
  /// In en, this message translates to:
  /// **'Outer V shadow'**
  String get coachZoneShadowOuterV;

  /// No description provided for @coachZoneShadowInnerCorner.
  ///
  /// In en, this message translates to:
  /// **'Inner corner'**
  String get coachZoneShadowInnerCorner;

  /// No description provided for @coachZoneShadowBrowBone.
  ///
  /// In en, this message translates to:
  /// **'Brow bone'**
  String get coachZoneShadowBrowBone;

  /// No description provided for @coachZonePrimer.
  ///
  /// In en, this message translates to:
  /// **'Primer'**
  String get coachZonePrimer;

  /// No description provided for @coachZoneFoundation.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get coachZoneFoundation;

  /// No description provided for @coachZoneConcealer.
  ///
  /// In en, this message translates to:
  /// **'Concealer'**
  String get coachZoneConcealer;

  /// No description provided for @coachZoneBrows.
  ///
  /// In en, this message translates to:
  /// **'Brows'**
  String get coachZoneBrows;

  /// No description provided for @coachZoneLashes.
  ///
  /// In en, this message translates to:
  /// **'Mascara'**
  String get coachZoneLashes;

  /// No description provided for @coachZoneContour.
  ///
  /// In en, this message translates to:
  /// **'Contour'**
  String get coachZoneContour;

  /// No description provided for @coachZoneHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get coachZoneHighlight;

  /// No description provided for @coachZoneSetting.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get coachZoneSetting;

  /// No description provided for @coachStepPrimer.
  ///
  /// In en, this message translates to:
  /// **'Primer: on clean, moisturized skin, apply a thin layer of primer all over the face.'**
  String get coachStepPrimer;

  /// No description provided for @coachStepConcealer.
  ///
  /// In en, this message translates to:
  /// **'Concealer: cover dark circles and blemishes with a shade equal to or slightly lighter than your foundation, and blend the edges.'**
  String get coachStepConcealer;

  /// No description provided for @coachStepSetting.
  ///
  /// In en, this message translates to:
  /// **'Setting: apply translucent powder on the T-zone or mist setting spray about 20 cm from your face.'**
  String get coachStepSetting;

  /// No description provided for @coachStepBrows.
  ///
  /// In en, this message translates to:
  /// **'Brows: fill in the gaps with the swatch color {amount}, using short strokes in the direction of the hairs, then brush them.'**
  String coachStepBrows(String amount);

  /// No description provided for @coachStepLashes.
  ///
  /// In en, this message translates to:
  /// **'Mascara: {coats}, from the roots to the tips.'**
  String coachStepLashes(String coats);

  /// No description provided for @coachLashCoatsOne.
  ///
  /// In en, this message translates to:
  /// **'one coat'**
  String get coachLashCoatsOne;

  /// No description provided for @coachLashCoatsTwo.
  ///
  /// In en, this message translates to:
  /// **'two coats'**
  String get coachLashCoatsTwo;

  /// No description provided for @coachLashCoatsMany.
  ///
  /// In en, this message translates to:
  /// **'two or three coats, combing between them'**
  String get coachLashCoatsMany;

  /// No description provided for @coachStepContour.
  ///
  /// In en, this message translates to:
  /// **'Contour: apply the swatch color {amount} under the cheekbone, on the temples, along the jawline and on the sides of the nose, then blend.'**
  String coachStepContour(String amount);

  /// No description provided for @coachStepHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlighter: apply the swatch color {amount} on top of the cheekbone, the bridge of the nose, the cupid’s bow, the center of the forehead and the chin.'**
  String coachStepHighlight(String amount);

  /// No description provided for @coachManualDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get coachManualDone;

  /// No description provided for @coachSkipZone.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get coachSkipZone;

  /// No description provided for @coachSkipZoneHint.
  ///
  /// In en, this message translates to:
  /// **'Skip to the next step without checking this one'**
  String get coachSkipZoneHint;

  /// No description provided for @studioLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'The AI isn\'t connected yet: showing the preset closest to your request.'**
  String get studioLocalOnly;

  /// No description provided for @myAiLooksLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'The AI isn\'t connected yet: here\'s a similar look.'**
  String get myAiLooksLocalOnly;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email isn\'t valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password must have at least {min} characters.'**
  String authErrorWeakPassword(int min);

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'There\'s already an account with that email.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authErrorWrongCredentials;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @changeBtn.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeBtn;

  /// Título y enlace de la política de privacidad.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Título y enlace de los términos y condiciones.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get termsOfService;

  /// Enlace a las licencias de terceros.
  ///
  /// In en, this message translates to:
  /// **'Third-party licences'**
  String get thirdPartyLicenses;

  /// Banner mientras faltan datos del responsable o la revisión legal.
  ///
  /// In en, this message translates to:
  /// **'DRAFT — not for publication: operator details or legal review are missing.'**
  String get legalDraftBanner;

  /// No se pudo abrir el documento legal.
  ///
  /// In en, this message translates to:
  /// **'The document could not be opened.'**
  String get legalLoadError;

  /// Pantalla de privacidad y datos.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyCenterTitle;

  /// Resumen de dónde quedan los datos.
  ///
  /// In en, this message translates to:
  /// **'Your account and profile are stored only on this phone. The camera and the photos you choose are processed on the phone and are not uploaded.'**
  String get privacyCenterIntro;

  /// Sección con los datos de la cuenta.
  ///
  /// In en, this message translates to:
  /// **'Your data on this phone'**
  String get privacyYourData;

  /// Botón para copiar los datos de la cuenta.
  ///
  /// In en, this message translates to:
  /// **'Copy my data'**
  String get privacyCopyData;

  /// Aviso al copiar los datos.
  ///
  /// In en, this message translates to:
  /// **'Your data was copied to the clipboard.'**
  String get privacyDataCopied;

  /// Sección de derechos.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get privacyRightsTitle;

  /// Cómo ejercer los derechos; contact es el email del responsable o un marcador.
  ///
  /// In en, this message translates to:
  /// **'Here you can see and copy your data; correct it in Edit profile and delete it with Delete account. For other requests write to: {contact}'**
  String privacyRightsBody(String contact);

  /// Gestionar o cancelar el VIP.
  ///
  /// In en, this message translates to:
  /// **'Manage or cancel subscription'**
  String get manageSubscription;

  /// Pasos para cancelar en Google Play.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play > your profile > Payments & subscriptions > Subscriptions, choose this app and tap Cancel subscription.'**
  String get manageSubscriptionAndroid;

  /// Pasos para cancelar en el iPhone.
  ///
  /// In en, this message translates to:
  /// **'Open Settings > your name > Subscriptions, choose this app and tap Cancel Subscription.'**
  String get manageSubscriptionIos;

  /// Aviso: borrar la cuenta no cancela.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account or uninstalling the app does not cancel the subscription.'**
  String get manageSubscriptionNote;

  /// Título del enlace de la tienda.
  ///
  /// In en, this message translates to:
  /// **'Store link'**
  String get manageSubscriptionLink;

  /// Botón copiar enlace.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// Aviso al copiar un enlace.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get linkCopied;

  /// Casilla de aceptación en el registro.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the privacy policy and the terms and conditions.'**
  String get signupAcceptLegal;

  /// Error: falta aceptar.
  ///
  /// In en, this message translates to:
  /// **'To create an account you must accept the privacy policy and the terms.'**
  String get signupMustAccept;

  /// Error: no llega a la edad mínima configurada.
  ///
  /// In en, this message translates to:
  /// **'You must be at least {age} years old to create an account.'**
  String signupUnderMinimumAge(int age);

  /// Aviso: la cuenta es local.
  ///
  /// In en, this message translates to:
  /// **'Your account is stored only on this phone. Without a server there is no email password recovery.'**
  String get signupLocalNotice;

  /// Aviso bajo la foto de perfil.
  ///
  /// In en, this message translates to:
  /// **'Optional. Stored only on this phone, reduced and without location data.'**
  String get profilePhotoNotice;

  /// Etiqueta de accesibilidad del avatar editable.
  ///
  /// In en, this message translates to:
  /// **'Profile photo. Tap to change it.'**
  String get profilePhotoA11y;

  /// Botón quitar la foto de perfil.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// La cuenta se borró pero quedó algún archivo.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted, but the profile photo could not be removed. Uninstalling the app removes it.'**
  String get deleteAccountPartial;

  /// No se pudo borrar la cuenta.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Nothing was changed; please try again.'**
  String get deleteAccountError;

  /// Precio de un plan con renovación.
  ///
  /// In en, this message translates to:
  /// **'{price} every {period}'**
  String vipPricePerPeriod(String price, String period);

  /// Precio de un pago único.
  ///
  /// In en, this message translates to:
  /// **'{price}, one-time payment'**
  String vipOneTime(String price);

  /// Prueba gratuita informada por la tienda.
  ///
  /// In en, this message translates to:
  /// **'Free trial: {duration}'**
  String vipFreeTrial(String duration);

  /// Precio de introducción informado por la tienda.
  ///
  /// In en, this message translates to:
  /// **'Introductory price: {price} for {duration}'**
  String vipIntroOffer(String price, String duration);

  /// Aviso de renovación automática; store es Google Play o App Store.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically at the end of each period at the price shown until you cancel them in {store}. Payment is charged to your {store} account when you confirm the purchase. Cancel before the renewal to avoid being charged for the next period. Deleting your account or the app does not cancel the subscription.'**
  String vipAutoRenewNotice(String store);

  /// Duración en días.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{{count} days}}'**
  String vipPeriodDays(int count);

  /// Duración en semanas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{week} other{{count} weeks}}'**
  String vipPeriodWeeks(int count);

  /// Duración en meses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{month} other{{count} months}}'**
  String vipPeriodMonths(int count);

  /// Duración en años.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{year} other{{count} years}}'**
  String vipPeriodYears(int count);

  /// Título de la explicación antes del permiso de cámara.
  ///
  /// In en, this message translates to:
  /// **'Camera access'**
  String get cameraRationaleTitle;

  /// Para qué se usa la cámara (antes del diálogo del sistema).
  ///
  /// In en, this message translates to:
  /// **'The camera shows the virtual makeup and the makeup guide live. Images are processed on this phone: they are not recorded or sent.'**
  String get cameraRationaleBody;

  /// Seguir al diálogo del sistema.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cameraRationaleContinue;

  /// No pedir el permiso ahora.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get cameraRationaleNotNow;

  /// Sin permiso de cámara.
  ///
  /// In en, this message translates to:
  /// **'Without camera access the live makeup can\'t be shown. You can allow it whenever you want.'**
  String get cameraDeniedBody;

  /// Volver a pedir el permiso de cámara.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get cameraAllow;

  /// Abrir los ajustes de la app (permiso denegado para siempre).
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get cameraOpenSettings;

  /// Botón del ojo: mostrar la contraseña.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Botón del ojo: ocultar la contraseña.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Corazón de la tarjeta del catálogo, sin guardar.
  ///
  /// In en, this message translates to:
  /// **'Save look'**
  String get saveLookTooltip;

  /// Corazón de la tarjeta del catálogo, ya guardado.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveLookTooltip;

  /// Title of the day/night mode section in Account Settings.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeDark;

  /// No description provided for @appearanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose day or night mode, or follow the phone.'**
  String get appearanceDesc;

  /// No description provided for @coachTooVivid.
  ///
  /// In en, this message translates to:
  /// **'{zone}: the color is too intense.'**
  String coachTooVivid(String zone);

  /// No description provided for @coachTooMuted.
  ///
  /// In en, this message translates to:
  /// **'{zone}: the color looks dull.'**
  String coachTooMuted(String zone);

  /// No description provided for @coachTipLipsMore.
  ///
  /// In en, this message translates to:
  /// **'Add another thin coat and blot your lips with a tissue.'**
  String get coachTipLipsMore;

  /// No description provided for @coachTipLipsLess.
  ///
  /// In en, this message translates to:
  /// **'Press a tissue on your lips to remove the excess.'**
  String get coachTipLipsLess;

  /// No description provided for @coachTipLipsVivid.
  ///
  /// In en, this message translates to:
  /// **'Blot with a tissue and soften the edge with your fingertip.'**
  String get coachTipLipsVivid;

  /// No description provided for @coachTipLipsMuted.
  ///
  /// In en, this message translates to:
  /// **'Apply straight from the lipstick, without blending.'**
  String get coachTipLipsMuted;

  /// No description provided for @coachTipCheeksMore.
  ///
  /// In en, this message translates to:
  /// **'Load a little product on the brush and build it up slowly.'**
  String get coachTipCheeksMore;

  /// No description provided for @coachTipCheeksLess.
  ///
  /// In en, this message translates to:
  /// **'Blend with a clean brush in circles toward the temple.'**
  String get coachTipCheeksLess;

  /// No description provided for @coachTipCheeksVivid.
  ///
  /// In en, this message translates to:
  /// **'Go over it with a sponge and a little foundation to soften it.'**
  String get coachTipCheeksVivid;

  /// No description provided for @coachTipCheeksMuted.
  ///
  /// In en, this message translates to:
  /// **'Add another light pass of the same product.'**
  String get coachTipCheeksMuted;

  /// No description provided for @coachTipEyesMore.
  ///
  /// In en, this message translates to:
  /// **'Pick up more product and pat it on.'**
  String get coachTipEyesMore;

  /// No description provided for @coachTipEyesLess.
  ///
  /// In en, this message translates to:
  /// **'Blend the edge with a clean brush.'**
  String get coachTipEyesLess;

  /// No description provided for @coachTipEyesVivid.
  ///
  /// In en, this message translates to:
  /// **'Blend with a clean brush and a skin-tone shade on top.'**
  String get coachTipEyesVivid;

  /// No description provided for @coachTipEyesMuted.
  ///
  /// In en, this message translates to:
  /// **'Slightly dampen the brush so the color shows more.'**
  String get coachTipEyesMuted;

  /// No description provided for @coachTipLinerMissing.
  ///
  /// In en, this message translates to:
  /// **'Draw the line in short strokes, from the inside out.'**
  String get coachTipLinerMissing;

  /// No description provided for @coachTipLinerThin.
  ///
  /// In en, this message translates to:
  /// **'Go over it close to the lashes, in short strokes.'**
  String get coachTipLinerThin;

  /// No description provided for @coachTipLinerThick.
  ///
  /// In en, this message translates to:
  /// **'Clean up the top edge with a cotton swab.'**
  String get coachTipLinerThick;

  /// No description provided for @coachTipWingShort.
  ///
  /// In en, this message translates to:
  /// **'Extend the wing following the line of the lower lid.'**
  String get coachTipWingShort;

  /// No description provided for @coachTipWingLong.
  ///
  /// In en, this message translates to:
  /// **'Shorten the tip with a cotton swab and a little makeup remover.'**
  String get coachTipWingLong;

  /// No description provided for @coachTipBrowsMore.
  ///
  /// In en, this message translates to:
  /// **'Fill in with short strokes in the direction of the hair.'**
  String get coachTipBrowsMore;

  /// No description provided for @coachTipBrowsLess.
  ///
  /// In en, this message translates to:
  /// **'Brush through the brow to soften it.'**
  String get coachTipBrowsLess;

  /// No description provided for @coachTipBaseMore.
  ///
  /// In en, this message translates to:
  /// **'Add another thin layer with a damp sponge.'**
  String get coachTipBaseMore;

  /// No description provided for @coachTipBaseLess.
  ///
  /// In en, this message translates to:
  /// **'Press a clean damp sponge over it to remove the excess.'**
  String get coachTipBaseLess;

  /// No description provided for @coachTipTooDark.
  ///
  /// In en, this message translates to:
  /// **'Try a lighter shade, or apply less and blend.'**
  String get coachTipTooDark;

  /// No description provided for @coachTipTooLight.
  ///
  /// In en, this message translates to:
  /// **'Try a deeper shade, or build up the product slowly.'**
  String get coachTipTooLight;

  /// No description provided for @coachTipOtherTone.
  ///
  /// In en, this message translates to:
  /// **'Check that the product is the same shade as the look.'**
  String get coachTipOtherTone;

  /// No description provided for @coachSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get coachSummaryTitle;

  /// No description provided for @coachOutcomeRightAway.
  ///
  /// In en, this message translates to:
  /// **'right the first time'**
  String get coachOutcomeRightAway;

  /// No description provided for @coachOutcomeCorrected.
  ///
  /// In en, this message translates to:
  /// **'corrected'**
  String get coachOutcomeCorrected;

  /// No description provided for @coachOutcomeSkipped.
  ///
  /// In en, this message translates to:
  /// **'skipped without checking'**
  String get coachOutcomeSkipped;

  /// No description provided for @coachOutcomeManual.
  ///
  /// In en, this message translates to:
  /// **'done by hand'**
  String get coachOutcomeManual;

  /// No description provided for @coachOutcomePending.
  ///
  /// In en, this message translates to:
  /// **'pending'**
  String get coachOutcomePending;

  /// No description provided for @coachBackToLook.
  ///
  /// In en, this message translates to:
  /// **'Back to the look'**
  String get coachBackToLook;

  /// No description provided for @coachHeavierLeft.
  ///
  /// In en, this message translates to:
  /// **'{zone}: heavier on the left side.'**
  String coachHeavierLeft(String zone);

  /// No description provided for @coachHeavierRight.
  ///
  /// In en, this message translates to:
  /// **'{zone}: heavier on the right side.'**
  String coachHeavierRight(String zone);

  /// No description provided for @coachTipUneven.
  ///
  /// In en, this message translates to:
  /// **'Blend that side or add a little to the other until they match.'**
  String get coachTipUneven;

  /// No description provided for @coachZoneShadowLowerLid.
  ///
  /// In en, this message translates to:
  /// **'Lower lid'**
  String get coachZoneShadowLowerLid;

  /// No description provided for @studioLayerConcealer.
  ///
  /// In en, this message translates to:
  /// **'Concealer'**
  String get studioLayerConcealer;

  /// No description provided for @studioLayerLipGradient.
  ///
  /// In en, this message translates to:
  /// **'Lip gradient'**
  String get studioLayerLipGradient;

  /// No description provided for @studioSparkleColor.
  ///
  /// In en, this message translates to:
  /// **'Sparkles: {layer}'**
  String studioSparkleColor(String layer);

  /// No description provided for @studioSparkleWhite.
  ///
  /// In en, this message translates to:
  /// **'White sparkles'**
  String get studioSparkleWhite;

  /// No description provided for @studioEffectGlitter.
  ///
  /// In en, this message translates to:
  /// **'Glitter'**
  String get studioEffectGlitter;

  /// No description provided for @ageScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Age check'**
  String get ageScanTitle;

  /// No description provided for @ageScanConsentBody.
  ///
  /// In en, this message translates to:
  /// **'This app is for adults (18+) only. To check, the camera estimates your age for a few seconds. This is biometric data: it is processed only on this phone, neither the image nor the result is stored, and nothing leaves the phone. Only the yes/no answer is used to create your account. While you use the camera, the same check repeats every few seconds.'**
  String get ageScanConsentBody;

  /// No description provided for @ageScanAccept.
  ///
  /// In en, this message translates to:
  /// **'I agree, start'**
  String get ageScanAccept;

  /// No description provided for @ageScanCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get ageScanCancel;

  /// No description provided for @ageScanLook.
  ///
  /// In en, this message translates to:
  /// **'Look at the camera in good light with your face uncovered.'**
  String get ageScanLook;

  /// No description provided for @ageScanProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading… {done} of {total}'**
  String ageScanProgress(int done, int total);

  /// No description provided for @ageScanTimedOut.
  ///
  /// In en, this message translates to:
  /// **'We could not see your face clearly. Try more light and face the camera.'**
  String get ageScanTimedOut;

  /// No description provided for @ageScanRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get ageScanRetry;

  /// No description provided for @ageScanDeclined.
  ///
  /// In en, this message translates to:
  /// **'The account cannot be created without the age check.'**
  String get ageScanDeclined;

  /// No description provided for @ageScanMinor.
  ///
  /// In en, this message translates to:
  /// **'We cannot create the account: the age check suggests you may be under 18. The estimate can be wrong, but for now there is no other way to verify age.'**
  String get ageScanMinor;

  /// No description provided for @ageBlockedLive.
  ///
  /// In en, this message translates to:
  /// **'The camera was closed: the age check suggests you may be under 18. This app is for adults only.'**
  String get ageBlockedLive;

  /// No description provided for @ageBlockedBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get ageBlockedBack;

  /// No description provided for @privacyAgeCheck.
  ///
  /// In en, this message translates to:
  /// **'Age check: with your consent, the camera estimates on the phone whether you may be under 18. Neither the image nor the result is stored, so it does not appear among your data.'**
  String get privacyAgeCheck;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get appLockTitle;

  /// No description provided for @appLockMessage.
  ///
  /// In en, this message translates to:
  /// **'Unlock with your phone\'s fingerprint, face, pattern or PIN to continue.'**
  String get appLockMessage;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to open the app'**
  String get appLockReason;

  /// No description provided for @appLockCameraReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to open the camera'**
  String get appLockCameraReason;

  /// No description provided for @appLockCameraLocked.
  ///
  /// In en, this message translates to:
  /// **'The camera is locked. Unlock with your phone\'s screen lock to use it.'**
  String get appLockCameraLocked;

  /// No description provided for @appLockNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Your phone has no screen lock: set one up to protect the app.'**
  String get appLockNotConfigured;

  /// No description provided for @appLockSetting.
  ///
  /// In en, this message translates to:
  /// **'Lock with the phone\'s screen lock'**
  String get appLockSetting;

  /// No description provided for @appLockSettingDesc.
  ///
  /// In en, this message translates to:
  /// **'Asks for your fingerprint, face, pattern or PIN when you open the app, when you come back after 30 seconds and when you open the camera. The app never sees that data: the phone only answers yes or no.'**
  String get appLockSettingDesc;

  /// No description provided for @appLockDisableReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to turn off the lock'**
  String get appLockDisableReason;

  /// No description provided for @myAiLooksWeeklyLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left this week'**
  String myAiLooksWeeklyLeft(int left, int total);

  /// No description provided for @myAiLooksUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No limit (admin)'**
  String get myAiLooksUnlimited;

  /// No description provided for @myAiLooksNeedVip.
  ///
  /// In en, this message translates to:
  /// **'Creating looks with AI is part of VIP.'**
  String get myAiLooksNeedVip;

  /// No description provided for @aiBecomeVip.
  ///
  /// In en, this message translates to:
  /// **'Become VIP'**
  String get aiBecomeVip;

  /// No description provided for @aiContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get aiContinue;

  /// No description provided for @coachAskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI'**
  String get coachAskTooltip;

  /// No description provided for @coachAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the guide'**
  String get coachAskTitle;

  /// No description provided for @coachAskIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about this look. The AI (Claude) gets your question and what the guide measured, never the camera image.'**
  String get coachAskIntro;

  /// No description provided for @coachAskHint.
  ///
  /// In en, this message translates to:
  /// **'Type your question'**
  String get coachAskHint;

  /// No description provided for @coachAskSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get coachAskSend;

  /// No description provided for @coachAskListen.
  ///
  /// In en, this message translates to:
  /// **'Ask by voice'**
  String get coachAskListen;

  /// No description provided for @coachAskStopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get coachAskStopListening;

  /// No description provided for @coachAskListening.
  ///
  /// In en, this message translates to:
  /// **'I\'m listening…'**
  String get coachAskListening;

  /// No description provided for @coachAskThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get coachAskThinking;

  /// No description provided for @coachAskYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get coachAskYou;

  /// No description provided for @coachAskAi.
  ///
  /// In en, this message translates to:
  /// **'AI guide'**
  String get coachAskAi;

  /// No description provided for @coachAskLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left today'**
  String coachAskLeft(int count);

  /// No description provided for @coachAskQuota.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s questions. The guide keeps giving its tips.'**
  String get coachAskQuota;

  /// No description provided for @coachAskNeedVip.
  ///
  /// In en, this message translates to:
  /// **'Asking the AI is part of VIP.'**
  String get coachAskNeedVip;

  /// No description provided for @coachAskOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to the AI. The guide keeps giving its tips.'**
  String get coachAskOffline;

  /// No description provided for @coachAskUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI isn\'t available right now. Try again in a while.'**
  String get coachAskUnavailable;

  /// No description provided for @coachAskRefused.
  ///
  /// In en, this message translates to:
  /// **'The AI couldn\'t answer that. Try asking another way.'**
  String get coachAskRefused;

  /// No description provided for @coachAskError.
  ///
  /// In en, this message translates to:
  /// **'The question couldn\'t be sent.'**
  String get coachAskError;

  /// No description provided for @coachMicPermission.
  ///
  /// In en, this message translates to:
  /// **'Asking by voice needs the microphone permission. What you say is turned into text by the phone\'s speech recognition and only the text is sent; the app doesn\'t record audio.'**
  String get coachMicPermission;

  /// No description provided for @coachMicDenied.
  ///
  /// In en, this message translates to:
  /// **'No microphone permission: type your question.'**
  String get coachMicDenied;

  /// No description provided for @coachMicNoMatch.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t catch that. Try again.'**
  String get coachMicNoMatch;

  /// No description provided for @coachMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition isn\'t available on this phone: type your question.'**
  String get coachMicUnavailable;

  /// No description provided for @coachMicNetwork.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition needs a connection.'**
  String get coachMicNetwork;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
