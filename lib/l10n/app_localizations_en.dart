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
  String get logIn => 'LOG IN';

  @override
  String get noAccount => 'Don\'t have an account? ';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createProfile => 'Create Your Profile';

  @override
  String get joinSubtitle => 'Join GLAMOUR for a curated cosmetic experience.';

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
      'This deletes from this phone your account, profile, photo, saved looks and My looks. It cannot be undone. If you have VIP, deleting the account does not cancel the subscription: cancel it in the store.';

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
  String get studioTitle => 'AI Studio';

  @override
  String get studioMenuStudio => 'Create with AI (Studio)';

  @override
  String get studioMenuSteps => 'Edit tutorial steps';

  @override
  String get studioPromptHint =>
      'Describe the look (e.g. gothic lips and orange blush)';

  @override
  String get studioGenerate => 'Generate';

  @override
  String get studioRemixHint => 'Tweak (e.g. more natural, warmer tones)';

  @override
  String get studioRemix => 'Remix';

  @override
  String get studioNote =>
      'Studio: pick a variant and adjust it before publishing.';

  @override
  String get studioEmpty => 'Write a request and tap Generate.';

  @override
  String get studioSaveDraft => 'Save draft';

  @override
  String get studioPublish => 'Publish';

  @override
  String get studioDrafts => 'Drafts';

  @override
  String get studioNoDrafts => 'No drafts.';

  @override
  String get studioDeleteDraft => 'Delete draft';

  @override
  String get studioSaved => 'Draft saved.';

  @override
  String get studioPublished => 'Look published to the catalog.';

  @override
  String get studioSaveError => 'Couldn\'t save. Check your connection.';

  @override
  String get studioName => 'Name';

  @override
  String get studioCategory => 'Category';

  @override
  String get studioImageUrl => 'Image URL (optional)';

  @override
  String get studioCancel => 'Cancel';

  @override
  String get studioAccept => 'OK';

  @override
  String get studioRemove => 'Remove';

  @override
  String get studioColorHex => 'Color (#RRGGBB)';

  @override
  String get studioFinish => 'Finish';

  @override
  String get studioLayerLips => 'Lipstick';

  @override
  String get studioLayerLipLiner => 'Lip liner';

  @override
  String get studioLayerCheeks => 'Blush';

  @override
  String get studioLayerFoundation => 'Foundation';

  @override
  String get studioLayerContour => 'Contour';

  @override
  String get studioLayerHighlight => 'Highlighter';

  @override
  String get studioLayerEyeLiner => 'Eyeliner';

  @override
  String get studioLayerLashes => 'Lashes';

  @override
  String studioLayerShadow(int index) {
    return 'Shadow $index';
  }

  @override
  String get studioFallback =>
      'The AI returned no valid variants: showing the closest preset.';

  @override
  String get studioErrorAuth => 'Sign in to use the Studio.';

  @override
  String get studioErrorAdmin => 'Only admins can generate looks.';

  @override
  String get studioErrorInput => 'The request must be 1 to 300 characters.';

  @override
  String get studioErrorQuota => 'Today\'s quota is used up. Try tomorrow.';

  @override
  String get studioErrorUnavailable =>
      'The generator isn\'t responding. Try again later.';

  @override
  String get studioErrorAppCheck => 'The app failed verification (App Check).';

  @override
  String get studioErrorUnknown => 'Couldn\'t generate.';

  @override
  String get studioFromPhoto => 'From photo';

  @override
  String get studioPalette => 'Product palette';

  @override
  String get studioPhotoNoticeTitle => 'Reference photo';

  @override
  String get studioPhotoNotice =>
      'The photo is analyzed on this phone: it is not uploaded or stored. Use your own photos or ones you have permission to use from the person shown.';

  @override
  String get studioContinue => 'Continue';

  @override
  String get studioPhotoNoFace => 'No face was found in the photo.';

  @override
  String get studioPhotoSmall => 'The face is too small: use a closer photo.';

  @override
  String get studioPhotoProfile =>
      'The face is turned: use a front-facing photo.';

  @override
  String get studioPhotoBad => 'The photo could not be analyzed.';

  @override
  String get studioPhotoFaithful => 'Photo · faithful';

  @override
  String get studioPhotoBolder => 'Photo · bolder';

  @override
  String get studioPhotoSubtler => 'Photo · subtler';

  @override
  String get studioPhotoRough =>
      'Approximate match: check the colors in the preview.';

  @override
  String studioRegionConfidence(String layer, int percent) {
    return '$layer: $percent%';
  }

  @override
  String get studioPaletteEmpty => 'No colors were found in the photo.';

  @override
  String get studioPalettePickLayer => 'Where does this color go?';

  @override
  String get studioNewShadow => 'New shadow';

  @override
  String get studioQaTitle => 'Quality check';

  @override
  String get studioQaVisibility => 'Visibility';

  @override
  String get studioQaClipping => 'Saturation';

  @override
  String get studioQaConsistency => 'Skin tones';

  @override
  String get studioQaCoverage => 'Coverage';

  @override
  String get studioQaCost => 'Performance';

  @override
  String get studioQaOk => 'OK';

  @override
  String get studioQaCostOk =>
      'Within what was measured on the reference phone';

  @override
  String studioQaInvisible(String layer) {
    return '$layer: not visible on any skin tone';
  }

  @override
  String studioQaSubtle(String layer) {
    return '$layer: barely visible';
  }

  @override
  String studioQaWashedOut(String layer) {
    return '$layer: very saturated, washes out in light';
  }

  @override
  String studioQaChalky(String layer) {
    return '$layer: looks chalky on deep skin';
  }

  @override
  String studioQaAshy(String layer) {
    return '$layer: looks ashy on deep skin';
  }

  @override
  String studioQaFades(String layer) {
    return '$layer: not visible on some skin tones';
  }

  @override
  String get studioQaExtremeLiner => 'Liner and wing at maximum';

  @override
  String get studioQaMaskFoundation => 'Very heavy foundation (mask effect)';

  @override
  String get studioQaHeavyBlush => 'Very large, intense blush';

  @override
  String get studioQaEffects =>
      '3 effects at once: not measured on the reference phone';

  @override
  String get studioQaBlocked => 'Fix the items in red to publish.';

  @override
  String get studioLayerIris => 'Iris (colored lenses)';

  @override
  String get studioLayerBrows => 'Brows';

  @override
  String get myAiLooksTitle => 'My AI looks';

  @override
  String get myAiLooksPromptHint =>
      'Describe the look (e.g. red lips and graphic liner)';

  @override
  String myAiLooksWeeklyLimit(int count) {
    return 'Up to $count per week with VIP';
  }

  @override
  String get myAiLooksGenerate => 'Generate';

  @override
  String get myAiLooksVariants => 'Pick a variant';

  @override
  String get myAiLooksSuggestion => 'Suggestion';

  @override
  String get myAiLooksTry => 'Try on';

  @override
  String get myAiLooksSave => 'Save';

  @override
  String get myAiLooksSaved => 'Saved to your looks';

  @override
  String get myAiLooksSavedTitle => 'Saved';

  @override
  String get myAiLooksEmpty => 'You haven\'t saved any AI looks yet.';

  @override
  String get myAiLooksDelete => 'Delete';

  @override
  String myAiLooksDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String myAiLooksErrorQuota(int count) {
    return 'You\'ve already created this week\'s $count AI looks. They renew on Monday.';
  }

  @override
  String myAiLooksErrorFull(int count) {
    return 'You already have $count saved looks. Delete one to save another.';
  }

  @override
  String get myAiLooksErrorLogin => 'Sign in to create looks.';

  @override
  String get myAiLooksErrorGeneric => 'Couldn\'t complete. Please try again.';

  @override
  String get myAiLooksFallback =>
      'The AI didn\'t respond: here\'s a similar look.';

  @override
  String myAiLooksInvalidPrompt(int max) {
    return 'Write between 1 and $max characters.';
  }

  @override
  String loginError(String details) {
    return 'Couldn\'t sign in: $details';
  }

  @override
  String errorWithDetails(String details) {
    return 'Error: $details';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get catalogCreateLookTooltip => 'Create look (admin)';

  @override
  String catalogLoadError(String details) {
    return 'Couldn\'t load the looks: $details';
  }

  @override
  String get filterEditorNewTitle => 'New look';

  @override
  String get filterEditorEditTitle => 'Edit look';

  @override
  String get filterEditorDefaultName => 'New look';

  @override
  String get filterEditorSaved => 'Look saved! 🚀';

  @override
  String filterEditorSaveError(String details) {
    return 'Couldn\'t save the look: $details';
  }

  @override
  String get filterEditorDeleteTitle => 'Delete look?';

  @override
  String get filterEditorDeleteBody => 'This can\'t be undone.';

  @override
  String get filterEditorDeleted => 'Look deleted 🗑️';

  @override
  String get filterEditorAdminOnly => 'Only an admin can create or edit looks.';

  @override
  String get filterEditorDeleteTooltip => 'Delete look';

  @override
  String get filterEditorName => 'Look name';

  @override
  String get filterEditorCategory => 'Category';

  @override
  String get filterEditorCoverUrl => 'Cover image URL (optional)';

  @override
  String get filterEditorVideoUrl => 'Tutorial video URL (optional, VIP only)';

  @override
  String get filterEditorSteps => 'Tutorial steps';

  @override
  String get filterEditorAddStep => 'Add step';

  @override
  String get filterEditorNoSteps => 'No steps yet.';

  @override
  String filterEditorStep(int number) {
    return 'Step $number';
  }

  @override
  String get filterEditorRemoveStep => 'Remove step';

  @override
  String get filterEditorStepTitle => 'Title';

  @override
  String get filterEditorStepImage => 'Image URL (optional)';

  @override
  String get filterEditorStepDescription => 'Description / instructions';

  @override
  String get stepsEmpty => 'There are no steps for this look yet.';

  @override
  String get tutorialNoVideoTitle => 'No video for this look';

  @override
  String get tutorialNoVideoBody =>
      'We haven\'t uploaded a video for this tutorial yet.';

  @override
  String get tutorialVipTitle => 'VIP tutorial';

  @override
  String get tutorialVipBody => 'Unlock the secrets of this look.';

  @override
  String get becomeVip => 'Go VIP';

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
  String get vipUnavailable => 'VIP isn\'t available in this version.';

  @override
  String vipLoadError(String details) {
    return 'Couldn\'t load the VIP plans.\n$details';
  }

  @override
  String get vipPurchased =>
      'Done, you\'re VIP! 🎉 It activates in a few seconds.';

  @override
  String vipPurchaseError(String details) {
    return 'Couldn\'t complete the purchase: $details';
  }

  @override
  String get vipRestored =>
      'We found your VIP subscription! 🎉 It activates in a few seconds.';

  @override
  String get vipNothingToRestore => 'No purchases to restore.';

  @override
  String get vipRestore => 'Restore purchases';

  @override
  String get vipNoPlans => 'No VIP plan is set up yet.';

  @override
  String get vipHeadline =>
      'Unlock AI (create looks and ask the guide) and the tutorial videos';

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
  String get studioLocalOnly =>
      'The AI isn\'t connected yet: showing the preset closest to your request.';

  @override
  String get myAiLooksLocalOnly =>
      'The AI isn\'t connected yet: here\'s a similar look.';

  @override
  String get authErrorInvalidEmail => 'That email isn\'t valid.';

  @override
  String authErrorWeakPassword(int min) {
    return 'The password must have at least $min characters.';
  }

  @override
  String get authErrorEmailInUse =>
      'There\'s already an account with that email.';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password.';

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
  String get manageSubscription => 'Manage or cancel subscription';

  @override
  String get manageSubscriptionAndroid =>
      'Open Google Play > your profile > Payments & subscriptions > Subscriptions, choose this app and tap Cancel subscription.';

  @override
  String get manageSubscriptionIos =>
      'Open Settings > your name > Subscriptions, choose this app and tap Cancel Subscription.';

  @override
  String get manageSubscriptionNote =>
      'Deleting your account or uninstalling the app does not cancel the subscription.';

  @override
  String get manageSubscriptionLink => 'Store link';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied.';

  @override
  String get signupAcceptLegal =>
      'I have read and accept the privacy policy and the terms and conditions.';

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
  String vipPricePerPeriod(String price, String period) {
    return '$price every $period';
  }

  @override
  String vipOneTime(String price) {
    return '$price, one-time payment';
  }

  @override
  String vipFreeTrial(String duration) {
    return 'Free trial: $duration';
  }

  @override
  String vipIntroOffer(String price, String duration) {
    return 'Introductory price: $price for $duration';
  }

  @override
  String vipAutoRenewNotice(String store) {
    return 'Subscriptions renew automatically at the end of each period at the price shown until you cancel them in $store. Payment is charged to your $store account when you confirm the purchase. Cancel before the renewal to avoid being charged for the next period. Deleting your account or the app does not cancel the subscription.';
  }

  @override
  String vipPeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: 'week',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String vipPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: 'year',
    );
    return '$_temp0';
  }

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
  String get studioLayerConcealer => 'Concealer';

  @override
  String get studioLayerLipGradient => 'Lip gradient';

  @override
  String studioSparkleColor(String layer) {
    return 'Sparkles: $layer';
  }

  @override
  String get studioSparkleWhite => 'White sparkles';

  @override
  String get studioEffectGlitter => 'Glitter';

  @override
  String get ageScanTitle => 'Age check';

  @override
  String get ageScanConsentBody =>
      'This app is for adults (18+) only. To check, the camera estimates your age for a few seconds. This is biometric data: it is processed only on this phone, neither the image nor the result is stored, and nothing leaves the phone. Only the yes/no answer is used to create your account. While you use the camera, the same check repeats every few seconds.';

  @override
  String get ageScanAccept => 'I agree, start';

  @override
  String get ageScanCancel => 'Cancel';

  @override
  String get ageScanLook =>
      'Look at the camera in good light with your face uncovered.';

  @override
  String ageScanProgress(int done, int total) {
    return 'Reading… $done of $total';
  }

  @override
  String get ageScanTimedOut =>
      'We could not see your face clearly. Try more light and face the camera.';

  @override
  String get ageScanRetry => 'Try again';

  @override
  String get ageScanDeclined =>
      'The account cannot be created without the age check.';

  @override
  String get ageScanMinor =>
      'We cannot create the account: the age check suggests you may be under 18. The estimate can be wrong, but for now there is no other way to verify age.';

  @override
  String get ageBlockedLive =>
      'The camera was closed: the age check suggests you may be under 18. This app is for adults only.';

  @override
  String get ageBlockedBack => 'Back';

  @override
  String get privacyAgeCheck =>
      'Age check: with your consent, the camera estimates on the phone whether you may be under 18. Neither the image nor the result is stored, so it does not appear among your data.';

  @override
  String get appLockTitle => 'App locked';

  @override
  String get appLockMessage =>
      'Unlock with your phone\'s fingerprint, face, pattern or PIN to continue.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockReason => 'Unlock to open the app';

  @override
  String get appLockCameraReason => 'Unlock to open the camera';

  @override
  String get appLockCameraLocked =>
      'The camera is locked. Unlock with your phone\'s screen lock to use it.';

  @override
  String get appLockNotConfigured =>
      'Your phone has no screen lock: set one up to protect the app.';

  @override
  String get appLockSetting => 'Lock with the phone\'s screen lock';

  @override
  String get appLockSettingDesc =>
      'Asks for your fingerprint, face, pattern or PIN when you open the app, when you come back after 30 seconds and when you open the camera. The app never sees that data: the phone only answers yes or no.';

  @override
  String get appLockDisableReason => 'Unlock to turn off the lock';

  @override
  String myAiLooksWeeklyLeft(int left, int total) {
    return '$left of $total left this week';
  }

  @override
  String get myAiLooksUnlimited => 'No limit (admin)';

  @override
  String get myAiLooksNeedVip => 'Creating looks with AI is part of VIP.';

  @override
  String get aiBecomeVip => 'Become VIP';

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
}
