import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import 'app_lock_controller.dart';

/// Textos que la cámara necesita para su propio bloqueo; los arma la
/// compuerta con el idioma de la app.
final class AppLockTexts {
  const AppLockTexts({required this.cameraReason, required this.cameraLocked, required this.unlock});

  final String cameraReason;
  final String cameraLocked;
  final String unlock;

  @override
  bool operator ==(Object other) =>
      other is AppLockTexts &&
      other.cameraReason == cameraReason &&
      other.cameraLocked == cameraLocked &&
      other.unlock == unlock;

  @override
  int get hashCode => Object.hash(cameraReason, cameraLocked, unlock);
}

/// Da acceso al bloqueo a las pantallas de abajo (la cámara lo busca con
/// [maybeOf]; sin scope, en tests y arneses, no hay compuerta).
class AppLockScope extends InheritedNotifier<AppLockController> {
  const AppLockScope({super.key, required AppLockController controller, required this.texts, required super.child})
      : super(notifier: controller);

  final AppLockTexts texts;

  AppLockController get controller => notifier!;

  /// Sin registrar dependencia: se puede llamar desde initState.
  static AppLockScope? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<AppLockScope>();

  @override
  bool updateShouldNotify(AppLockScope oldWidget) =>
      super.updateShouldNotify(oldWidget) || texts != oldWidget.texts;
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
    final texts = AppLockTexts(
      cameraReason: l10n?.appLockCameraReason ?? 'Unlock to open the camera',
      cameraLocked: l10n?.appLockCameraLocked ?? 'The camera is locked.',
      unlock: l10n?.appLockUnlock ?? 'Unlock',
    );
    final controller = widget.controller;
    return AppLockScope(
      controller: controller,
      texts: texts,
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
                unlockLabel: texts.unlock,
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
    final textTheme = Theme.of(context).textTheme;
    return Material(
      key: const ValueKey('app-lock-screen'),
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 56, color: context.colors.goldText),
                const SizedBox(height: 16),
                Semantics(header: true, child: Text(title, style: textTheme.headlineSmall, textAlign: TextAlign.center)),
                const SizedBox(height: 12),
                Text(message, style: textTheme.bodyLarge, textAlign: TextAlign.center),
                const SizedBox(height: 32),
                FilledButton.icon(
                  key: const ValueKey('app-lock-unlock'),
                  onPressed: busy ? null : onUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(unlockLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
