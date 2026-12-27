// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AR Makeup App';

  @override
  String get discoverLooks => 'Discover Looks';

  @override
  String get searchHint => 'Search for filters or brands...';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryLips => 'Lips';

  @override
  String get categoryEyes => 'Eyes';

  @override
  String get categoryComplexion => 'Complexion';

  @override
  String get categoryDay => 'Day';

  @override
  String get categoryNight => 'Party night';

  @override
  String get categoryCocktail => 'Cocktail';

  @override
  String get categoryGothic => 'Gothic';

  @override
  String noLooksFound(Object category) {
    return 'No looks found in $category category.';
  }

  @override
  String noResultsFor(Object category, Object query) {
    return 'No results for \"$query\" in $category.';
  }

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Please enter your details to sign in.';

  @override
  String get emailOrUser => 'Email or Username';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordIntro =>
      'Enter your account email and we\'ll send you a code to create a new password. You can also do it on the Glamur website.';

  @override
  String get forgotPasswordSendCode => 'Send me the code';

  @override
  String forgotPasswordCodeSent(String email) {
    return 'If $email has an account, we sent a 6-digit code. Check your spam folder too.';
  }

  @override
  String get forgotPasswordCode => '6-digit code';

  @override
  String get forgotPasswordNewPassword => 'New password';

  @override
  String get forgotPasswordConfirm => 'Repeat the new password';

  @override
  String get forgotPasswordMismatch => 'The passwords don\'t match.';

  @override
  String get forgotPasswordChange => 'Change password';

  @override
  String get forgotPasswordResend => 'Send me another code';

  @override
  String get forgotPasswordResent =>
      'If more than a minute has passed, we sent a new code (the previous one stops working).';

  @override
  String get forgotPasswordOtherEmail => 'Use another email';

  @override
  String get forgotPasswordInvalidCode =>
      'The code is wrong or has expired. Ask for a new one.';

  @override
  String get forgotPasswordMalformedCode => 'The code has 6 digits.';

  @override
  String get forgotPasswordUnavailable =>
      'Password reset isn\'t available right now. Try again later or contact support.';

  @override
  String get forgotPasswordNoServer =>
      'Accounts in this version live only on the phone: there is no server that can send you the code.';

  @override
  String get forgotPasswordDone =>
      'Done: your password changed. We signed you out on other devices.';

  @override
  String get logIn => 'LOG IN';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createProfile => 'Create Your Profile';

  @override
  String get joinSubtitle => 'Join GLAMUR for a curated cosmetic experience.';

  @override
  String get fullName => 'Full Name';

  @override
  String get email => 'Email Address';

  @override
  String get dob => 'Date of Birth';

  @override
  String get skinType => 'Skin Type';

  @override
  String get skinTone => 'Skin Tone';

  @override
  String get personalTastes => 'Personal Tastes';

  @override
  String get createAccount => 'Create Account';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get updateProfile => 'Update Profile';

  @override
  String get skinTypeLabel => 'SKIN TYPE';

  @override
  String get toneLabel => 'TONE';

  @override
  String get savedLooks => 'Saved\nLooks';

  @override
  String get tutorials => 'Tutorials';

  @override
  String get favorites => 'Favorites';

  @override
  String get mySavedLooks => 'My Saved Looks';

  @override
  String get viewAll => 'View All >';

  @override
  String get settings => 'Settings';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get appLanguage => 'App Language';

  @override
  String get logOut => 'Log Out';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changePasswordDesc =>
      'Enter your current password and choose a new one.';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountDesc =>
      'This deletes from this phone your account, profile, photo, saved looks and My looks. It cannot be undone. If you have VIP, it is lost with the account.';

  @override
  String get deleteMyAccountBtn => 'Delete My Account';

  @override
  String get selectLanguageTitle => 'Language / Idioma';

  @override
  String get selectLanguageDesc =>
      'Select your preferred language for the application.';

  @override
  String get saved => 'Saved';

  @override
  String get save => 'Save';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get effectOn => 'Effect On';

  @override
  String get effectOff => 'Effect Off';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get errorSaving => 'Error saving:';

  @override
  String get loginFirst => 'Please log in first.';

  @override
  String get noSavedLooks =>
      'You haven\'t saved any looks yet.\nExplore the catalog to find your favorites!';

  @override
  String get unknownLook => 'Unknown Look';

  @override
  String get explore => 'Explore';

  @override
  String get profile => 'Profile';

  @override
  String get mirror => 'Mirror';

  @override
  String get viewTutorial => 'View tutorial';

  @override
  String get testFilterNone => 'No filter';

  @override
  String get testFilterIntensity => 'Intensity';

  @override
  String get testFilterNote =>
      'New engine (beta): each look is applied in full with face tracking. The first time it takes a few seconds to load.';

  @override
  String get testFilterShowPoints => 'Show points';

  @override
  String get testFilterZoneAll => 'All';

  @override
  String get testFilterZoneLips => 'Lips';

  @override
  String get testFilterZoneEyes => 'Eyes';

  @override
  String get testFilterZoneCheeks => 'Cheeks';

  @override
  String get testFilterZoneSkin => 'Skin';

  @override
  String get testFilterUnavailable =>
      'Live makeup isn\'t available on this device. Showing the regular mirror.';

  @override
  String get cameraNotAvailable => 'Couldn\'t open this device\'s camera.';

  @override
  String get testFilterScreenCaptured =>
      'For privacy, the camera is hidden while the screen is being recorded or mirrored.';

  @override
  String get testFilterCompare => 'Hold to compare';

  @override
  String get testFilterFinishMatte => 'Matte';

  @override
  String get testFilterFinishSatin => 'Satin';

  @override
  String get testFilterFinishGloss => 'Gloss';

  @override
  String get testFilterFinishShimmer => 'Shimmer';

  @override
  String get fillRequiredFields => 'Please fill all required fields';

  @override
  String get registrationError => 'Registration error';

  @override
  String get stepByStepTitle => 'Step-by-Step Guide';

  @override
  String get stepLabel => 'STEP';

  @override
  String get backBtn => 'Back';

  @override
  String get finishBtn => 'Finish';

  @override
  String get nextStepBtn => 'Next Step';

  @override
  String get tutStep1Title => 'Luminous Foundation';

  @override
  String get tutStep1Desc =>
      'Apply a few drops of foundation to the center of your face. Blend outwards using a brush or damp sponge for a natural, radiant, and even finish.';

  @override
  String get tutStep2Title => 'Velvet Liquid Blush';

  @override
  String get tutStep2Desc =>
      'Place three small dots of liquid blush on your high cheekbones. Blend quickly with light taps towards your temples for a spectacular lifting effect.';

  @override
  String get tutStep3Title => 'Gold Highlighter';

  @override
  String get tutStep3Desc =>
      'Gently apply the highlighter to the high points of your face: tops of your cheekbones, bridge of your nose, and cupid\'s bow for a dazzling glow.';

  @override
  String get tryOnAr => 'Try on in AR';

  @override
  String get studioCancel => 'Cancel';

  @override
  String loginError(String details) {
    return 'Couldn\'t sign in: $details';
  }

  @override
  String errorWithDetails(String details) {
    return 'Error: $details';
  }

  @override
  String catalogLoadError(String details) {
    return 'Couldn\'t load the looks: $details';
  }

  @override
  String get stepsEmpty => 'There are no steps for this look yet.';

  @override
  String profileLoadError(String details) {
    return 'Couldn\'t load your profile: $details';
  }

  @override
  String get profileNoData => 'We couldn\'t find your profile data.';

  @override
  String profilePreferences(String list) {
    return 'Preferences: $list';
  }

  @override
  String get profileDefaultBio => 'Exploring elegant, minimalist aesthetics.';

  @override
  String get skinTypeCombined => 'Combination';

  @override
  String get skinTypeOily => 'Oily';

  @override
  String get skinTypeDry => 'Dry';

  @override
  String get skinTypeSensitive => 'Sensitive';

  @override
  String get skinToneLight => 'Light';

  @override
  String get skinToneMedium => 'Medium';

  @override
  String get skinToneTan => 'Tan';

  @override
  String get skinToneDeep => 'Deep';

  @override
  String get prefNatural => 'Natural';

  @override
  String get prefGlamour => 'Glamour';

  @override
  String get prefMinimalist => 'Minimalist';

  @override
  String get prefBold => 'Bold';

  @override
  String get prefSkincare => 'Skincare focus';

  @override
  String get signupPhotoFailed =>
      'Your account was created, but we couldn\'t save the photo. You can add it later from your profile.';

  @override
  String get startupError => 'Couldn\'t start the app. Check your connection.';

  @override
  String get commonRetry => 'Retry';

  @override
  String get coachGuideMe => 'Guide me';

  @override
  String get coachTitle => 'Makeup guide';

  @override
  String get coachIntroTitle => 'Before you start';

  @override
  String get coachIntroBody =>
      'For better accuracy, start with a clean face and take a reference. Everything is measured on your phone: no image is saved or uploaded.';

  @override
  String get coachTakeReference => 'Take reference';

  @override
  String get coachSkip => 'Skip';

  @override
  String get coachTakingReference => 'Hold still and look at the camera…';

  @override
  String get coachReferenceFailed =>
      'Couldn’t take the reference. Continuing without it.';

  @override
  String get coachHoldTarget => 'Hold to see the look';

  @override
  String get coachMute => 'Mute';

  @override
  String get coachUnmute => 'Turn voice on';

  @override
  String get coachVoiceUnavailable =>
      'Your phone has no voice for this language: tips stay on screen.';

  @override
  String get coachNoZones => 'This look has no areas the guide can check.';

  @override
  String get coachStarting => 'Look at the camera to start.';

  @override
  String get coachDone => 'Done! Your makeup matches the look.';

  @override
  String get coachLookAtCamera => 'Face the camera.';

  @override
  String get coachComeCloser => 'Move a bit closer to the camera.';

  @override
  String get coachMoreLight =>
      'Not enough light: find even light on your face.';

  @override
  String coachVerdictOk(String zone) {
    return '$zone: looks good!';
  }

  @override
  String coachTooLittle(String zone) {
    return '$zone: needs more color, add a bit more.';
  }

  @override
  String coachTooMuch(String zone) {
    return '$zone: too much, blend or remove a little.';
  }

  @override
  String coachTooDark(String zone) {
    return '$zone: darker than the look.';
  }

  @override
  String coachTooLight(String zone) {
    return '$zone: lighter than the look.';
  }

  @override
  String coachOtherTone(String zone) {
    return '$zone: the shade doesn’t match the look.';
  }

  @override
  String coachNotVisible(String zone) {
    return '$zone: can’t see it well, turn a bit toward the camera.';
  }

  @override
  String get coachLinerMissing =>
      'Eyeliner: missing, trace along your lash line.';

  @override
  String get coachLinerThin => 'Eyeliner: too thin, make it a bit thicker.';

  @override
  String get coachLinerThick => 'Eyeliner: too thick, make it thinner.';

  @override
  String get coachWingShort =>
      'Eyeliner: the wing is short, extend it outward.';

  @override
  String get coachWingLong => 'Eyeliner: the wing is long, shorten it.';

  @override
  String get coachLinerTooFar =>
      'Move closer to the camera to check your eyeliner.';

  @override
  String get coachStepsTitle => 'Look steps';

  @override
  String get coachStepsIntro =>
      'The camera couldn’t be opened to check you. Follow the steps in order and tap “Done” after each one.';

  @override
  String coachStepColor(String zone, String amount) {
    return '$zone: apply the swatch color $amount.';
  }

  @override
  String get coachAmountLight => 'in a light layer';

  @override
  String get coachAmountMedium => 'in a medium amount';

  @override
  String get coachAmountStrong => 'with full coverage';

  @override
  String coachStepLiner(String width) {
    return 'Eyeliner: trace the lash line with a $width line.';
  }

  @override
  String coachStepLinerWing(String width) {
    return 'Eyeliner: trace the lash line with a $width line and finish with a wing outward.';
  }

  @override
  String get coachLinerWidthThin => 'thin';

  @override
  String get coachLinerWidthMedium => 'medium';

  @override
  String get coachLinerWidthThick => 'thick';

  @override
  String coachStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get coachStepNext => 'Done, next';

  @override
  String get coachStepBack => 'Back';

  @override
  String get coachStepsFinished => 'You finished all the steps of the look!';

  @override
  String get coachStepsRestart => 'Start over';

  @override
  String get coachZoneLips => 'Lips';

  @override
  String get coachZoneLipLiner => 'Lip liner';

  @override
  String get coachZoneCheeks => 'Blush';

  @override
  String get coachZoneEyeLiner => 'Eyeliner';

  @override
  String get coachZoneShadowLid => 'Lid shadow';

  @override
  String get coachZoneShadowCrease => 'Crease shadow';

  @override
  String get coachZoneShadowOuterV => 'Outer V shadow';

  @override
  String get coachZoneShadowInnerCorner => 'Inner corner';

  @override
  String get coachZoneShadowBrowBone => 'Brow bone';

  @override
  String get coachZonePrimer => 'Primer';

  @override
  String get coachZoneFoundation => 'Foundation';

  @override
  String get coachZoneConcealer => 'Concealer';

  @override
  String get coachZoneBrows => 'Brows';

  @override
  String get coachZoneLashes => 'Mascara';

  @override
  String get coachZoneContour => 'Contour';

  @override
  String get coachZoneHighlight => 'Highlighter';

  @override
  String get coachZoneSetting => 'Setting';

  @override
  String get coachStepPrimer =>
      'Primer: on clean, moisturized skin, apply a thin layer of primer all over the face.';

  @override
  String get coachStepConcealer =>
      'Concealer: cover dark circles and blemishes with a shade equal to or slightly lighter than your foundation, and blend the edges.';

  @override
  String get coachStepSetting =>
      'Setting: apply translucent powder on the T-zone or mist setting spray about 20 cm from your face.';

  @override
  String coachStepBrows(String amount) {
    return 'Brows: fill in the gaps with the swatch color $amount, using short strokes in the direction of the hairs, then brush them.';
  }

  @override
  String coachStepLashes(String coats) {
    return 'Mascara: $coats, from the roots to the tips.';
  }

  @override
  String get coachLashCoatsOne => 'one coat';

  @override
  String get coachLashCoatsTwo => 'two coats';

  @override
  String get coachLashCoatsMany => 'two or three coats, combing between them';

  @override
  String coachStepContour(String amount) {
    return 'Contour: apply the swatch color $amount under the cheekbone, on the temples, along the jawline and on the sides of the nose, then blend.';
  }

  @override
  String coachStepHighlight(String amount) {
    return 'Highlighter: apply the swatch color $amount on top of the cheekbone, the bridge of the nose, the cupid’s bow, the center of the forehead and the chin.';
  }

  @override
  String get coachManualDone => 'Done';

  @override
  String get coachSkipZone => 'Skip';

  @override
  String get coachSkipZoneHint =>
      'Skip to the next step without checking this one';

  @override
  String get authErrorInvalidEmail => 'That email isn\'t valid.';

  @override
  String authErrorWeakPassword(int min) {
    return 'The password must have at least $min characters, with letters and numbers.';
  }

  @override
  String get authErrorEmailInUse =>
      'There\'s already an account with that email.';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrorMissingBirthDate => 'Your date of birth is missing.';

  @override
  String get authErrorMigrationRequired =>
      'Your account needs to move to our server so you can keep using it.';

  @override
  String get authErrorTooYoung =>
      'You don\'t meet the minimum age to create an account.';

  @override
  String get authErrorOffline =>
      'No connection. Check your internet and try again.';

  @override
  String get authErrorUnavailable =>
      'The server didn\'t respond. Try again in a while.';

  @override
  String get authErrorRateLimited => 'Too many attempts. Wait a few minutes.';

  @override
  String get authErrorSessionExpired => 'Your session expired. Log in again.';

  @override
  String get authSessionReset => 'We updated accounts: please log in again.';

  @override
  String get migrateTitle => 'Update your account';

  @override
  String get migrateBody =>
      'Accounts now live on our server, so you can use them on another phone. Your saved looks stay on this phone.';

  @override
  String migrateNewPassword(int min) {
    return 'New password ($min or more characters, with letters and numbers)';
  }

  @override
  String get migrateSubmit => 'Update and log in';

  @override
  String get deleteAccountServerDesc =>
      'This deletes your account and profile from our server and, from this phone, your photo, saved looks and My looks. It cannot be undone.';

  @override
  String get deleteAccountPasswordHint => 'To confirm, enter your password.';

  @override
  String get deleteAccountWrongPassword =>
      'Wrong password. Nothing was deleted.';

  @override
  String get deleteAccountOffline =>
      'No connection: nothing was deleted. Try again.';

  @override
  String get completeIdentityTitle => 'Complete your details';

  @override
  String get completeIdentityBody =>
      'To keep using the app we need your date of birth: we use it to check the minimum age.';

  @override
  String get completeIdentitySave => 'Save and continue';

  @override
  String get completeIdentitySignOut => 'Sign out';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get changeBtn => 'Change';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfService => 'Terms and conditions';

  @override
  String get policyUpdateTitle => 'We updated the terms and the privacy policy';

  @override
  String policyUpdateBody(String version) {
    return 'To keep using Glamur, read the changes and accept version $version. We record which version you accepted and when.';
  }

  @override
  String get policyUpdateAccept => 'I\'ve read and accept';

  @override
  String get policyUpdateError =>
      'We couldn\'t save your acceptance. Check your connection and try again.';

  @override
  String get thirdPartyLicenses => 'Third-party licences';

  @override
  String get legalDraftBanner =>
      'DRAFT — not for publication: operator details or legal review are missing.';

  @override
  String get legalLoadError => 'The document could not be opened.';

  @override
  String get privacyCenterTitle => 'Privacy and data';

  @override
  String get privacyCenterIntro =>
      'Your account and profile are stored only on this phone. The camera and the photos you choose are processed on the phone and are not uploaded.';

  @override
  String get privacyYourData => 'Your data on this phone';

  @override
  String get privacyCopyData => 'Copy my data';

  @override
  String get privacyDataCopied => 'Your data was copied to the clipboard.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String privacyRightsBody(String contact) {
    return 'Here you can see and copy your data; correct it in Edit profile and delete it with Delete account. For other requests write to: $contact';
  }

  @override
  String get signupMustAccept =>
      'To create an account you must accept the privacy policy and the terms.';

  @override
  String signupUnderMinimumAge(int age) {
    return 'You must be at least $age years old to create an account.';
  }

  @override
  String get signupLocalNotice =>
      'Your account is stored only on this phone. Without a server there is no email password recovery.';

  @override
  String get profilePhotoNotice =>
      'Optional. Stored only on this phone, reduced and without location data.';

  @override
  String get profilePhotoA11y => 'Profile photo. Tap to change it.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get deleteAccountPartial =>
      'Your account was deleted, but the profile photo could not be removed. Uninstalling the app removes it.';

  @override
  String get deleteAccountError =>
      'The account could not be deleted. Nothing was changed; please try again.';

  @override
  String get cameraRationaleTitle => 'Camera access';

  @override
  String get cameraRationaleBody =>
      'The camera shows the virtual makeup and the makeup guide live. Images are processed on this phone: they are not recorded or sent.';

  @override
  String get cameraRationaleContinue => 'Continue';

  @override
  String get cameraRationaleNotNow => 'Not now';

  @override
  String get cameraDeniedBody =>
      'Without camera access the live makeup can\'t be shown. You can allow it whenever you want.';

  @override
  String get cameraAllow => 'Allow camera';

  @override
  String get cameraOpenSettings => 'Open settings';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get saveLookTooltip => 'Save look';

  @override
  String get unsaveLookTooltip => 'Remove from saved';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Day';

  @override
  String get themeDark => 'Night';

  @override
  String get appearanceDesc => 'Choose day or night mode, or follow the phone.';

  @override
  String coachTooVivid(String zone) {
    return '$zone: the color is too intense.';
  }

  @override
  String coachTooMuted(String zone) {
    return '$zone: the color looks dull.';
  }

  @override
  String get coachTipLipsMore =>
      'Add another thin coat and blot your lips with a tissue.';

  @override
  String get coachTipLipsLess =>
      'Press a tissue on your lips to remove the excess.';

  @override
  String get coachTipLipsVivid =>
      'Blot with a tissue and soften the edge with your fingertip.';

  @override
  String get coachTipLipsMuted =>
      'Apply straight from the lipstick, without blending.';

  @override
  String get coachTipCheeksMore =>
      'Load a little product on the brush and build it up slowly.';

  @override
  String get coachTipCheeksLess =>
      'Blend with a clean brush in circles toward the temple.';

  @override
  String get coachTipCheeksVivid =>
      'Go over it with a sponge and a little foundation to soften it.';

  @override
  String get coachTipCheeksMuted =>
      'Add another light pass of the same product.';

  @override
  String get coachTipEyesMore => 'Pick up more product and pat it on.';

  @override
  String get coachTipEyesLess => 'Blend the edge with a clean brush.';

  @override
  String get coachTipEyesVivid =>
      'Blend with a clean brush and a skin-tone shade on top.';

  @override
  String get coachTipEyesMuted =>
      'Slightly dampen the brush so the color shows more.';

  @override
  String get coachTipLinerMissing =>
      'Draw the line in short strokes, from the inside out.';

  @override
  String get coachTipLinerThin =>
      'Go over it close to the lashes, in short strokes.';

  @override
  String get coachTipLinerThick => 'Clean up the top edge with a cotton swab.';

  @override
  String get coachTipWingShort =>
      'Extend the wing following the line of the lower lid.';

  @override
  String get coachTipWingLong =>
      'Shorten the tip with a cotton swab and a little makeup remover.';

  @override
  String get coachTipBrowsMore =>
      'Fill in with short strokes in the direction of the hair.';

  @override
  String get coachTipBrowsLess => 'Brush through the brow to soften it.';

  @override
  String get coachTipBaseMore => 'Add another thin layer with a damp sponge.';

  @override
  String get coachTipBaseLess =>
      'Press a clean damp sponge over it to remove the excess.';

  @override
  String get coachTipTooDark => 'Try a lighter shade, or apply less and blend.';

  @override
  String get coachTipTooLight =>
      'Try a deeper shade, or build up the product slowly.';

  @override
  String get coachTipOtherTone =>
      'Check that the product is the same shade as the look.';

  @override
  String get coachSummaryTitle => 'Summary';

  @override
  String get coachOutcomeRightAway => 'right the first time';

  @override
  String get coachOutcomeCorrected => 'corrected';

  @override
  String get coachOutcomeSkipped => 'skipped without checking';

  @override
  String get coachOutcomeManual => 'done by hand';

  @override
  String get coachOutcomePending => 'pending';

  @override
  String get coachBackToLook => 'Back to the look';

  @override
  String coachHeavierLeft(String zone) {
    return '$zone: heavier on the left side.';
  }

  @override
  String coachHeavierRight(String zone) {
    return '$zone: heavier on the right side.';
  }

  @override
  String get coachTipUneven =>
      'Blend that side or add a little to the other until they match.';

  @override
  String get coachZoneShadowLowerLid => 'Lower lid';

  @override
  String get privacyAgeCheck =>
      'Age check: with your consent, the camera estimates on the phone whether you may be under 18. Neither the image nor the result is stored, so it does not appear among your data.';

  @override
  String get appLockTitle => 'Welcome back';

  @override
  String get appLockMessage =>
      'To keep your account safe, Glamur asks for your phone\'s face, fingerprint or passcode each time you come in. You can turn this off in Profile → Account Settings.';

  @override
  String get appLockUnlock => 'Continue';

  @override
  String get appLockReason => 'Unlock to open the app';

  @override
  String get appLockNotConfigured =>
      'Your phone has no screen lock: set one up to protect the app.';

  @override
  String get appLockSetting => 'Lock with the phone\'s screen lock';

  @override
  String get appLockSettingDesc =>
      'Asks for your fingerprint, face, pattern or PIN when you open the app and when you come back after 30 seconds. The app never sees that data: the phone only answers yes or no.';

  @override
  String get appLockDisableReason => 'Unlock to turn off the lock';

  @override
  String get aiContinue => 'Continue';

  @override
  String get coachAskTooltip => 'Ask the AI';

  @override
  String get coachAskTitle => 'Ask the guide';

  @override
  String get coachAskIntro =>
      'Ask anything about this look. The AI (Claude) gets your question and what the guide measured, never the camera image.';

  @override
  String get coachAskHint => 'Type your question';

  @override
  String get coachAskSend => 'Send';

  @override
  String get coachAskListen => 'Ask by voice';

  @override
  String get coachAskStopListening => 'Stop listening';

  @override
  String get coachAskListening => 'I\'m listening…';

  @override
  String get coachAskThinking => 'Thinking…';

  @override
  String get coachAskYou => 'You';

  @override
  String get coachAskAi => 'AI guide';

  @override
  String coachAskLeft(int count) {
    return '$count questions left today';
  }

  @override
  String get coachAskQuota =>
      'You\'ve used today\'s questions. The guide keeps giving its tips.';

  @override
  String get coachAskNeedVip => 'Asking the AI is part of VIP.';

  @override
  String vipActiveUntil(String date) {
    return 'VIP active until $date';
  }

  @override
  String get coachAskOffline =>
      'No connection to the AI. The guide keeps giving its tips.';

  @override
  String get coachAskUnavailable =>
      'The AI isn\'t available right now. Try again in a while.';

  @override
  String get coachAskRefused =>
      'The AI couldn\'t answer that. Try asking another way.';

  @override
  String get coachAskError => 'The question couldn\'t be sent.';

  @override
  String get coachMicPermission =>
      'Asking by voice needs the microphone permission. What you say is turned into text by the phone\'s speech recognition and only the text is sent; the app doesn\'t record audio.';

  @override
  String get coachMicDenied => 'No microphone permission: type your question.';

  @override
  String get coachMicNoMatch => 'I didn\'t catch that. Try again.';

  @override
  String get coachMicUnavailable =>
      'Speech recognition isn\'t available on this phone: type your question.';

  @override
  String get coachMicNetwork => 'Speech recognition needs a connection.';

  @override
  String get lookVipOnly => 'This look is part of VIP.';

  @override
  String get lookVipBadge => 'VIP';

  @override
  String get signupAcceptTerms => 'I accept the terms and conditions.';

  @override
  String get signupAcceptPrivacy => 'I accept the privacy policy.';

  @override
  String get skinToneOptionalNotice =>
      'Optional. It\'s stored only on this phone and never sent to our server. Tap it again to clear it.';

  @override
  String get skinToneUnset => 'Not set';

  @override
  String deleteAccountVipWarning(String date) {
    return 'You have VIP until $date. If you delete the account, VIP stops working. If it renews automatically, cancel it where you bought it so you\'re not charged again. Deleting the account doesn\'t affect your right to withdraw.';
  }

  @override
  String get aiConsentTitle => 'Before using Guide me';

  @override
  String get aiConsentBody =>
      'Guide me answers with the Claude AI, by Anthropic, PBC, which is in the United States. Argentina\'s data protection authority (AAIP) doesn\'t consider the United States to have an adequate level of protection.\n\nWhen you ask, we send Anthropic the text of your question, the look\'s name and steps and what the guide measured (for example, \"lips need more color\"). We never send images, your email, your name or your skin tone. Anthropic uses them only to answer us, not to train its models.\n\nIt\'s optional: if you don\'t accept, the app works the same, without Guide me. You can withdraw it anytime in Profile > Privacy and data.';

  @override
  String get aiConsentCheckbox =>
      'I agree that my questions to Guide me are sent to Anthropic, in the United States.';

  @override
  String get aiConsentAccept => 'Accept';

  @override
  String get aiConsentDecline => 'Not now';

  @override
  String get aiConsentError =>
      'We couldn\'t check your consent. Check your connection and try again.';

  @override
  String get aiConsentRequired =>
      'To use Guide me you need to agree that your questions are sent to Anthropic. Close and open the question again.';

  @override
  String get privacyAiConsentLabel =>
      'Guide me: send my questions to Anthropic (US)';

  @override
  String get privacyAiConsentDesc =>
      'If you turn it off, we stop sending your questions and Guide me is turned off.';

  @override
  String get privacyAiConsentWithdrawn =>
      'Done: you withdrew your consent. We no longer send your questions to Anthropic.';
}
