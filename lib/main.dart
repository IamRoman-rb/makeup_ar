import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_services.dart';
import 'l10n/app_localizations.dart';
import 'package:ar_makeup_app/features/age_guard/data/engine_age_estimator.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_gate.dart';
import 'package:ar_makeup_app/features/auth/presentation/splash_screen.dart';
import 'shared/theme/app_theme.dart';
import 'startup_trace.dart';

void main() {
  // En release no se escribe nada en logcat/consola: los mensajes de error
  // pueden traer ids o rutas internas. Profile y debug siguen logueando
  // (STARTUP, COACH, TRACK: protocolos de medición del E20).
  if (kReleaseMode) debugPrint = _silentDebugPrint;
  StartupTrace.start();
  // Las fuentes vienen en assets/google_fonts/: sin pedidos a Google (ni la IP
  // del teléfono) y sin depender de la red para el primer frame.
  GoogleFonts.config.allowRuntimeFetching = false;
  final binding = WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_thirdPartyLicenses);
  // La base local y la sesión arrancan en paralelo con el splash, que las
  // espera (AppServices.ready) antes de navegar: el primer frame no espera a
  // la base (docs/ar_engine/STARTUP.md).
  runApp(const ARMakeupApp());
  unawaited(AppServices.ready.catchError((Object _) {}));
  binding.waitUntilFirstFrameRasterized.then((_) => StartupTrace.mark('first_frame'));
}

void _silentDebugPrint(String? message, {int? wrapWidth}) {}

/// Licencias que no vienen de un paquete de pub (las de los paquetes las
/// junta Flutter solo): los modelos y la malla de MediaPipe que van dentro
/// del motor (packages/makeup_engine/third_party). Se ven en Perfil >
/// Privacidad y datos > Licencias de terceros. El estimador de edad
/// (AGE_GUARD.md) se entrena con FairFace (CC BY 4.0): la atribución aparece
/// solo si la app trae el modelo.
Stream<LicenseEntry> _thirdPartyLicenses() async* {
  final apache = await rootBundle.loadString('assets/legal/apache-2.0.txt');
  yield LicenseEntryWithLineBreaks(const ['MediaPipe (Face Landmarker, Face Geometry)'], apache);
  // Fuentes empaquetadas (google_fonts solo trae su propia licencia).
  yield LicenseEntryWithLineBreaks(const ['Inter (font)'], await rootBundle.loadString('assets/google_fonts/OFL-Inter.txt'));
  yield LicenseEntryWithLineBreaks(
    const ['Playfair Display (font)'],
    await rootBundle.loadString('assets/google_fonts/OFL-PlayfairDisplay.txt'),
  );
  if (await EngineAgeEstimator().isAvailable()) {
    yield LicenseEntryWithLineBreaks(const ['FairFace (age estimator training data)'], _fairFaceAttribution);
  }
}

const _fairFaceAttribution =
    'The age estimator was trained by the app developer with the FairFace dataset: '
    'K. Kärkkäinen and J. Joo, "FairFace: Face Attribute Dataset for Balanced Race, Gender, and Age '
    'for Bias Measurement and Mitigation", WACV 2021 (https://github.com/joojs/fairface). '
    'FairFace is licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). '
    'The model is a derived work; no dataset images are included in the app.';

class ARMakeupApp extends StatefulWidget {
  const ARMakeupApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) {
    _ARMakeupAppState? state = context.findAncestorStateOfType<_ARMakeupAppState>();
    state?.setLocale(newLocale);
  }

  @override
  State<ARMakeupApp> createState() => _ARMakeupAppState();
}

class _ARMakeupAppState extends State<ARMakeupApp> {
  Locale? _locale;

  /// Al volver a primer plano, el VIP se refresca si hace rato que no (lo
  /// pudieron haber comprado fuera de la app mientras tanto).
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(AppServices.onResumed().catchError((Object _) {})));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Cambiar de modo reconstruye solo el MaterialApp: la navegación sigue.
    return ListenableBuilder(
      listenable: AppServices.theme,
      builder: (context, home) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: AppServices.theme.mode,
        // Pantallas sin AppBar (catálogo, perfil): la barra de estado sigue
        // al modo; las que tienen AppBar la fijan desde appBarTheme.
        // El bloqueo con el bloqueo del teléfono tapa toda la navegación.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayFor(Theme.of(context).brightness),
          child: AppLockGate(controller: AppServices.appLock, child: child ?? const SizedBox.shrink()),
        ),
        home: home,
      ),
      child: const SplashScreen(),
    );
  }
}