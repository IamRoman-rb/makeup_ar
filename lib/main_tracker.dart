import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:makeup_engine/makeup_engine.dart';
import 'package:permission_handler/permission_handler.dart';

import 'features/ar/domain/makeup_recipe.dart';
import 'features/ar/domain/recipe_presets.dart';
import 'features/ar/presentation/test_filter_view.dart';
import 'features/coach/presentation/coach_screen.dart';
import 'l10n/app_localizations.dart';
import 'features/studio/data/engine_image_analyzer.dart';
import 'features/studio/domain/image_look.dart';
import 'features/studio/domain/image_recipe.dart';

/// Arnés de medición de P3 (tracker + compositor), separado de la app (sin
/// Firebase ni RevenueCat): el filtro de prueba del Espejo a pantalla completa
/// y, cada 5 s, una línea `TRACK ...` con las métricas en logcat (etiqueta
/// flutter). Medir siempre en profile:
///   `flutter run --profile -t lib/main_tracker.dart -d <id>`
/// Pide el permiso de cámara antes de montar la vista.
///
/// "Guía" abre la guía de maquillaje (COACH.md) con el look elegido, sin
/// Firebase: líneas `COACH` en logcat. Mientras está abierta, la vista del
/// arnés se desmonta (una sola sesión de cámara).
///
/// "Ajuste" (TRACKER.md §9): sliders del filtro One Euro del tracker y el
/// chip "Malla suave", en vivo. La línea TRACK suma los valores en uso
/// (`oneEuro=minCutoff/beta mesh=suave|lineal`) para comparar el jitter.
///
/// `--dart-define=TUNE_CYCLE=true`: sin tocar nada, recorre cada
/// [_cyclePeriod] las combinaciones de "Malla suave", "Borde real",
/// "Contorno fino" y "Piel suave" (ninguna, de a una y todas) para medirlas
/// con las líneas TRACK; cada cambio deja una línea `TUNE`. El look inicial
/// (Champagne glow) tiene base: el suavizado de piel actúa.
///
/// F4: "Foto" mide el maquillaje de una foto de la galería y suma sus 3
/// variantes como chips (línea `PHOTO ...` en logcat con el tiempo, el estado,
/// la confianza y el error de ajuste por región); "Paleta" deja los colores de
/// una foto de producto en una línea `PALETTE ...`. La foto no se guarda.
void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    // La guía de maquillaje (botón "Guía") usa los textos de la app.
    locale: Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: _TrackerHarness(),
  ));
}

class _TrackerHarness extends StatefulWidget {
  const _TrackerHarness();

  @override
  State<_TrackerHarness> createState() => _TrackerHarnessState();
}

class _TrackerHarnessState extends State<_TrackerHarness> {
  static const Duration _logPeriod = Duration(seconds: 5);
  static const bool _tuneCycle = bool.fromEnvironment('TUNE_CYCLE');
  static const Duration _cyclePeriod = Duration(seconds: 30);
  // (malla suave, borde real, contorno fino, piel suave).
  static const List<(bool, bool, bool, bool)> _cycle = [
    (false, false, false, false),
    (false, false, false, true),
    (true, false, false, false),
    (false, true, false, false),
    (false, false, true, false),
    (true, true, true, true),
  ];

  // Fachada sin estado sobre el mismo canal: la vista es la dueña de la sesión.
  final MakeupEngine _engine = MakeupEngine();
  final Stopwatch _clock = Stopwatch()..start();
  Timer? _timer;
  Timer? _cycleTimer;
  int _cycleIndex = 0;
  bool _inFlight = false;
  bool? _granted;
  final EngineImageAnalyzer _analyzer = EngineImageAnalyzer();
  late List<TestFilterOption> _extraOptions = [_lipLinerOption(), _irisOption()];
  bool _analyzing = false;

  // Look elegido en la vista (para la guía) y guía abierta.
  TestFilterOption? _selected;
  bool _coachOpen = false;

  // Ajuste en vivo (null hasta leer los valores del motor).
  bool _tuningOpen = false;
  double? _minCutoff;
  double? _beta;
  bool _smoothMesh = true;
  bool _lipEdge = true;
  bool _lipContour = true;
  bool _skinSmooth = false; // como kSkinSmoothDefault en Android

  @override
  void initState() {
    super.initState();
    unawaited(_requestCamera());
  }

