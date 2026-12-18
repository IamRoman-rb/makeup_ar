import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/data/account_deletion.dart';
import 'package:ar_makeup_app/features/auth/presentation/auth_messages.dart';
import 'package:ar_makeup_app/features/auth/presentation/login_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';
import 'package:ar_makeup_app/shared/platform/app_store_policy.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool _deleting = false;

  /// Sin servidor no hay mail de recuperación: se cambia con la actual.
  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final passwords = await showDialog<({String current, String next})>(
      context: context,
      builder: (_) => const ChangePasswordDialog(),
    );
    if (passwords == null) return;
    final failure = await AppServices.auth.changePassword(current: passwords.current, next: passwords.next);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(failure == null ? l10n.passwordChanged : authFailureText(l10n, failure), style: GoogleFonts.inter()),
    ));
  }

  Future<void> _deleteAccountConfirmation() async {
    // Con cuentas en el servidor, borrar pide la contraseña (la verifica el
    // servidor).
    final askPassword = AppServices.accountsOnServer;
    final user = AppServices.auth.currentUser;
    // VIP vigente: se avisa que deja de funcionar (términos, "VIP").
    final vipUntil = !isAppStoreIOS && user != null && user.isPremiumAt(DateTime.now()) ? user.premiumUntil : null;
    final confirmed = await showDialog<({String? password})>(
      context: context,
      builder: (_) => DeleteAccountDialog(askPassword: askPassword, vipUntil: vipUntil),
    );
    if (confirmed == null) return;
    await _performAccountDeletion(password: confirmed.password);
  }

  /// Cuenta (servidor y base) y fotos (AccountDeletion). Si algo falla no se
  /// borró nada y se avisa; si queda algún archivo, la cuenta igual se borró
  /// y se dice qué quedó.
  Future<void> _performAccountDeletion({String? password}) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final result = await AppServices.accountDeletion().run(password: password);
    if (!mounted) return;
    setState(() => _deleting = false);
    switch (result) {
      case AccountDeletionResult.failed:
        messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountError)));
      case AccountDeletionResult.wrongPassword:
        messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountWrongPassword)));
      case AccountDeletionResult.offline:
        messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountOffline)));
      case AccountDeletionResult.deleted || AccountDeletionResult.deletedWithLeftovers || AccountDeletionResult.notSignedIn:
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
        if (result == AccountDeletionResult.deletedWithLeftovers) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountPartial)));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppServices.auth.currentUser;
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final sectionTitle = GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: colors.ink);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSettings)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SECCIÓN: SEGURIDAD
            Text(l10n.security, style: sectionTitle),
            const SizedBox(height: 15),

            _InfoRow(label: l10n.email, value: user?.email ?? 'No email'),
            const Divider(height: 30),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.changePassword, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: colors.ink)),
              subtitle: Text(l10n.changePasswordDesc, style: GoogleFonts.inter(fontSize: 12, color: colors.muted)),
              trailing: OutlinedButton(onPressed: _changePassword, child: Text(l10n.changeBtn)),
            ),
            const Divider(height: 30),
            const AppLockSwitch(),
            // Sin sección de notificaciones: la app no manda notificaciones ni
            // mails, y unos interruptores que no hacen nada serían engañosos.
            const SizedBox(height: 40),

            // SECCIÓN: APARIENCIA (modo día/noche, guardado en el teléfono)
            Text(l10n.appearance, style: sectionTitle),
            const SizedBox(height: 6),
            Text(l10n.appearanceDesc, style: GoogleFonts.inter(fontSize: 13, color: colors.muted)),
            const SizedBox(height: 15),
            const ThemeModeSelector(),
            const SizedBox(height: 50),

            // SECCIÓN: PELIGRO
            Text(l10n.dangerZone, style: sectionTitle.copyWith(color: colors.danger)),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.dangerSurface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: colors.danger.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.deleteAccount, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: colors.danger)),
                  const SizedBox(height: 10),
                  Text(
                    l10n.deleteAccountDesc,
                    // danger sobre dangerSurface: ≥ 4,5:1 en los dos modos (app_colors_test).
                    style: GoogleFonts.inter(fontSize: 13, color: colors.danger, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _deleting ? null : _deleteAccountConfirmation,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.danger,
                        side: BorderSide(color: colors.danger.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: Text(l10n.deleteMyAccountBtn, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

/// Prende o apaga el bloqueo con el bloqueo del teléfono (feature app_lock).
/// Apagarlo pide el desbloqueo; prenderlo no.
class AppLockSwitch extends StatelessWidget {
  const AppLockSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final lock = AppServices.appLock;
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) => SwitchListTile(
        key: const ValueKey('app-lock-switch'),
        contentPadding: EdgeInsets.zero,
        value: lock.enabled,
        onChanged: lock.authenticating
            ? null
            : (value) => lock.setEnabled(value, reason: l10n.appLockDisableReason),
        title: Text(l10n.appLockSetting, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: colors.ink)),
        subtitle: Text(l10n.appLockSettingDesc, style: GoogleFonts.inter(fontSize: 12, color: colors.muted)),
      ),
    );
  }
}

