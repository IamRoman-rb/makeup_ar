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
      CoachZone.shadowLowerLid => l10n.coachZoneShadowLowerLid,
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
    CoachVerdict.heavierLeft => l10n.coachHeavierLeft(name),
    CoachVerdict.heavierRight => l10n.coachHeavierRight(name),
    CoachVerdict.tooThin => l10n.coachLinerThin,
    CoachVerdict.tooThick => l10n.coachLinerThick,
    CoachVerdict.wingShort => l10n.coachWingShort,
    CoachVerdict.wingLong => l10n.coachWingLong,
    CoachVerdict.notVisible => l10n.coachNotVisible(name),
    CoachVerdict.tooFar => l10n.coachLinerTooFar,
  };
}

/// Grupos de zonas que comparten consejo (cómo se corrige es igual en todo el
/// grupo: no hacen falta 17 × 14 textos).
enum _TipGroup { lips, cheeks, eyes, liner, brows, base }

_TipGroup? _tipGroup(CoachZone zone) => switch (zone) {
      CoachZone.lips || CoachZone.lipLiner => _TipGroup.lips,
      CoachZone.cheeks || CoachZone.contour || CoachZone.highlight => _TipGroup.cheeks,
      CoachZone.shadowLid ||
      CoachZone.shadowCrease ||
      CoachZone.shadowOuterV ||
      CoachZone.shadowInnerCorner ||
      CoachZone.shadowBrowBone ||
      CoachZone.shadowLowerLid =>
        _TipGroup.eyes,
      CoachZone.eyeLiner => _TipGroup.liner,
      CoachZone.brows => _TipGroup.brows,
      CoachZone.foundation => _TipGroup.base,
      // Fijas y pestañas: manuales, ya dicen qué aplicar.
      CoachZone.primer || CoachZone.concealer || CoachZone.setting || CoachZone.lashes => null,
    };

/// Cómo corregir lo que dice la indicación ("difuminá con la brocha limpia
/// hacia la sien"), o null si no hace falta: bien, listo, un aviso de la toma,
/// un paso manual o una zona que no se ve (esas indicaciones ya dicen qué
/// hacer).
String? coachTipText(AppLocalizations l10n, CoachPrompt prompt) {
  final zone = prompt.zone;
  final verdict = prompt.verdict;
  if (prompt.done || prompt.issue != null || prompt.manual || zone == null || verdict == null) return null;
  final group = _tipGroup(zone);
  if (group == null) return null;
  switch (verdict) {
    case CoachVerdict.tooDark:
      return l10n.coachTipTooDark;
    case CoachVerdict.tooLight:
      return l10n.coachTipTooLight;
    case CoachVerdict.otherTone:
      return l10n.coachTipOtherTone;
    case CoachVerdict.tooThin:
      return l10n.coachTipLinerThin;
    case CoachVerdict.tooThick:
      return l10n.coachTipLinerThick;
    case CoachVerdict.wingShort:
      return l10n.coachTipWingShort;
    case CoachVerdict.wingLong:
      return l10n.coachTipWingLong;
    case CoachVerdict.heavierLeft || CoachVerdict.heavierRight:
      return l10n.coachTipUneven;
    case CoachVerdict.ok || CoachVerdict.notVisible || CoachVerdict.tooFar:
      return null;
    case CoachVerdict.tooLittle:
      return switch (group) {
        _TipGroup.lips => l10n.coachTipLipsMore,
        _TipGroup.cheeks => l10n.coachTipCheeksMore,
        _TipGroup.eyes => l10n.coachTipEyesMore,
        _TipGroup.liner => l10n.coachTipLinerMissing,
        _TipGroup.brows => l10n.coachTipBrowsMore,
        _TipGroup.base => l10n.coachTipBaseMore,
      };
    case CoachVerdict.tooMuch:
      return switch (group) {
        _TipGroup.lips => l10n.coachTipLipsLess,
        _TipGroup.cheeks => l10n.coachTipCheeksLess,
        _TipGroup.eyes || _TipGroup.liner => l10n.coachTipEyesLess,
        _TipGroup.brows => l10n.coachTipBrowsLess,
        _TipGroup.base => l10n.coachTipBaseLess,
      };
    case CoachVerdict.tooVivid:
      return switch (group) {
        _TipGroup.lips => l10n.coachTipLipsVivid,
        _TipGroup.cheeks || _TipGroup.base => l10n.coachTipCheeksVivid,
        _TipGroup.eyes || _TipGroup.liner => l10n.coachTipEyesVivid,
        _TipGroup.brows => l10n.coachTipBrowsLess,
      };
    case CoachVerdict.tooMuted:
      return switch (group) {
        _TipGroup.lips => l10n.coachTipLipsMuted,
        _TipGroup.cheeks || _TipGroup.base => l10n.coachTipCheeksMuted,
        _TipGroup.eyes || _TipGroup.liner => l10n.coachTipEyesMuted,
        _TipGroup.brows => l10n.coachTipBrowsMore,
      };
  }
}

/// Lo que se dice en voz alta: la indicación y, si hay, el consejo.
String coachSpokenText(AppLocalizations l10n, CoachPrompt prompt, CoachTarget target) {
  final text = coachPromptText(l10n, prompt, target);
  final tip = coachTipText(l10n, prompt);
  return tip == null ? text : '$text $tip';
}
