import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/presentation/auth_messages.dart';
import 'package:ar_makeup_app/features/auth/presentation/login_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

/// Pantalla de entrada para una cuenta con sesión: la que falta completar
/// (cuentas locales sin fecha de nacimiento) o el catálogo.
Widget homeFor(AppUser user) => user.needsIdentity ? const CompleteIdentityScreen() : const CatalogScreen();

/// Cuentas locales sin fecha de nacimiento: no entran hasta completarla (la
/// edad mínima sale de ahí).
class CompleteIdentityScreen extends StatefulWidget {
  const CompleteIdentityScreen({
    super.key,
    this.legalInfo = const LegalInfo.fromEnvironment(),
    this.clock = DateTime.now,
  });

  final LegalInfo legalInfo;
  final DateTime Function() clock;

  @override
  State<CompleteIdentityScreen> createState() => _CompleteIdentityScreenState();
}

class _CompleteIdentityScreenState extends State<CompleteIdentityScreen> {
  DateTime? _birthDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _birthDate = AppServices.auth.currentUser?.profile.birthDate;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: widget.clock(),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  void _show(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    final birthDate = _birthDate;
    if (birthDate == null) {
      _show(l10n.fillRequiredFields);
      return;
    }
    final minimumAge = widget.legalInfo.minimumAge;
    if (AgePolicy.check(birthDate: birthDate, now: widget.clock(), minimumAge: minimumAge) == AgeCheck.underMinimum) {
      _show(l10n.signupUnderMinimumAge(minimumAge));
      return;
    }
    setState(() => _saving = true);
    try {
      final failure = await AppServices.auth.completeIdentity(birthDate: birthDate);
      if (!mounted) return;
      if (failure != null) {
        _show(authFailureText(l10n, failure));
        return;
      }
      await Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => const CatalogScreen()));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _signOut() async {
    await AppServices.auth.signOut();
    if (!mounted) return;
    await Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final birthDate = _birthDate;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.completeIdentityTitle), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.completeIdentityBody, style: GoogleFonts.inter(color: context.colors.ink, height: 1.4)),
            const SizedBox(height: 24),
            InkWell(
              key: const ValueKey('complete-birth-date'),
              onTap: _pickDate,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: l10n.dob, suffixIcon: const Icon(Icons.calendar_today, size: 18)),
                  child: Text(
                    birthDate == null ? 'dd/mm/yyyy' : DateFormat('dd/MM/yyyy').format(birthDate),
                    style: GoogleFonts.inter(color: birthDate == null ? context.colors.muted : context.colors.ink),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.ink,
                  foregroundColor: context.colors.onInk,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _saving
                    ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: context.colors.onInk))
                    : Text(l10n.completeIdentitySave),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : _signOut,
              child: Text(l10n.completeIdentitySignOut, style: TextStyle(color: context.colors.ink)),
            ),
          ],
        ),
      ),
    );
  }
}
