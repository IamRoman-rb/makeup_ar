import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/presentation/auth_messages.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/presentation/complete_identity_screen.dart';
import 'package:ar_makeup_app/features/auth/presentation/forgot_password_screen.dart';
import 'package:ar_makeup_app/features/auth/presentation/migrate_account_dialog.dart';
import 'package:ar_makeup_app/features/auth/presentation/signup_screen.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // La sesión se cerró sola (venció o era de la versión solo local).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !AppServices.takeSessionReset()) return;
      final l10n = AppLocalizations.of(context);
      if (l10n == null) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.authSessionReset, style: GoogleFonts.inter())));
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      final email = _emailController.text;
      final password = _passwordController.text.trim();
      var failure = await AppServices.auth.signIn(email: email, password: password);
      if (!mounted) return;
      if (failure == AuthFailure.migrationRequired) {
        failure = await _migrate(email, password);
        if (!mounted) return;
        // Canceló el diálogo: se queda en el login, sin mensaje.
        if (failure == null && AppServices.auth.currentUser == null) return;
      }
      if (failure != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authFailureText(l10n, failure), style: GoogleFonts.inter())),
        );
        return;
      }
      final user = AppServices.auth.currentUser;
      if (user == null) return;
      unawaited(AppServices.afterSignIn(user.id));
      // Cuentas locales sin fecha de nacimiento: primero la completan.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => homeFor(user)),
      );
    } catch (e) {
      // Error inesperado de la base (no una contraseña mala).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loginError('$e'), style: GoogleFonts.inter())),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// "¿Olvidaste tu contraseña?": si la cambia, entra directo con la nueva.
  Future<void> _forgotPassword() async {
    final done = await Navigator.push<PasswordResetDone>(
      context,
      MaterialPageRoute(builder: (_) => ForgotPasswordScreen(initialEmail: _emailController.text)),
    );
    if (done == null || !mounted) return;
    _emailController.text = done.email;
    _passwordController.text = done.password;
    await _login();
  }

  /// Cuenta local de antes del servidor: pide lo que falte y la pasa al
  /// servidor con el mismo id. null si salió bien o si canceló.
  Future<AuthFailure?> _migrate(String email, String password) async {
    final migration = AppServices.accountMigration;
    if (migration == null) return AuthFailure.unavailable;
    final needs = await migration.needsFor(email: email, password: password);
    if (needs == null) return AuthFailure.wrongCredentials;
    if (!mounted) return null;
    final input = await showDialog<MigrationInput>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MigrateAccountDialog(needs: needs),
    );
    if (input == null) return null;
    return migration.migrate(
      email: email,
      password: password,
      newPassword: input.newPassword,
      birthDate: input.birthDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              Text(
                'GLAMUR',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: context.colors.goldText, // Dorado para texto (contraste)
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 50),
              Text(
                l10n.welcomeBack,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: context.colors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.loginSubtitle,
                style: GoogleFonts.inter(fontSize: 14, color: context.colors.muted),
              ),
              const SizedBox(height: 40),

              // Email Field
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: l10n.emailOrUser,
                  hintStyle: GoogleFonts.inter(color: context.colors.muted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
                ),
              ),
              const SizedBox(height: 20),

              // Password Field
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: l10n.password,
                  hintStyle: GoogleFonts.inter(color: context.colors.muted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.divider)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.colors.ink)),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: context.colors.muted),
                    tooltip: _obscurePassword ? l10n.showPassword : l10n.hidePassword,
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey('login-forgot-password'),
                  onPressed: _isLoading ? null : _forgotPassword,
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.ink,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: Text(
                    l10n.forgotPassword,
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.ink, decoration: TextDecoration.underline),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Login Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.ink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: context.colors.onInk)
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.logIn, style: GoogleFonts.inter(color: context.colors.onInk, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(width: 10),
                      Icon(Icons.arrow_forward, color: context.colors.onInk, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Footer
              // Wrap: con letra grande, "Regístrate" baja a la línea siguiente.
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(l10n.noAccount, style: GoogleFonts.inter(color: context.colors.muted)),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpScreen())),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.ink,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: Text(
                      l10n.signUp,
                      style: GoogleFonts.inter(color: context.colors.ink, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}