/// Sistema / Día / Noche. Cambia el modo en el acto y lo guarda en el
/// teléfono (ThemeController).
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = AppServices.theme;
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<ThemeMode>(
          key: const ValueKey('theme-mode'),
          // Sin íconos: con ellos, a 360 dp "Sistema" se parte en dos renglones.
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
            ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
            ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
          ],
          selected: {theme.mode},
          onSelectionChanged: (selection) => theme.setMode(selection.first),
        ),
      ),
    );
  }
}

/// Pide la contraseña actual y la nueva. Devuelve las dos, o null si se
/// canceló. La validación (largo, que la actual sea correcta) la hace el
/// repositorio.
class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n.changePassword, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('current-password'),
            controller: _current,
            obscureText: true,
            decoration: InputDecoration(labelText: l10n.currentPassword),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('new-password'),
            controller: _next,
            obscureText: true,
            decoration: InputDecoration(labelText: l10n.newPassword),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel, style: GoogleFonts.inter(color: colors.muted)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, (current: _current.text.trim(), next: _next.text.trim())),
          child: Text(l10n.changeBtn),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Wrap en lugar de Row con elipsis: con letra grande el valor baja a la
    // línea siguiente y se lee entero (antes quedaba "…").
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 15,
      runSpacing: 4,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 15, color: colors.muted)),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: colors.ink),
        ),
      ],
    );
  }
}

/// Confirmación del borrado de la cuenta. Con [askPassword] (cuentas en el
/// servidor) pide la contraseña; devuelve null si cancela.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.askPassword, this.vipUntil});

  final bool askPassword;

  /// Vencimiento del VIP vigente; null sin VIP. Sin enlace a la web: la app
  /// no lleva a pagar ni a gestionar el pago (políticas de las tiendas).
  final DateTime? vipUntil;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n.deleteAccount, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: colors.danger)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.askPassword ? l10n.deleteAccountServerDesc : l10n.deleteAccountDesc,
              style: GoogleFonts.inter(color: colors.muted, height: 1.5),
            ),
            if (widget.vipUntil case final until?) ...[
              const SizedBox(height: 12),
              Text(
                l10n.deleteAccountVipWarning(
                    MaterialLocalizations.of(context).formatMediumDate(until)),
                key: const ValueKey('delete-vip-warning'),
                style: GoogleFonts.inter(color: colors.ink, fontWeight: FontWeight.w600, height: 1.5),
              ),
            ],
            if (widget.askPassword) ...[
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('delete-password'),
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  helperText: l10n.deleteAccountPasswordHint,
                  helperMaxLines: 2,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel, style: GoogleFonts.inter(color: colors.muted)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ListenableBuilder(
          listenable: _password,
          builder: (context, _) => ElevatedButton(
            key: const ValueKey('delete-confirm'),
            style: ElevatedButton.styleFrom(backgroundColor: colors.danger, foregroundColor: colors.dangerSurface),
            onPressed: widget.askPassword && _password.text.isEmpty
                ? null
                : () => Navigator.of(context).pop<({String? password})>((password: widget.askPassword ? _password.text : null)),
            child: Text(l10n.deleteAccount, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}
