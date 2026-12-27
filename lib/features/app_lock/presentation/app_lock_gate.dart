import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import 'app_lock_controller.dart';

/// Da acceso al bloqueo a las pantallas de abajo (la cámara lo busca con
/// [maybeOf] para cerrarse si la app se bloquea; sin scope, en tests y
/// arneses, no hay compuerta).
class AppLockScope extends InheritedNotifier<AppLockController> {
  const AppLockScope({super.key, required AppLockController controller, required super.child})
      : super(notifier: controller);

  AppLockController get controller => notifier!;

  /// Sin registrar dependencia: se puede llamar desde initState.
  static AppLockScope? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<AppLockScope>();
}

/// Va en el `builder` del MaterialApp: tapa toda la app mientras está
/// bloqueada y avisa al controlador de las pausas del ciclo de vida.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.controller, required this.child});

  final AppLockController controller;
  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  late final AppLifecycleListener _lifecycle;

  /// Último bloqueo para el que ya se abrió el diálogo solo.
  int _promptedFor = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: widget.controller.didPause, onResume: widget.controller.didResume);
    widget.controller.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onChanged());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    final controller = widget.controller;
    if (controller.takeNotConfiguredNotice()) {
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l10n.appLockNotConfigured)));
      }
    }
    setState(() {});
    // El diálogo se abre solo una vez por bloqueo; si se cancela, queda el
    // botón. Con la app en segundo plano espera a que vuelva.
    if (controller.locked && _promptedFor != controller.lockCount && !controller.authenticating) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) return;
      _promptedFor = controller.lockCount;
      unawaited(_unlock());
    }
  }

  Future<void> _unlock() async {
    final l10n = AppLocalizations.of(context);
    await widget.controller.unlock(l10n?.appLockReason ?? 'Unlock');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = widget.controller;
    return AppLockScope(
      controller: controller,
      child: Stack(
        children: [
          // Debajo sigue montada (la navegación no se pierde), pero sin foco
          // ni lectores de pantalla mientras está tapada.
          ExcludeSemantics(
            excluding: controller.locked,
            child: TickerMode(enabled: !controller.locked, child: widget.child),
          ),
          if (controller.locked)
            Positioned.fill(
              child: AppLockScreen(
                title: l10n?.appLockTitle ?? 'App locked',
                message: l10n?.appLockMessage ?? '',
                unlockLabel: l10n?.appLockUnlock ?? 'Unlock',
                busy: controller.authenticating,
                onUnlock: () => unawaited(_unlock()),
              ),
            ),
        ],
      ),
    );
  }
}

/// La pantalla que tapa la app bloqueada.
class AppLockScreen extends StatelessWidget {
  const AppLockScreen({
    super.key,
    required this.title,
    required this.message,
    required this.unlockLabel,
    required this.onUnlock,
    this.busy = false,
  });

  final String title;
  final String message;
  final String unlockLabel;
  final VoidCallback onUnlock;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Pantalla de entrada de la marca, no un aviso de error: con un candado y
    // "App bloqueada" la prueba en iPhone (2026-12-27) creía que la app
    // andaba mal.
    return Material(
      key: const ValueKey('app-lock-screen'),
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.asset('assets/app_icon.jpg', width: 88, height: 88, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ExcludeSemantics(
                    child: Text(
                      'GLAMUR',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: colors.goldText,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.bold, color: colors.ink),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 15, height: 1.4, color: colors.muted),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('app-lock-unlock'),
                      onPressed: busy ? null : onUnlock,
                      icon: const Icon(Icons.face_retouching_natural),
                      label: Text(unlockLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
