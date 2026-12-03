import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../../ar/domain/i_makeup_renderer.dart';
import '../../ar/presentation/test_filter_view.dart';
import '../data/engine_age_estimator.dart';
import '../domain/age_guard.dart';

/// Escaneo de edad del registro (docs/ar_engine/AGE_GUARD.md §4): primero el
/// consentimiento biométrico y después unos segundos de cámara. Devuelve el
/// resultado con `Navigator.pop`; null si la persona cancela. La cámara corre
/// con la pantalla protegida (como toda sesión del motor) y no se guarda nada:
/// solo vuelve el sí o el no.
class AgeScanScreen extends StatefulWidget {
  const AgeScanScreen({super.key, required this.estimator, this.renderer, this.policy = const AgeGuardPolicy()});

  final IAgeEstimator estimator;

  /// Inyectable para tests; por defecto, el de `AR_RENDERER`.
  final IMakeupRenderer? renderer;
  final AgeGuardPolicy policy;

  /// Escaneo completo desde el registro. Sin estimador (la app todavía no
  /// trae el modelo, o iOS) no muestra nada y devuelve
  /// [AgeVerificationOutcome.unavailable]: rige la fecha de nacimiento.
  static Future<AgeVerificationOutcome?> run(BuildContext context, {IAgeEstimator? estimator}) async {
    final source = estimator ?? EngineAgeEstimator();
    if (!await source.isAvailable()) {
      debugPrint('AgeScan: sin estimador de edad, rige la fecha de nacimiento');
      return AgeVerificationOutcome.unavailable;
    }
    if (!context.mounted) return null;
    return Navigator.push<AgeVerificationOutcome>(
      context,
      MaterialPageRoute(builder: (_) => AgeScanScreen(estimator: source)),
    );
  }

  @override
  State<AgeScanScreen> createState() => _AgeScanScreenState();
}

enum _Phase { consent, scanning, timedOut }

class _AgeScanScreenState extends State<AgeScanScreen> {
  _Phase _phase = _Phase.consent;
  late AgeVerification _verification = AgeVerification(policy: widget.policy);
  Timer? _timer;
  bool _inFlight = false;
  int _ticks = 0;

  /// Sin opciones de maquillaje: la cámara tal cual (el tracker queda prendido
  /// para tener la cara).
  static const _bare = [TestFilterOption(id: 'none', label: '', recipe: null)];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startScan() {
    _timer?.cancel();
    setState(() {
      _phase = _Phase.scanning;
      _verification = AgeVerification(policy: widget.policy);
      _ticks = 0;
    });
    _timer = Timer.periodic(widget.policy.verificationInterval, (_) => _read());
  }

  /// Una lectura por tick; si la anterior sigue en vuelo, el tick se descarta.
  Future<void> _read() async {
    if (_inFlight || _phase != _Phase.scanning) return;
    _inFlight = true;
    try {
      _ticks++;
      // Tiempo por ticks (no por reloj): determinista y sin contar pausas.
      final elapsed = widget.policy.verificationInterval * _ticks;
      final reading = await widget.estimator.estimate();
      if (!mounted || _phase != _Phase.scanning) return;
      final outcome = _verification.add(reading, elapsed);
      switch (outcome) {
        case AgeVerificationOutcome.pending:
          setState(() {}); // progreso
        case AgeVerificationOutcome.timedOut:
          _timer?.cancel();
          setState(() => _phase = _Phase.timedOut);
        case AgeVerificationOutcome.adult:
        case AgeVerificationOutcome.possibleMinor:
        case AgeVerificationOutcome.unavailable:
          _timer?.cancel();
          Navigator.pop(context, outcome);
      }
    } finally {
      _inFlight = false;
    }
  }

  static TestFilterLabels _labels(AppLocalizations l10n) => TestFilterLabels(
        noFilter: l10n.testFilterNone,
        intensity: l10n.testFilterIntensity,
        note: l10n.testFilterNote,
        showPoints: l10n.testFilterShowPoints,
        compare: l10n.testFilterCompare,
        matte: l10n.testFilterFinishMatte,
        satin: l10n.testFilterFinishSatin,
        gloss: l10n.testFilterFinishGloss,
        shimmer: l10n.testFilterFinishShimmer,
        zoneAll: l10n.testFilterZoneAll,
        zoneLips: l10n.testFilterZoneLips,
        zoneEyes: l10n.testFilterZoneEyes,
        zoneCheeks: l10n.testFilterZoneCheeks,
        zoneSkin: l10n.testFilterZoneSkin,
        unavailable: l10n.testFilterUnavailable,
        screenCaptured: l10n.testFilterScreenCaptured,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ageScanTitle)),
      body: switch (_phase) {
        _Phase.consent => _Message(
            text: l10n.ageScanConsentBody,
            primary: l10n.ageScanAccept,
            onPrimary: _startScan,
            secondary: l10n.ageScanCancel,
            onSecondary: () => Navigator.pop(context),
          ),
        _Phase.timedOut => _Message(
            text: l10n.ageScanTimedOut,
            primary: l10n.ageScanRetry,
            onPrimary: _startScan,
            secondary: l10n.ageScanCancel,
            onSecondary: () => Navigator.pop(context),
          ),
        _Phase.scanning => Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: context.colors.cameraBackdrop,
                child: TestFilterView(
                  renderer: widget.renderer,
                  options: _bare,
                  controls: TestFilterControls.none,
                  showHud: false,
                  ageGuard: false, // este escaneo lleva su propia cuenta
                  labels: _labels(l10n),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 24,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.colors.cameraBackdrop,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.ageScanLook,
                            textAlign: TextAlign.center, style: TextStyle(color: context.colors.onCamera)),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: _verification.validReadings / widget.policy.verificationReadings,
                          color: context.colors.gold,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.ageScanProgress(_verification.validReadings, widget.policy.verificationReadings),
                          style: TextStyle(color: context.colors.onCamera),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.text,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
  });

  final String text;
  final String primary;
  final VoidCallback onPrimary;
  final String secondary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(Icons.face_retouching_natural, size: 48, color: context.colors.goldText),
          const SizedBox(height: 16),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          FilledButton(onPressed: onPrimary, child: Text(primary)),
          const SizedBox(height: 8),
          TextButton(onPressed: onSecondary, child: Text(secondary)),
        ],
      ),
    );
  }
}
