// Simulación de la app en un simulador de iPhone (GitHub Actions, macOS).
// La corre .github/workflows/ios_simulator.yml: copia este archivo a
// integration_test/ y agrega integration_test (del SDK) solo en el runner.
// No es parte de la suite de `flutter test`.
//
// Mide dos cosas, cada paso tolerante a fallas (se anota y se sigue):
// 1. Motor nativo sin cámara: análisis de foto (TFLite + C++) sobre las 11
//    portadas y paleta de una imagen sintética con referencia del emulador de
//    Android (F4_PLAN.md); start() sin cámara tiene que fallar sin crash.
// 2. Recorrido de la app: splash → login → catálogo → filtro → perfil, con
//    capturas.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/app_lock/data/file_app_lock_store.dart';
import 'package:ar_makeup_app/features/app_lock/data/local_auth_authenticator.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:makeup_engine/makeup_engine.dart';

const _covers = [
  'day_champagne.webp',
  'day_rose_gold.webp',
  'day_soft_brown.webp',
  'night_golden_bronze.webp',
  'night_smoky_grey.webp',
  'cocktail_champagne_smoky.webp',
  'cocktail_copper.webp',
  'cocktail_mocha.webp',
  'gothic_black.webp',
  'gothic_plum.webp',
  'gothic_vampire.webp',
];

