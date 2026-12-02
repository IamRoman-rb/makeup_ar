import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_texts.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final target = CoachTarget.from(MakeupRecipe(
    name: 'Labios',
    lips: const LipsSpec(color: RecipeColor(0xB3122D), opacity: 0.8),
  ));

  /// Veredictos que corrige la usuaria (los demás no llevan consejo).
  const actionable = {
    CoachVerdict.tooLittle,
    CoachVerdict.tooMuch,
    CoachVerdict.tooDark,
    CoachVerdict.tooLight,
    CoachVerdict.otherTone,
    CoachVerdict.tooVivid,
    CoachVerdict.tooMuted,
  };
  const linerOnly = {CoachVerdict.tooThin, CoachVerdict.tooThick, CoachVerdict.wingShort, CoachVerdict.wingLong};

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    test('${locale.languageCode}: toda zona medida tiene consejo para lo que se corrige', () {
      final measured = CoachZone.values.where((z) => !z.isFixed && z != CoachZone.lashes);
      for (final zone in measured) {
        final verdicts = zone == CoachZone.eyeLiner ? {...actionable, ...linerOnly} : actionable;
        for (final verdict in verdicts) {
          final tip = coachTipText(l10n, CoachPrompt.zone(zone, verdict));
          expect(tip, isNotNull, reason: '$zone $verdict');
          expect(tip!.trim(), isNotEmpty);
        }
      }
    });

    test('${locale.languageCode}: sin consejo cuando no hay nada que corregir', () {
      expect(coachTipText(l10n, const CoachPrompt.zone(CoachZone.lips, CoachVerdict.ok)), isNull);
      expect(coachTipText(l10n, const CoachPrompt.zone(CoachZone.lips, CoachVerdict.notVisible)), isNull);
      expect(coachTipText(l10n, const CoachPrompt.zone(CoachZone.eyeLiner, CoachVerdict.tooFar)), isNull);
      expect(coachTipText(l10n, const CoachPrompt.done()), isNull);
      expect(coachTipText(l10n, const CoachPrompt.issue(CoachIssue.moreLight)), isNull);
      expect(coachTipText(l10n, const CoachPrompt.manual(CoachZone.primer)), isNull);
    });
  }

  test('el consejo depende de la zona: labios y rubor no dicen lo mismo', () {
    final l10n = lookupAppLocalizations(const Locale('es'));
    final lips = coachTipText(l10n, const CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooMuch));
    final cheeks = coachTipText(l10n, const CoachPrompt.zone(CoachZone.cheeks, CoachVerdict.tooMuch));
    expect(lips, isNot(cheeks));
    expect(cheeks, contains('Difuminá'));
  });

  test('la voz dice la indicación y después el consejo', () {
    final l10n = lookupAppLocalizations(const Locale('es'));
    const prompt = CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooVivid);
    final spoken = coachSpokenText(l10n, prompt, target);
    expect(spoken, startsWith(coachPromptText(l10n, prompt, target)));
    expect(spoken, endsWith(coachTipText(l10n, prompt) ?? '—'));
    expect(coachSpokenText(l10n, const CoachPrompt.done(), target), l10n.coachDone);
  });
}
