import 'package:ar_makeup_app/features/legal/data/server_policy_consent.dart';
import 'package:ar_makeup_app/features/legal/domain/policy_consent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PolicyConsentRules', () {
    final v1 = AcceptedPolicy(version: 'v1.0 - 2026-12-15', acceptedAt: DateTime.utc(2026, 12, 15));

    test('pide aceptar si nunca aceptó o aceptó otra versión', () {
      expect(PolicyConsentRules.needsAcceptance(current: 'v1.0 - 2026-12-15', accepted: null), isTrue);
      expect(PolicyConsentRules.needsAcceptance(current: 'v1.1 - 2027-02-01', accepted: v1), isTrue);
      expect(PolicyConsentRules.needsAcceptance(current: ' v1.0 - 2026-12-15 ', accepted: v1), isFalse);
    });

    test('sin versión configurada (build de desarrollo) no pide nada', () {
      expect(PolicyConsentRules.needsAcceptance(current: '', accepted: null), isFalse);
      expect(PolicyConsentRules.needsAcceptance(current: '<script>', accepted: null), isFalse);
    });
  });

  group('ServerPolicyConsent.parse', () {
    test('términos y privacidad con la misma versión: vale la fecha más vieja', () {
      final accepted = ServerPolicyConsent.parse({
        'privacy': {'version': 'v1.0', 'source': 'app', 'acceptedAt': '2026-12-15T10:00:00.000Z'},
        'terms': {'version': 'v1.0', 'source': 'app', 'acceptedAt': '2026-12-15T09:00:00.000Z'},
      });
      expect(accepted?.version, 'v1.0');
      expect(accepted?.acceptedAt, DateTime.utc(2026, 12, 15, 9));
    });

    test('falta uno o no coinciden: no hay aceptación completa', () {
      expect(ServerPolicyConsent.parse({'privacy': null, 'terms': null}), isNull);
      expect(
        ServerPolicyConsent.parse({
          'privacy': {'version': 'v1.1', 'acceptedAt': '2026-12-15T10:00:00.000Z'},
          'terms': {'version': 'v1.0', 'acceptedAt': '2026-12-15T10:00:00.000Z'},
        }),
        isNull,
      );
      expect(ServerPolicyConsent.parse({'privacy': 'roto', 'terms': 3}), isNull);
    });
  });
}
