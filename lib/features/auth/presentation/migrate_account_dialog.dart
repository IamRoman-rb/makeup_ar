import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/features/auth/domain/dni.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

/// Lo que la persona completó para pasar su cuenta local al servidor.
typedef MigrationInput = ({String? newPassword, String? dni, DateTime? birthDate});

/// Pide lo que le falta a una cuenta local para pasar al servidor
/// ([MigrationNeeds]): una contraseña que cumpla la regla nueva y, en cuentas
/// de antes del DNI, el DNI y la fecha de nacimiento. null si cancela.
class MigrateAccountDialog extends StatefulWidget {
  const MigrateAccountDialog({super.key, required this.needs});

  final MigrationNeeds needs;

  @override
  State<MigrateAccountDialog> createState() => _MigrateAccountDialogState();
}

class _MigrateAccountDialogState extends State<MigrateAccountDialog> {
  final _password = TextEditingController();
  final _dni = TextEditingController();
  DateTime? _birthDate;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _dni.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  void _submit(AppLocalizations l10n) {
    final needs = widget.needs;
    final password = _password.text.trim();
    if (needs.newPassword && !AuthRules.isStrongEnough(password)) {
      setState(() => _error = l10n.authErrorWeakPassword(AuthRules.minPasswordLength));
      return;
    }
    final dni = needs.identity ? Dni.tryParse(_dni.text) : null;
    if (needs.identity && dni == null) {
      setState(() => _error = l10n.authErrorInvalidDni);
      return;
    }
    final birthDate = _birthDate;
    if (needs.identity && birthDate == null) {
      setState(() => _error = l10n.authErrorMissingBirthDate);
      return;
    }
    Navigator.pop<MigrationInput>(context, (
      newPassword: needs.newPassword ? password : null,
      dni: dni?.digits,
      birthDate: needs.identity ? birthDate : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final needs = widget.needs;
    final birthDate = _birthDate;
    final error = _error;
    return AlertDialog(
      key: const ValueKey('migrate-dialog'),
      title: Text(l10n.migrateTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.migrateBody, style: GoogleFonts.inter(color: context.colors.ink, height: 1.4)),
            if (needs.newPassword) ...[
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('migrate-password'),
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.migrateNewPassword(AuthRules.minPasswordLength),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                    tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
            ],
            if (needs.identity) ...[
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('migrate-dni'),
                controller: _dni,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.dniLabel, hintText: '12.345.678'),
              ),
              const SizedBox(height: 12),
              InkWell(
                key: const ValueKey('migrate-birth-date'),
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
            ],
            if (error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(error, key: const ValueKey('migrate-error'), style: GoogleFonts.inter(color: context.colors.danger)),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop<MigrationInput>(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('migrate-submit'),
          onPressed: () => _submit(l10n),
          child: Text(l10n.migrateSubmit),
        ),
      ],
    );
  }
}
