import 'package:makeup_engine/makeup_engine.dart';

import '../domain/age_guard.dart';

/// [IAgeEstimator] con el motor nativo: lee la cara de la sesión de cámara
/// abierta (la de la vista que lo usa). Solo vuelven números.
final class EngineAgeEstimator implements IAgeEstimator {
  EngineAgeEstimator({MakeupEngine? engine}) : _engine = engine ?? MakeupEngine();

  final MakeupEngine _engine;

  @override
  Future<bool> isAvailable() => _engine.hasAgeEstimator();

  @override
  Future<AgeReading> estimate() async => toReading(await _engine.estimateAge());

  static AgeReading toReading(AgeEstimate estimate) {
    final p = estimate.minorProbability;
    final t = estimate.threshold;
    return switch (estimate.status) {
      AgeEstimateStatus.ok when p != null && t != null => AgeReading.ok(p, t),
      AgeEstimateStatus.ok => const AgeReading(AgeReadingStatus.skipped),
      AgeEstimateStatus.noFace => const AgeReading(AgeReadingStatus.noFace),
      AgeEstimateStatus.noModel => const AgeReading(AgeReadingStatus.noModel),
      AgeEstimateStatus.unavailable => const AgeReading(AgeReadingStatus.unavailable),
      AgeEstimateStatus.throttled || AgeEstimateStatus.failed || AgeEstimateStatus.noSession =>
        const AgeReading(AgeReadingStatus.skipped),
    };
  }
}
