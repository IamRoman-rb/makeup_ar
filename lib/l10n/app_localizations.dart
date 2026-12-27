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

  /// No description provided for @categoryDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get categoryDay;

  /// No description provided for @categoryNight.
  ///
  /// In en, this message translates to:
  /// **'Party night'**
  String get categoryNight;

  /// No description provided for @categoryCocktail.
  ///
  /// In en, this message translates to:
  /// **'Cocktail'**
  String get categoryCocktail;

  /// No description provided for @categoryGothic.
  ///
  /// In en, this message translates to:
  /// **'Gothic'**
  String get categoryGothic;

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

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we\'ll send you a code to create a new password. You can also do it on the Glamur website.'**
  String get forgotPasswordIntro;

  /// No description provided for @forgotPasswordSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send me the code'**
  String get forgotPasswordSendCode;

  /// No description provided for @forgotPasswordCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, we sent a 6-digit code. Check your spam folder too.'**
  String forgotPasswordCodeSent(String email);

  /// No description provided for @forgotPasswordCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get forgotPasswordCode;

  /// No description provided for @forgotPasswordNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get forgotPasswordNewPassword;

  /// No description provided for @forgotPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Repeat the new password'**
  String get forgotPasswordConfirm;

  /// No description provided for @forgotPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get forgotPasswordMismatch;

  /// No description provided for @forgotPasswordChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get forgotPasswordChange;

  /// No description provided for @forgotPasswordResend.
  ///
  /// In en, this message translates to:
  /// **'Send me another code'**
  String get forgotPasswordResend;

  /// No description provided for @forgotPasswordResent.
  ///
  /// In en, this message translates to:
  /// **'If more than a minute has passed, we sent a new code (the previous one stops working).'**
  String get forgotPasswordResent;

  /// No description provided for @forgotPasswordOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get forgotPasswordOtherEmail;

  /// No description provided for @forgotPasswordInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Ask for a new one.'**
  String get forgotPasswordInvalidCode;

  /// No description provided for @forgotPasswordMalformedCode.
  ///
  /// In en, this message translates to:
  /// **'The code has 6 digits.'**
  String get forgotPasswordMalformedCode;

  /// No description provided for @forgotPasswordUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset isn\'t available right now. Try again later or contact support.'**
  String get forgotPasswordUnavailable;

  /// No description provided for @forgotPasswordNoServer.
  ///
  /// In en, this message translates to:
  /// **'Accounts in this version live only on the phone: there is no server that can send you the code.'**
  String get forgotPasswordNoServer;

  /// No description provided for @forgotPasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Done: your password changed. We signed you out on other devices.'**
  String get forgotPasswordDone;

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
  /// **'Join GLAMUR for a curated cosmetic experience.'**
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
  /// **'This deletes from this phone your account, profile, photo, saved looks and My looks. It cannot be undone. If you have VIP, it is lost with the account.'**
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

  /// Mirror: neither the engine nor the fallback camera could open the camera (e.g. iOS simulator).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this device\'s camera.'**
  String get cameraNotAvailable;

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

  /// Botón de diálogo.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get studioCancel;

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

  /// No description provided for @catalogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the looks: {details}'**
  String catalogLoadError(String details);

  /// No description provided for @stepsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no steps for this look yet.'**
  String get stepsEmpty;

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

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email isn\'t valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password must have at least {min} characters, with letters and numbers.'**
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

  /// No description provided for @authErrorMissingBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Your date of birth is missing.'**
  String get authErrorMissingBirthDate;

  /// No description provided for @authErrorMigrationRequired.
  ///
  /// In en, this message translates to:
  /// **'Your account needs to move to our server so you can keep using it.'**
  String get authErrorMigrationRequired;

  /// No description provided for @authErrorTooYoung.
  ///
  /// In en, this message translates to:
  /// **'You don\'t meet the minimum age to create an account.'**
  String get authErrorTooYoung;

  /// No description provided for @authErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get authErrorOffline;

  /// No description provided for @authErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t respond. Try again in a while.'**
  String get authErrorUnavailable;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Log in again.'**
  String get authErrorSessionExpired;

  /// No description provided for @authSessionReset.
  ///
  /// In en, this message translates to:
  /// **'We updated accounts: please log in again.'**
  String get authSessionReset;

  /// No description provided for @migrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update your account'**
  String get migrateTitle;

  /// No description provided for @migrateBody.
  ///
  /// In en, this message translates to:
  /// **'Accounts now live on our server, so you can use them on another phone. Your saved looks stay on this phone.'**
  String get migrateBody;

  /// No description provided for @migrateNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password ({min} or more characters, with letters and numbers)'**
  String migrateNewPassword(int min);

  /// No description provided for @migrateSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update and log in'**
  String get migrateSubmit;

  /// No description provided for @deleteAccountServerDesc.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and profile from our server and, from this phone, your photo, saved looks and My looks. It cannot be undone.'**
  String get deleteAccountServerDesc;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'To confirm, enter your password.'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password. Nothing was deleted.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection: nothing was deleted. Try again.'**
  String get deleteAccountOffline;

  /// No description provided for @completeIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your details'**
  String get completeIdentityTitle;

  /// No description provided for @completeIdentityBody.
  ///
  /// In en, this message translates to:
  /// **'To keep using the app we need your date of birth: we use it to check the minimum age.'**
  String get completeIdentityBody;

  /// No description provided for @completeIdentitySave.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get completeIdentitySave;

  /// No description provided for @completeIdentitySignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get completeIdentitySignOut;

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

  /// No description provided for @policyUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'We updated the terms and the privacy policy'**
  String get policyUpdateTitle;

  /// No description provided for @policyUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'To keep using Glamur, read the changes and accept version {version}. We record which version you accepted and when.'**
  String policyUpdateBody(String version);

  /// No description provided for @policyUpdateAccept.
  ///
  /// In en, this message translates to:
  /// **'I\'ve read and accept'**
  String get policyUpdateAccept;

  /// No description provided for @policyUpdateError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t save your acceptance. Check your connection and try again.'**
  String get policyUpdateError;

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

  /// No description provided for @privacyAgeCheck.
  ///
  /// In en, this message translates to:
  /// **'Age check: with your consent, the camera estimates on the phone whether you may be under 18. Neither the image nor the result is stored, so it does not appear among your data.'**
  String get privacyAgeCheck;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get appLockTitle;

  /// No description provided for @appLockMessage.
  ///
  /// In en, this message translates to:
  /// **'To keep your account safe, Glamur asks for your phone\'s face, fingerprint or passcode each time you come in. You can turn this off in Profile → Account Settings.'**
  String get appLockMessage;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get appLockUnlock;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to open the app'**
  String get appLockReason;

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
  /// **'Asks for your fingerprint, face, pattern or PIN when you open the app and when you come back after 30 seconds. The app never sees that data: the phone only answers yes or no.'**
  String get appLockSettingDesc;

  /// No description provided for @appLockDisableReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to turn off the lock'**
  String get appLockDisableReason;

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

  /// Profile: VIP expiry date (informational only; VIP is not sold in the app).
  ///
  /// In en, this message translates to:
  /// **'VIP active until {date}'**
  String vipActiveUntil(String date);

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

  /// Look del catálogo que pide VIP. Solo informa: sin links ni precios (anti-steering).
  ///
  /// In en, this message translates to:
  /// **'This look is part of VIP.'**
  String get lookVipOnly;

  /// No description provided for @lookVipBadge.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get lookVipBadge;

  /// No description provided for @signupAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms and conditions.'**
  String get signupAcceptTerms;

  /// No description provided for @signupAcceptPrivacy.
  ///
  /// In en, this message translates to:
  /// **'I accept the privacy policy.'**
  String get signupAcceptPrivacy;

  /// No description provided for @skinToneOptionalNotice.
  ///
  /// In en, this message translates to:
  /// **'Optional. It\'s stored only on this phone and never sent to our server. Tap it again to clear it.'**
  String get skinToneOptionalNotice;

  /// No description provided for @skinToneUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get skinToneUnset;

  /// Aviso al borrar una cuenta con VIP vigente. Sin enlace a la web (políticas de las tiendas).
  ///
  /// In en, this message translates to:
  /// **'You have VIP until {date}. If you delete the account, VIP stops working. If it renews automatically, cancel it where you bought it so you\'re not charged again. Deleting the account doesn\'t affect your right to withdraw.'**
  String deleteAccountVipWarning(String date);

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before using Guide me'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Guide me answers with the Claude AI, by Anthropic, PBC, which is in the United States. Argentina\'s data protection authority (AAIP) doesn\'t consider the United States to have an adequate level of protection.\n\nWhen you ask, we send Anthropic the text of your question, the look\'s name and steps and what the guide measured (for example, \"lips need more color\"). We never send images, your email, your name or your skin tone. Anthropic uses them only to answer us, not to train its models.\n\nIt\'s optional: if you don\'t accept, the app works the same, without Guide me. You can withdraw it anytime in Profile > Privacy and data.'**
  String get aiConsentBody;

  /// No description provided for @aiConsentCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I agree that my questions to Guide me are sent to Anthropic, in the United States.'**
  String get aiConsentCheckbox;

  /// No description provided for @aiConsentAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get aiConsentAccept;

  /// No description provided for @aiConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get aiConsentDecline;

  /// No description provided for @aiConsentError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check your consent. Check your connection and try again.'**
  String get aiConsentError;

  /// No description provided for @aiConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'To use Guide me you need to agree that your questions are sent to Anthropic. Close and open the question again.'**
  String get aiConsentRequired;

  /// No description provided for @privacyAiConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Guide me: send my questions to Anthropic (US)'**
  String get privacyAiConsentLabel;

  /// No description provided for @privacyAiConsentDesc.
  ///
  /// In en, this message translates to:
  /// **'If you turn it off, we stop sending your questions and Guide me is turned off.'**
  String get privacyAiConsentDesc;

  /// No description provided for @privacyAiConsentWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Done: you withdrew your consent. We no longer send your questions to Anthropic.'**
  String get privacyAiConsentWithdrawn;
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
