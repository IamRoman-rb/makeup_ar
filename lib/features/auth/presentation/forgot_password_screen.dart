import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_reset.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

/// La contraseña se cambió: el login entra con estos datos.
final class PasswordResetDone {
  const PasswordResetDone({required this.email, required this.password});

  final String email;
  final String password;
}

/// "¿Olvidaste tu contraseña?": 1) email → el servidor manda un código de 6
/// números; 2) código + contraseña nueva. Al terminar vuelve al login con
/// [PasswordResetDone]. Lo mismo se puede hacer desde la web.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = '', this.reset});

  final String initialEmail;

  /// Inyectable para tests; por defecto, el de [AppServices.passwordReset]
  /// (null sin servidor de cuentas).
  final IPasswordReset? reset;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail.trim());
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final IPasswordReset? _reset = widget.reset ?? AppServices.passwordReset;

  bool _codeStep = false;
  bool _busy = false;
  bool _obscure = true;

  /// Aviso de arriba (código enviado / reenviado).
  String? _notice;

  /// Error del último intento (debajo del formulario, leído por TalkBack).
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String _failureText(AppLocalizations l10n, PasswordResetFailure failure) => switch (failure) {
        PasswordResetFailure.invalidEmail => l10n.authErrorInvalidEmail,
        PasswordResetFailure.weakPassword => l10n.authErrorWeakPassword(AuthRules.minPasswordLength),
        PasswordResetFailure.malformedCode => l10n.forgotPasswordMalformedCode,
        PasswordResetFailure.invalidCode => l10n.forgotPasswordInvalidCode,
        PasswordResetFailure.rateLimited => l10n.authErrorRateLimited,
        PasswordResetFailure.offline => l10n.authErrorOffline,
        PasswordResetFailure.unavailable => l10n.forgotPasswordUnavailable,
      };

  Future<void> _requestCode({bool resend = false}) async {
    final reset = _reset;
    if (reset == null || _busy) return;
    final l10n = AppLocalizations.of(context)!;
    final email = AuthRules.normalizeEmail(_email.text);
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await reset.requestCode(email: email, locale: Localizations.localeOf(context).languageCode);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (failure != null) {
        _error = _failureText(l10n, failure);
        return;
      }
      _codeStep = true;
      _notice = resend ? l10n.forgotPasswordResent : l10n.forgotPasswordCodeSent(email);
    });
  }

  Future<void> _changePassword() async {
    final reset = _reset;
    if (reset == null || _busy) return;
    final l10n = AppLocalizations.of(context)!;
    if (_password.text != _confirm.text) {
      setState(() => _error = l10n.forgotPasswordMismatch);
      return;
    }
    final email = AuthRules.normalizeEmail(_email.text);
    final password = _password.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await reset.resetPassword(email: email, code: _code.text, newPassword: password);
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _busy = false;
        _error = _failureText(l10n, failure);
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.forgotPasswordDone, style: GoogleFonts.inter())));
    Navigator.pop(context, PasswordResetDone(email: email, password: password));
  }

  void _useOtherEmail() {
    setState(() {
      _codeStep = false;
      _notice = null;
      _error = null;
      _code.clear();
    });
  }

  InputDecoration _decoration(String label, {Widget? suffix}) => InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: context.colors.muted),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
        suffixIcon: suffix,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notice = _notice;
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: context.colors.ink),
        title: Text(
          l10n.forgotPasswordTitle,
          style: GoogleFonts.playfairDisplay(color: context.colors.ink, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: _reset == null
              ? Text(
                  l10n.forgotPasswordNoServer,
                  key: const ValueKey('forgot-no-server'),
                  style: GoogleFonts.inter(fontSize: 15, color: context.colors.muted, height: 1.5),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      notice ?? l10n.forgotPasswordIntro,
                      key: const ValueKey('forgot-notice'),
                      style: GoogleFonts.inter(fontSize: 15, color: context.colors.muted, height: 1.5),
                    ),
                    const SizedBox(height: 30),
                    TextField(
                      controller: _email,
                      enabled: !_codeStep && !_busy,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _requestCode(),
                      decoration: _decoration(l10n.emailOrUser),
                    ),
                    if (_codeStep) ...[
                      const SizedBox(height: 20),
                      TextField(
                        key: const ValueKey('forgot-code'),
                        controller: _code,
                        enabled: !_busy,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                        decoration: _decoration(l10n.forgotPasswordCode),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        key: const ValueKey('forgot-password'),
                        controller: _password,
                        enabled: !_busy,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: _decoration(
                          l10n.forgotPasswordNewPassword,
                          suffix: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: context.colors.muted),
                            tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        key: const ValueKey('forgot-confirm'),
                        controller: _confirm,
                        enabled: !_busy,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _changePassword(),
                        decoration: _decoration(l10n.forgotPasswordConfirm),
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: 20),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          key: const ValueKey('forgot-error'),
                          style: GoogleFonts.inter(fontSize: 14, color: context.colors.danger, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _busy ? null : (_codeStep ? _changePassword : _requestCode),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.ink,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: _busy
                            ? CircularProgressIndicator(color: context.colors.onInk)
                            : Text(
                                _codeStep ? l10n.forgotPasswordChange : l10n.forgotPasswordSendCode,
                                style: GoogleFonts.inter(color: context.colors.onInk, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                    if (_codeStep) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _busy ? null : () => _requestCode(resend: true),
                        style: TextButton.styleFrom(foregroundColor: context.colors.ink, minimumSize: const Size(48, 48)),
                        child: Text(l10n.forgotPasswordResend, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                      ),
                      TextButton(
                        onPressed: _busy ? null : _useOtherEmail,
                        style: TextButton.styleFrom(foregroundColor: context.colors.ink, minimumSize: const Size(48, 48)),
                        child: Text(l10n.forgotPasswordOtherEmail, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
