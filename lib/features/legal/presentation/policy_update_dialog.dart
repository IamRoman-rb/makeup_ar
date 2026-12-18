import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../domain/legal_document.dart';
import '../domain/legal_info.dart';
import '../domain/policy_consent.dart';
import 'legal_document_screen.dart';

/// Cambió la versión de los términos y la política: la persona los puede
/// leer y tiene que aceptar para seguir, con una casilla para los términos y
/// otra para la política, sin marcar (Ley 25.326, art. 5). No se cierra con
/// atrás ni tocando afuera. Aceptar guarda en el servidor la versión con la fecha y la hora
/// ([onAccept]; null si salió bien).
Future<void> showPolicyUpdateDialog(
  BuildContext context, {
  required LegalInfo info,
  required Future<PolicyConsentFailure?> Function() onAccept,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PolicyUpdateDialog(info: info, onAccept: onAccept),
  );
}

class PolicyUpdateDialog extends StatefulWidget {
  const PolicyUpdateDialog({super.key, required this.info, required this.onAccept});

  final LegalInfo info;
  final Future<PolicyConsentFailure?> Function() onAccept;

  @override
  State<PolicyUpdateDialog> createState() => _PolicyUpdateDialogState();
}

class _PolicyUpdateDialogState extends State<PolicyUpdateDialog> {
  bool _busy = false;
  bool _failed = false;
  bool _terms = false;
  bool _privacy = false;

  Future<void> _accept() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final failure = await widget.onAccept();
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  void _open(LegalDocumentKind kind) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LegalDocumentScreen(kind: kind, info: widget.info)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        key: const ValueKey('policy-update'),
        title: Text(l10n.policyUpdateTitle, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: colors.ink)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.policyUpdateBody(widget.info.policyVersion.trim()), style: GoogleFonts.inter(color: colors.muted, height: 1.5)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => _open(LegalDocumentKind.terms),
                style: TextButton.styleFrom(foregroundColor: colors.ink, minimumSize: const Size(48, 48)),
                child: Text(l10n.termsOfService, style: const TextStyle(decoration: TextDecoration.underline)),
              ),
              TextButton(
                onPressed: () => _open(LegalDocumentKind.privacy),
                style: TextButton.styleFrom(foregroundColor: colors.ink, minimumSize: const Size(48, 48)),
                child: Text(l10n.privacyPolicy, style: const TextStyle(decoration: TextDecoration.underline)),
              ),
              CheckboxListTile(
                key: const ValueKey('policy-update-terms'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: colors.ink,
                value: _terms,
                onChanged: _busy ? null : (value) => setState(() => _terms = value ?? false),
                title: Text(l10n.signupAcceptTerms, style: GoogleFonts.inter(fontSize: 13, color: colors.ink)),
              ),
              CheckboxListTile(
                key: const ValueKey('policy-update-privacy'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: colors.ink,
                value: _privacy,
                onChanged: _busy ? null : (value) => setState(() => _privacy = value ?? false),
                title: Text(l10n.signupAcceptPrivacy, style: GoogleFonts.inter(fontSize: 13, color: colors.ink)),
              ),
              if (_failed) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.policyUpdateError,
                    key: const ValueKey('policy-update-error'),
                    style: GoogleFonts.inter(color: colors.danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const ValueKey('policy-update-accept'),
            onPressed: _busy || !_terms || !_privacy ? null : _accept,
            style: FilledButton.styleFrom(backgroundColor: colors.ink, foregroundColor: colors.onInk, minimumSize: const Size(48, 48)),
            child: _busy
                ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: colors.onInk))
                : Text(l10n.policyUpdateAccept),
          ),
        ],
      ),
    );
  }
}