const _email = 'simulador@example.com';
const _password = 'Simulador-2026';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final report = <String, Object?>{};
  final steps = <Map<String, Object?>>[];

  void step(String name, bool ok, [Object? detail]) {
    steps.add({'step': name, 'ok': ok, 'detail': ?detail?.toString()});
    debugPrint('SIMSTEP $name ok=$ok ${detail ?? ''}');
  }

  var surfaceConverted = false;
  Future<void> shot(String name) async {
    try {
      // Android necesita pasar la superficie a imagen una vez.
      if (Platform.isAndroid && !surfaceConverted) {
        await binding.convertFlutterSurfaceToImage();
        surfaceConverted = true;
      }
      await binding.takeScreenshot(name);
    } on Object catch (e) {
      step('screenshot $name', false, e);
    }
  }

  /// Bombea frames con tiempo real hasta que se cumple [done] o vence.
  Future<bool> pumpUntil(WidgetTester tester, bool Function() done, {int seconds = 30}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (done()) return true;
    }
    return false;
  }

  Future<void> settleFor(WidgetTester tester, Duration d) async {
    final end = DateTime.now().add(d);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Finder byTypeName(String name) => find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

  testWidgets('motor nativo sin cámara (análisis de foto y paleta)', (tester) async {
    final engine = MakeupEngine();
    final photos = <Map<String, Object?>>[];
    for (final cover in _covers) {
      try {
        final webp = (await rootBundle.load('assets/covers/$cover')).buffer.asUint8List();
        final png = await _toPng(webp);
        final watch = Stopwatch()..start();
        final a = await engine.analyzeFaceImage(png);
        watch.stop();
        photos.add({
          'cover': cover,
          'ms': watch.elapsedMilliseconds,
          'status': a.status.name,
          'eyeDistancePx': a.eyeDistancePx,
          'yaw': a.yawRatio,
          'lips': _region(a.lips),
          'skin': _region(a.skin),
          'cheeks': _region(a.cheeks),
          'liner': _region(a.liner),
          'brows': _region(a.brows),
          'eyeRegions': a.eyeRegions.length,
        });
        debugPrint('SIMPHOTO $cover ms=${watch.elapsedMilliseconds} status=${a.status.name}');
      } on Object catch (e) {
        photos.add({'cover': cover, 'error': e.toString()});
      }
    }
    report['photos'] = photos;
    // Las portadas son fotos de producto: lo correcto es noFace.
    step('analyzeFaceImage portadas (producto, sin cara)', photos.every((p) => p['error'] == null),
        '${photos.where((p) => p['status'] == 'noFace').length}/${photos.length} noFace');

    // Cara real: portrait.jpg de los assets de prueba de MediaPipe, que el
    // workflow baja a assets/covers/_sim_face.jpg solo en el runner. Entera y
    // recortada a la cara; 3 corridas cada una (la primera carga modelos).
    try {
      final jpg = (await rootBundle.load('assets/covers/_sim_face.jpg')).buffer.asUint8List();
      final inputs = {'face_full': jpg, 'face_crop': await _crop(jpg, const ui.Rect.fromLTWH(230, 0, 360, 420))};
      final faces = <Map<String, Object?>>[];
      for (final entry in inputs.entries) {
        final runs = <int>[];
        FaceImageAnalysis? last;
        for (var i = 0; i < 3; i++) {
          final watch = Stopwatch()..start();
          last = await engine.analyzeFaceImage(entry.value);
          runs.add(watch.elapsedMilliseconds);
        }
        final a = last;
        if (a == null) continue;
        faces.add({
          'image': entry.key,
          'ms': runs,
          'status': a.status.name,
          'eyeDistancePx': _round(a.eyeDistancePx),
          'yaw': _round(a.yawRatio),
          'lips': _region(a.lips),
          'skin': _region(a.skin),
          'cheeks': _region(a.cheeks),
          'liner': _region(a.liner),
          'brows': _region(a.brows),
          'contour': _region(a.contour),
          'highlight': _region(a.highlight),
          'eyeRegions': [for (final r in a.eyeRegions) _region(r)],
          'linerExtent': _round(a.linerExtent),
          'wingExtent': _round(a.wingExtent),
          'lipsSplit': a.lipsSplit,
        });
        debugPrint('SIMFACE ${entry.key} ms=$runs status=${a.status.name} eye=${a.eyeDistancePx} yaw=${a.yawRatio}');
      }
      report['faces'] = faces;
      step('analyzeFaceImage cara real', faces.any((f) => f['status'] == 'ok'),
          faces.map((f) => '${f['image']}=${f['status']}').join(' '));
    } on Object catch (e) {
      step('analyzeFaceImage cara real', false, e);
    }

    // Misma imagen que el emulador de Android en F4_PLAN.md: rojo, marrón y
    // rosa (50/35/15) sobre blanco. Referencia: #B41332 51% #794633 34%
    // #C78CA0 15%, y la foto sin cara da noFace.
    try {
      final synthetic = await _syntheticPalette();
      final watch = Stopwatch()..start();
      final swatches = await engine.extractPalette(synthetic);
      watch.stop();
      report['palette'] = {
        'ms': watch.elapsedMilliseconds,
        'swatches': [
          for (final s in swatches) {'hex': _hex(s.r, s.g, s.b), 'pct': (s.fraction * 100).round()},
        ],
        'androidEmulatorReference': '#B41332 51% #794633 34% #C78CA0 15% (ms=110)',
      };
      step('extractPalette sintética', swatches.isNotEmpty, report['palette']);
      final noFaceWatch = Stopwatch()..start();
      final noFace = await engine.analyzeFaceImage(synthetic);
      report['noFace'] = {'status': noFace.status.name, 'ms': noFaceWatch.elapsedMilliseconds, 'androidEmulatorReference': 'noFace ms=83'};
      step('analyzeFaceImage sin cara', noFace.status == FaceImageStatus.noFace, noFace.status.name);
    } on Object catch (e) {
      step('paleta sintética', false, e);
    }

    // El simulador no tiene cámara: start() tiene que fallar con un error
    // ordenado, sin colgar ni romper la app.
    try {
      final info = await engine.start().timeout(const Duration(seconds: 20));
      report['start'] = {'result': 'started', 'info': info.toString()};
      final stats = await engine.getStats();
      report['startStats'] = stats.toString();
      await engine.stop();
      step('start sin cámara', true, 'arrancó (inesperado en simulador)');
    } on MakeupEngineException catch (e) {
      report['start'] = {'result': 'error', 'code': e.code, 'message': e.message};
      step('start sin cámara', true, 'error ordenado ${e.code}');
    } on TimeoutException {
      report['start'] = {'result': 'timeout'};
      step('start sin cámara', false, 'timeout 20 s');
    } on Object catch (e) {
      report['start'] = {'result': 'exception', 'error': e.toString()};
      step('start sin cámara', false, e);
    }

    try {
      final bench = await engine.runBenchmark();
      report['benchmark'] = bench.map((b) => b.toString()).toList();
    } on Object catch (e) {
      report['benchmark'] = 'no disponible: $e';
    }
  });

  testWidgets('bloqueo de la app: local_auth en un equipo sin código', (tester) async {
    // En la corrida anterior la app quedó en "App locked" con el botón
    // apagado: authenticate() no volvía. Se mide cada llamada con timeout.
    final auth = LocalAuthentication();
    Future<String> probe(Future<Object?> Function() call) async {
      final watch = Stopwatch()..start();
      try {
        final value = await call().timeout(const Duration(seconds: 15));
        return '$value (${watch.elapsedMilliseconds} ms)';
      } on TimeoutException {
        return 'TIMEOUT 15 s';
      } on LocalAuthException catch (e) {
        return 'LocalAuthException ${e.code.name}: ${e.description} (${watch.elapsedMilliseconds} ms)';
      } on Object catch (e) {
        return 'error $e';
      }
    }

    final lock = <String, String>{
      'isDeviceSupported': await probe(auth.isDeviceSupported),
      'canCheckBiometrics': await probe(() => auth.canCheckBiometrics),
      'getAvailableBiometrics': await probe(auth.getAvailableBiometrics),
      'authenticate(local_auth)': await probe(
        () => auth.authenticate(localizedReason: 'Simulación', persistAcrossBackgrounding: true),
      ),
      'LocalAuthAuthenticator.authenticate': await probe(() => LocalAuthAuthenticator().authenticate('Simulación')),
    };
    report['appLock'] = lock;
    lock.forEach((k, v) => debugPrint('SIMLOCK $k = $v'));
    step('bloqueo: authenticate vuelve sin código', !(lock['LocalAuthAuthenticator.authenticate'] ?? '').startsWith('TIMEOUT'),
        lock['LocalAuthAuthenticator.authenticate']);
  });

  testWidgets('recorrido de la app', (tester) async {
    // Bloqueo apagado para poder recorrer (su prueba es la de arriba).
    await FileAppLockStore().write(false);
    // Cuenta local (sin AI_SERVER_URL): se crea antes y se cierra la sesión
    // para pasar por el login como una persona.
    await AppServices.ready;
    final failure = await AppServices.auth.signUp(
      email: _email,
      password: _password,
      profile: UserProfile(name: 'Simulador', birthDate: DateTime(1995, 5, 5), age: 31, dni: '30123456'),
    );
    step('alta de cuenta local', failure == null, failure);
    await AppServices.auth.signOut();

    final startup = Stopwatch()..start();
    app.main();
    await tester.pump();
    await settleFor(tester, const Duration(milliseconds: 400));
    await shot('01_splash');

    final atLogin = await pumpUntil(tester, () => byTypeName('LoginScreen').evaluate().isNotEmpty, seconds: 40);
    report['splashToLoginMs'] = startup.elapsedMilliseconds;
    step('splash → login', atLogin, '${startup.elapsedMilliseconds} ms (debug)');
    await settleFor(tester, const Duration(seconds: 1));
    await shot('02_login');
    if (!atLogin) return;

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), _email);
    await tester.enterText(fields.at(1), _password);
    await tester.pump();
    await shot('03_login_completo');
    // El teclado tapa el botón: se cierra y se lleva el botón a la vista.
    FocusManager.instance.primaryFocus?.unfocus();
    await settleFor(tester, const Duration(seconds: 1));
    await tester.ensureVisible(find.byType(ElevatedButton).first);
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton).first);
    final atCatalog = await pumpUntil(tester, () => byTypeName('LookCover').evaluate().isNotEmpty, seconds: 30);
    step('login → catálogo', atCatalog);
    await settleFor(tester, const Duration(seconds: 2));
    await shot('04_catalogo');
    if (!atCatalog) return;

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await settleFor(tester, const Duration(seconds: 1));
    await shot('05_catalogo_scroll');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await settleFor(tester, const Duration(seconds: 1));

    // Filtro: abre el espejo con el motor; en el simulador no hay cámara.
    try {
      await tester.tap(byTypeName('LookCover').first);
      await settleFor(tester, const Duration(seconds: 6));
      await shot('06_filtro_sin_camara');
      final errorText = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().take(40).toList();
      report['filterScreenTexts'] = errorText;
      step('abrir filtro', true, byTypeName('TestFilterView').evaluate().isNotEmpty ? 'TestFilterView montada' : 'otra pantalla');
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      await navigator.maybePop();
      await settleFor(tester, const Duration(seconds: 2));
      await shot('07_vuelta_al_catalogo');
    } on Object catch (e) {
      step('abrir filtro', false, e);
    }

    // Pestañas inferiores, si las hay.
    final navItems = [
      ...find.byType(NavigationDestination).evaluate(),
      ...find.byType(BottomNavigationBar).evaluate(),
    ];
    report['bottomNav'] = navItems.length;
    if (find.byType(NavigationDestination).evaluate().isNotEmpty) {
      final count = find.byType(NavigationDestination).evaluate().length;
      for (var i = 0; i < count; i++) {
        try {
          await tester.tap(find.byType(NavigationDestination).at(i));
          await settleFor(tester, const Duration(seconds: 2));
          await shot('08_pestana_$i');
        } on Object catch (e) {
          step('pestaña $i', false, e);
        }
      }
    }

    // Tema noche.
    try {
      AppServices.theme.setMode(ThemeMode.dark);
      await settleFor(tester, const Duration(seconds: 1));
      await shot('09_noche');
    } on Object catch (e) {
      step('tema noche', false, e);
    }

    report['steps'] = steps;
    binding.reportData = {...?binding.reportData, 'report': jsonDecode(jsonEncode(report, toEncodable: (o) => o.toString()))};
  });

  tearDownAll(() {
    report['steps'] = steps;
    binding.reportData = {...?binding.reportData, 'report': jsonDecode(jsonEncode(report, toEncodable: (o) => o.toString()))};
  });
}

