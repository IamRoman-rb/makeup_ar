import 'package:ar_makeup_app/features/age_guard/data/engine_age_estimator.dart';
import 'package:ar_makeup_app/features/age_guard/domain/age_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makeup_engine/makeup_engine.dart';

const _t = 0.4;
AgeReading _p(double p) => AgeReading.ok(p, _t);
const _noFace = AgeReading(AgeReadingStatus.noFace);
const _s = Duration(seconds: 1);

void main() {
  group('AgeVerification', () {
    test('decide por la mediana de 5 lecturas válidas', () {
      final scan = AgeVerification();
      for (final p in [0.9, 0.1, 0.2, 0.3]) {
        expect(scan.add(_p(p), _s), AgeVerificationOutcome.pending);
      }
      expect(scan.add(_noFace, _s), AgeVerificationOutcome.pending); // sin cara no cuenta
      expect(scan.validReadings, 4);
      expect(scan.add(_p(0.35), _s), AgeVerificationOutcome.adult); // una lectura rara no decide
    });

    test('mediana sobre el umbral: puede ser menor', () {
      final scan = AgeVerification();
      for (final p in [0.5, 0.1, 0.6, 0.45]) {
        scan.add(_p(p), _s);
      }
      expect(scan.add(_p(0.2), _s), AgeVerificationOutcome.possibleMinor);
      expect(scan.add(_p(0.0), _s), AgeVerificationOutcome.possibleMinor); // ya decidido
    });

    test('sin modelo se saltea; sin caras vence el tiempo', () {
      expect(AgeVerification().add(const AgeReading(AgeReadingStatus.noModel), _s), AgeVerificationOutcome.unavailable);
      expect(AgeVerification().add(const AgeReading(AgeReadingStatus.unavailable), _s),
          AgeVerificationOutcome.unavailable);
      final scan = AgeVerification();
      expect(scan.add(_noFace, const Duration(seconds: 5)), AgeVerificationOutcome.pending);
      expect(scan.add(_p(0.9), const Duration(seconds: 25)), AgeVerificationOutcome.timedOut);
    });

    test('mediana par e impar', () {
      expect(AgeVerification.median([3, 1, 2]), 2);
      expect(AgeVerification.median([4, 1, 3, 2]), 2.5);
    });
  });

  group('LiveAgeGuard', () {
    test('bloquea con 3 de las últimas 5 lecturas sobre el umbral', () {
      final guard = LiveAgeGuard();
      for (final p in [0.9, 0.1, 0.9, 0.1, 0.1]) {
        expect(guard.add(_p(p)), LiveAgeState.watching);
      }
      // La primera (0.9) sale de la ventana: quedan 0.9 + la nueva.
      expect(guard.add(_p(0.8)), LiveAgeState.watching);
      expect(guard.add(_noFace), LiveAgeState.watching);
      expect(guard.add(_p(0.7)), LiveAgeState.blocked);
      expect(guard.add(_p(0.0)), LiveAgeState.blocked); // definitivo
    });

    test('sin modelo queda inactivo', () {
      final guard = LiveAgeGuard();
      expect(guard.add(const AgeReading(AgeReadingStatus.noModel)), LiveAgeState.inactive);
      expect(guard.add(_p(0.9)), LiveAgeState.inactive);
    });
  });

  test('EngineAgeEstimator traduce los estados del motor', () {
    final ok = EngineAgeEstimator.toReading(const AgeEstimate(AgeEstimateStatus.ok, minorProbability: 0.7, threshold: 0.4));
    expect(ok.aboveThreshold, isTrue);
    expect(EngineAgeEstimator.toReading(const AgeEstimate(AgeEstimateStatus.noModel)).status, AgeReadingStatus.noModel);
    expect(EngineAgeEstimator.toReading(const AgeEstimate(AgeEstimateStatus.throttled)).status, AgeReadingStatus.skipped);
    expect(EngineAgeEstimator.toReading(const AgeEstimate(AgeEstimateStatus.noSession)).status, AgeReadingStatus.skipped);
    expect(EngineAgeEstimator.toReading(const AgeEstimate(AgeEstimateStatus.ok)).status, AgeReadingStatus.skipped);
    expect(EngineAgeEstimator.toReading(const AgeEstimate.unavailable()).status, AgeReadingStatus.unavailable);
  });
}