  Future<void> _requestCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() => _granted = status.isGranted);
    if (status.isGranted) _timer = Timer.periodic(_logPeriod, (_) => _log());
    if (status.isGranted && _tuneCycle) {
      unawaited(_applyCycle());
      _cycleTimer = Timer.periodic(_cyclePeriod, (_) {
        _cycleIndex = (_cycleIndex + 1) % _cycle.length;
        unawaited(_applyCycle());
      });
    }
  }

  /// Pone la combinación [_cycleIndex] de [_cycle] (modo TUNE_CYCLE).
  Future<void> _applyCycle() async {
    final t = (await _engine.getStats()).tracker;
    if (!mounted) return;
    final (mesh, edge, contour, smooth) = _cycle[_cycleIndex];
    setState(() {
      _minCutoff ??= t.filterMinCutoff ?? 1.0;
      _beta ??= t.filterBeta ?? 0.05;
      _smoothMesh = mesh;
      _lipEdge = edge;
      _lipContour = contour;
      _skinSmooth = smooth;
    });
    await _sendTuning();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cycleTimer?.cancel();
    super.dispose();
  }

  Future<void> _log() async {
    if (_inFlight) return;
    _inFlight = true;
    try {
      final s = await _engine.getStats();
      final t = s.tracker;
      debugPrint('TRACK t=${_clock.elapsed.inSeconds}s '
          'fps=${_f(s.renderFps)} cpuP95=${_f(s.cpuP95Ms)} frameP95=${_f(s.intervalP95Ms)} '
          'state=${t.state.name} hz=${_f(t.hz)} lmP50=${_f(t.landmarkP50Ms)} lmP95=${_f(t.landmarkP95Ms)} '
          'detP50=${_f(t.detectorP50Ms)} readback=${_f(t.readbackMs)} cropFails=${t.cropFailures} jitter=${_f(t.jitterP50Px, 2)} '
          'presence=${_f(t.presence, 2)} occl=${_f(t.occlusionGate, 2)} yaw=${_f(t.yawDeg)} pitch=${_f(t.pitchDeg)} roll=${_f(t.rollDeg)} '
          'oneEuro=${_f(t.filterMinCutoff, 2)}/${_f(t.filterBeta, 3)} mesh=${_smoothMesh ? 'suave' : 'lineal'} '
          'borde=${_lipEdge ? 'real' : 'malla'} piel=${_skinSmooth ? 'suave' : 'natural'} contour=${_f(t.lipContourPx, 2)} '
          'runs=${t.landmarkRuns}/${t.detectorRuns} losses=${t.losses} init=${_f(t.initMs, 0)} '
          'backend="${t.backend ?? '-'}" error="${s.error ?? t.error ?? '-'}"');
    } on Exception catch (e) {
      debugPrint('TRACK error $e');
    } finally {
      _inFlight = false;
    }
  }

  /// Abre el panel con los valores que usa el motor.
  Future<void> _toggleTuning() async {
    if (_tuningOpen) {
      setState(() => _tuningOpen = false);
      return;
    }
    final t = (await _engine.getStats()).tracker;
    if (!mounted) return;
    setState(() {
      _tuningOpen = true;
      _minCutoff ??= t.filterMinCutoff ?? 1.0;
      _beta ??= t.filterBeta ?? 0.05;
    });
  }

  Future<void> _sendTuning() async {
    final minCutoff = _minCutoff;
    final beta = _beta;
    if (minCutoff == null || beta == null) return;
    await _engine.setTrackerTuning(
      minCutoff: minCutoff,
      beta: beta,
      smoothMesh: _smoothMesh,
      lipEdge: _lipEdge,
      lipContour: _lipContour,
      skinSmooth: _skinSmooth,
    );
    debugPrint('TUNE oneEuro=${_f(minCutoff, 2)}/${_f(beta, 3)} mesh=${_smoothMesh ? 'suave' : 'lineal'} '
        'borde=${_lipEdge ? 'real' : 'malla'} contorno=${_lipContour ? 'fino' : 'modelo'} '
        'piel=${_skinSmooth ? 'suave' : 'natural'}');
  }

  Widget _tuningPanel() {
    final minCutoff = _minCutoff ?? 1.0;
    final beta = _beta ?? 0.05;
    return Container(
      width: 260,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('minCutoff ${_f(minCutoff, 2)} Hz (menos = menos temblor, más atraso)',
              style: const TextStyle(color: Colors.white, fontSize: 11)),
          Slider(
            value: minCutoff.clamp(0.1, 3.0),
            min: 0.1,
            max: 3.0,
            onChanged: (value) => setState(() => _minCutoff = value),
            onChangeEnd: (_) => unawaited(_sendTuning()),
          ),
          Text('beta ${_f(beta, 3)} (más = menos atraso al moverte)',
              style: const TextStyle(color: Colors.white, fontSize: 11)),
          Slider(
            value: beta.clamp(0.0, 0.5),
            max: 0.5,
            onChanged: (value) => setState(() => _beta = value),
            onChangeEnd: (_) => unawaited(_sendTuning()),
          ),
          Wrap(
            spacing: 6,
            children: [
              FilterChip(
                label: const Text('Malla suave'),
                selected: _smoothMesh,
                onSelected: (value) {
                  setState(() => _smoothMesh = value);
                  unawaited(_sendTuning());
                },
              ),
              FilterChip(
                label: const Text('Borde real'),
                selected: _lipEdge,
                onSelected: (value) {
                  setState(() => _lipEdge = value);
                  unawaited(_sendTuning());
                },
              ),
              FilterChip(
                label: const Text('Contorno fino'),
                selected: _lipContour,
                onSelected: (value) {
                  setState(() => _lipContour = value);
                  unawaited(_sendTuning());
                },
              ),
              FilterChip(
                label: const Text('Piel suave'),
                selected: _skinSmooth,
                onSelected: (value) {
                  setState(() => _skinSmooth = value);
                  unawaited(_sendTuning());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Guía de maquillaje con el look elegido (o el primer preset).
  Future<void> _openCoach() async {
    final selected = _selected;
    final look = selected != null && selected.recipe != null
        ? selected
        : TestFilterOption(
            id: RecipePresets.all.first.id,
            label: RecipePresets.all.first.recipe.name,
            recipe: RecipePresets.all.first.recipe,
          );
    setState(() => _coachOpen = true);
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CoachScreen(look: look)));
    if (mounted) setState(() => _coachOpen = false);
  }

  Future<Uint8List?> _pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, maxHeight: 2048, imageQuality: 95);
    return file?.readAsBytes();
  }

  /// Foto de referencia -> receta (F4) con su reporte en logcat.
  Future<void> _analyzePhoto() async {
    if (_analyzing) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _analyzing = true);
    try {
      final bytes = await _pickPhoto();
      if (bytes == null || !mounted) return;
      final watch = Stopwatch()..start();
      final measurements = await _analyzer.analyzeFace(bytes);
      final ms = watch.elapsedMilliseconds;
      final result = ImageRecipeBuilder.build(measurements, name: 'Foto · fiel');
      final regions = result.regions
          .map((r) => '${r.layer.name}:${_f(r.confidence, 2)}/${_f(r.fitError, 4)}')
          .join(' ');
      // Colores observados en la foto (para compararlos con la referencia).
      String hex(LookRegion r) => r.valid ? r.color.toRecipeColor().toHex() : '-';
      final eyes = [for (final r in measurements.eyeRegions) hex(r)].join(',');
      debugPrint('PHOTO ms=$ms status=${result.status.name} yaw=${_f(measurements.yawRatio, 2)} '
          'liner=${_f(measurements.linerExtent, 2)} wing=${_f(measurements.wingExtent, 2)} '
          'worstFit=${_f(result.worstFitError, 4)} regions=[$regions] '
          'seen=[skin:${hex(measurements.skin)} lips:${hex(measurements.lips)}${measurements.lipsSplit ? '(2 colores)' : ''} '
          'cheeks:${hex(measurements.cheeks)} eyes:$eyes liner:${hex(measurements.liner)} '
          'cheekSkin:${hex(measurements.cheekSkin)} eyeSkin:${hex(measurements.eyeSkin)} '
          'contour:${hex(measurements.contour)} highlight:${hex(measurements.highlight)} brows:${hex(measurements.brows)}] '
          'lipsGloss=${_f(measurements.lips.gloss, 2)} sides=${measurements.sideMask}');
      final recipe = result.recipe;
      if (recipe == null) {
        messenger.showSnackBar(SnackBar(content: Text('Foto: ${result.status.name}')));
        return;
      }
      final variants = ImageRecipeBuilder.variants(recipe, names: const ['Foto · fiel', 'Foto · intensa', 'Foto · sutil']);
      setState(() {
        _extraOptions = [
          _lipLinerOption(),
          _irisOption(),
          for (var i = 0; i < variants.length; i++)
            TestFilterOption(id: 'photo-${_clock.elapsedMilliseconds}-$i', label: variants[i].name, recipe: variants[i]),
        ];
      });
      messenger.showSnackBar(SnackBar(
        content: Text('Foto en $ms ms · ajuste ${_f(result.worstFitError, 3)} · ${result.regions.length} regiones'),
      ));
    } on Exception catch (e) {
      debugPrint('PHOTO error $e');
      messenger.showSnackBar(SnackBar(content: Text('Foto: $e')));
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  /// Foto de producto -> paleta (F4) en logcat.
  Future<void> _analyzePalette() async {
    if (_analyzing) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _analyzing = true);
    try {
      final bytes = await _pickPhoto();
      if (bytes == null || !mounted) return;
      final watch = Stopwatch()..start();
      final swatches = await _analyzer.palette(bytes);
      final text = swatches.map((s) => '${s.color.toHex()} ${(s.fraction * 100).round()}%').join(' ');
      debugPrint('PALETTE ms=${watch.elapsedMilliseconds} $text');
      messenger.showSnackBar(SnackBar(content: Text(text.isEmpty ? 'Paleta vacía' : text)));
    } on Exception catch (e) {
      debugPrint('PALETTE error $e');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  /// Receta de prueba: ningún preset usa el delineado de labios (P6b). Gótico
  /// vampiro (labio cereza oscuro) con un delineado bordó.
  static TestFilterOption _lipLinerOption() {
    final red = RecipePresets.byId('gothic_vampire').recipe;
    final lips = red.lips;
    final recipe = MakeupRecipe(
      name: 'Vampiro + delineado',
      lips: lips == null
          ? null
          : LipsSpec(
              color: lips.color,
              opacity: lips.opacity,
              finish: lips.finish,
              gloss: lips.gloss,
              lumaFollow: lips.lumaFollow,
              liner: const ColorLayer(color: RecipeColor(0x6E0A1A), opacity: 0.8),
            ),
      cheeks: red.cheeks,
      eyes: red.eyes,
      skin: red.skin,
    );
    return TestFilterOption(id: 'lip_liner_test', label: recipe.name, recipe: recipe);
  }

  /// Receta de prueba del iris (fase 4): ningún preset lo usa. Lentes azules
  /// con un delineado suave, para ver la oclusión por los párpados.
  static TestFilterOption _irisOption() {
    final recipe = MakeupRecipe(
      name: 'Iris azul',
      eyes: EyesSpec(
        liner: const EyeLinerSpec(color: RecipeColor(0x1A1414), opacity: 0.8, thickness: 0.4),
        iris: const ColorLayer(color: RecipeColor(0x3A7BD5), opacity: 0.65),
      ),
    );
    return TestFilterOption(id: 'iris_test', label: recipe.name, recipe: recipe);
  }

  static String _f(double? value, [int digits = 1]) => value == null ? '-' : value.toStringAsFixed(digits);

  @override
  Widget build(BuildContext context) {
    final granted = _granted;
    return Scaffold(
      backgroundColor: Colors.black,
      body: granted == true
          ? Stack(
              children: [
                // Con la guía abierta, su vista es la dueña de la cámara.
                Positioned.fill(child: _coachOpen ? const SizedBox.expand() : _filterView()),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      // Debajo de la píldora "Mantené para comparar".
                      padding: const EdgeInsets.fromLTRB(8, 64, 8, 8),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.tonal(
                            onPressed: _analyzing ? null : _analyzePhoto,
                            child: Text(_analyzing ? '…' : 'Foto'),
                          ),
                          FilledButton.tonal(onPressed: _analyzing ? null : _analyzePalette, child: const Text('Paleta')),
                          FilledButton.tonal(onPressed: _toggleTuning, child: const Text('Ajuste')),
                          FilledButton.tonal(onPressed: _coachOpen ? null : _openCoach, child: const Text('Guía')),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_tuningOpen)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(padding: const EdgeInsets.fromLTRB(8, 112, 8, 8), child: _tuningPanel()),
                    ),
                  ),
              ],
            )
          : Center(
              child: Text(
                granted == null ? 'Pidiendo permiso de cámara…' : 'Sin permiso de cámara',
                style: const TextStyle(color: Colors.white),
              ),
            ),
    );
  }

  Widget _filterView() => TestFilterView(
              extraOptions: _extraOptions,
              onOptionSelected: (option) => _selected = option,
              labels: const TestFilterLabels(
                noFilter: 'Sin filtro',
                intensity: 'Intensidad',
                note: 'Arnés P3-P5: tracker + maquillaje completo. Métricas en logcat (TRACK).',
                showPoints: 'Ver puntos',
                compare: 'Mantené para comparar',
                matte: 'Mate',
                satin: 'Satinado',
                gloss: 'Brillo',
                shimmer: 'Shimmer',
                zoneAll: 'Todo',
                zoneLips: 'Labios',
                zoneEyes: 'Ojos',
                zoneCheeks: 'Mejillas',
                zoneSkin: 'Piel',
                unavailable: 'Maquillaje en vivo no disponible (AR_RENDERER=painter o el motor no pudo iniciar).',
                lightAdaptation: 'Luz adaptada',
              ),
            );
}
