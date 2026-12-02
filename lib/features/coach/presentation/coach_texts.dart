import 'package:ar_makeup_app/l10n/app_localizations.dart';

import '../domain/coach.dart';

/// Nombre de una zona para mostrar y decir.
String coachZoneName(AppLocalizations l10n, CoachZone zone) => switch (zone) {
      CoachZone.primer => l10n.coachZonePrimer,
      CoachZone.foundation => l10n.coachZoneFoundation,
      CoachZone.concealer => l10n.coachZoneConcealer,
      CoachZone.brows => l10n.coachZoneBrows,
      CoachZone.lashes => l10n.coachZoneLashes,
      CoachZone.contour => l10n.coachZoneContour,
      CoachZone.highlight => l10n.coachZoneHighlight,
      CoachZone.setting => l10n.coachZoneSetting,
      CoachZone.lips => l10n.coachZoneLips,
      CoachZone.lipLiner => l10n.coachZoneLipLiner,
      CoachZone.cheeks => l10n.coachZoneCheeks,
      CoachZone.eyeLiner => l10n.coachZoneEyeLiner,
      CoachZone.shadowLid => l10n.coachZoneShadowLid,
      CoachZone.shadowCrease => l10n.coachZoneShadowCrease,
      CoachZone.shadowOuterV => l10n.coachZoneShadowOuterV,
      CoachZone.shadowInnerCorner => l10n.coachZoneShadowInnerCorner,
      CoachZone.shadowBrowBone => l10n.coachZoneShadowBrowBone,
    };

/// Un paso del look (sin cámara, o un paso manual en vivo): el mismo texto
/// en pantalla y en voz.
String coachStepText(AppLocalizations l10n, CoachStep step) {
  final width = step.linerWidth;
  if (width != null) {
    final name = switch (width) {
      CoachLinerWidth.thin => l10n.coachLinerWidthThin,
      CoachLinerWidth.medium => l10n.coachLinerWidthMedium,
      CoachLinerWidth.thick => l10n.coachLinerWidthThick,
    };
    return step.wing ? l10n.coachStepLinerWing(name) : l10n.coachStepLiner(name);
  }
  final amountLevel = step.amount ?? CoachAmount.medium;
  final amount = switch (amountLevel) {
    CoachAmount.light => l10n.coachAmountLight,
    CoachAmount.medium => l10n.coachAmountMedium,
    CoachAmount.strong => l10n.coachAmountStrong,
  };
  return switch (step.zone) {
    CoachZone.primer => l10n.coachStepPrimer,
    CoachZone.concealer => l10n.coachStepConcealer,
    CoachZone.setting => l10n.coachStepSetting,
    CoachZone.brows => l10n.coachStepBrows(amount),
    CoachZone.contour => l10n.coachStepContour(amount),
    CoachZone.highlight => l10n.coachStepHighlight(amount),
    CoachZone.lashes => l10n.coachStepLashes(switch (amountLevel) {
        CoachAmount.light => l10n.coachLashCoatsOne,
        CoachAmount.medium => l10n.coachLashCoatsTwo,
        CoachAmount.strong => l10n.coachLashCoatsMany,
      }),
    _ => l10n.coachStepColor(coachZoneName(l10n, step.zone), amount),
  };
}

/// La indicación completa (la misma en pantalla y en voz). [target]: el del
/// look, para el texto de un paso manual.
String coachPromptText(AppLocalizations l10n, CoachPrompt prompt, CoachTarget target) {
  if (prompt.done) return l10n.coachDone;
  final issue = prompt.issue;
  if (issue != null) {
    return switch (issue) {
      CoachIssue.lookAtCamera => l10n.coachLookAtCamera,
      CoachIssue.comeCloser => l10n.coachComeCloser,
      CoachIssue.moreLight => l10n.coachMoreLight,
    };
  }
  final zone = prompt.zone ?? CoachZone.lips;
  final name = coachZoneName(l10n, zone);
  if (prompt.manual) {
    final step = CoachStep.forZone(target, zone);
    return step == null ? name : coachStepText(l10n, step);
  }
  return switch (prompt.verdict ?? CoachVerdict.ok) {
    CoachVerdict.ok => l10n.coachVerdictOk(name),
    CoachVerdict.tooLittle => zone == CoachZone.eyeLiner ? l10n.coachLinerMissing : l10n.coachTooLittle(name),
    CoachVerdict.tooMuch => l10n.coachTooMuch(name),
    CoachVerdict.tooDark => l10n.coachTooDark(name),
    CoachVerdict.tooLight => l10n.coachTooLight(name),
    CoachVerdict.otherTone => l10n.coachOtherTone(name),
    CoachVerdict.tooVivid => l10n.coachTooVivid(name),
    CoachVerdict.tooMuted => l10n.coachTooMuted(name),
    CoachVerdict.tooThin => l10n.coachLinerThin,
    CoachVerdict.tooThick => l10n.coachLinerThick,
    CoachVerdict.wingShort => l10n.coachWingShort,
    CoachVerdict.wingLong => l10n.coachWingLong,
    CoachVerdict.notVisible => l10n.coachNotVisible(name),
    CoachVerdict.tooFar => l10n.coachLinerTooFar,
  };
}