Map<String, Object?> _region(FaceImageRegion r) => r.valid
    ? {'L': _round(r.l), 'a': _round(r.a), 'b': _round(r.b), 'n': r.samples, 'cov': _round(r.coverage)}
    : {'valid': false};

double _round(double v) => (v * 1000).roundToDouble() / 1000;

String _hex(double r, double g, double b) {
  String c(double v) => (v.clamp(0, 1) * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${c(r)}${c(g)}${c(b)}'.toUpperCase();
}

Future<Uint8List> _toPng(Uint8List encoded) async {
  final codec = await ui.instantiateImageCodec(encoded);
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  if (data == null) throw StateError('no se pudo pasar a PNG');
  return data.buffer.asUint8List();
}

Future<Uint8List> _crop(Uint8List encoded, ui.Rect rect) async {
  final codec = await ui.instantiateImageCodec(encoded);
  final frame = await codec.getNextFrame();
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(frame.image, rect, ui.Rect.fromLTWH(0, 0, rect.width, rect.height), ui.Paint());
  final image = await recorder.endRecording().toImage(rect.width.round(), rect.height.round());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  frame.image.dispose();
  codec.dispose();
  if (data == null) throw StateError('sin PNG');
  return data.buffer.asUint8List();
}

Future<Uint8List> _syntheticPalette() async {
  const w = 600, h = 400;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(const ui.Rect.fromLTWH(0, 0, w + 0.0, h + 0.0), ui.Paint()..color = const ui.Color(0xFFFFFFFF));
  // Franja de colores en el centro (60 % del ancho): 50 / 35 / 15.
  const left = 120.0, width = 360.0, top = 100.0, height = 200.0;
  canvas.drawRect(const ui.Rect.fromLTWH(left, top, width * 0.50, height), ui.Paint()..color = const ui.Color(0xFFB41432));
  canvas.drawRect(const ui.Rect.fromLTWH(left + width * 0.50, top, width * 0.35, height), ui.Paint()..color = const ui.Color(0xFF784632));
  canvas.drawRect(const ui.Rect.fromLTWH(left + width * 0.85, top, width * 0.15, height), ui.Paint()..color = const ui.Color(0xFFC88CA0));
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) throw StateError('sin PNG');
  return data.buffer.asUint8List();
}
