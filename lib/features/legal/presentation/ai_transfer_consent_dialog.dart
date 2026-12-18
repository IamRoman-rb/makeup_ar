import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app_services.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/theme/app_colors.dart';
import '../domain/ai_transfer_consent.dart';
import '../domain/policy_consent.dart';

/// Antes de la primera pregunta a Guíame: si la cuenta no dio el
/// consentimiento para mandar las preguntas a Anthropic (EE.UU.), lo pide.
/// true si lo tiene (o si no hay servidor que lo registre: sin servidor no
/// hay IA). Sin red no se puede comprobar: false con un aviso.
Future<bool> ensureAiTransferConsent(BuildContext context) async {
  final consent = AppServices.aiTransferConsent;
  if (consent == null || AppServices.aiTransferGranted) return true;
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (await consent.status() == AiTransferStatus.granted) {
      AppServices.aiTransferGranted = true;
      return true;
    }
  } on PolicyConsentException {
    messenger.showSnackBar(SnackBar(content: Text(l10n.aiConsentError)));
    return false;
  }
  if (!context.mounted) return false;
  final granted = await showDialog<bool>(
    context: context,
    builder: (_) => AiTransferConsentDialog(onGrant: () => consent.grant(AppServices.legalInfo.policyVersion)),
  );
  if (granted == true) AppServices.aiTransferGranted = true;
  return granted == true;
}

/// Explica qué se manda, a quién y que es opcional. La casilla empieza sin
/// marcar y "Aceptar" no se habilita hasta marcarla. Devuelve true si quedó
/// registrado en el servidor.
class AiTransferConsentDialog extends StatefulWidget {
  const AiTransferConsentDialog({super.key, required this.onGrant});

  /// Lo registra en el servidor; lanza [PolicyConsentException] si falla.
  final Future<void> Function() onGrant;

  @override
  State<AiTransferConsentDialog> createState() => _AiTransferConsentDialogState();
}

class _AiTransferConsentDialogState extends State<AiTransferConsentDialog> {
  bool _checked = false;
  bool _busy = false;
  bool _failed = false;

  Future<void> _accept() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onGrant();
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return AlertDialog(
      key: const ValueKey('ai-consent'),
      title: Text(l10n.aiConsentTitle, style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, color: colors.ink)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.aiConsentBody, style: GoogleFonts.inter(color: colors.ink, height: 1.5)),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('ai-consent-check'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: colors.ink,
              value: _checked,
              onChanged: _busy ? null : (value) => setState(() => _checked = value ?? false),
              title: Text(l10n.aiConsentCheckbox, style: GoogleFonts.inter(fontSize: 13, color: colors.ink)),
            ),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: Text(l10n.aiConsentError, style: GoogleFonts.inter(color: colors.danger, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('ai-consent-decline'),
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: colors.ink, minimumSize: const Size(48, 48)),
          child: Text(l10n.aiConsentDecline),
        ),
        FilledButton(
          key: const ValueKey('ai-consent-accept'),
          onPressed: _busy || !_checked ? null : _accept,
          style: FilledButton.styleFrom(backgroundColor: colors.ink, foregroundColor: colors.onInk, minimumSize: const Size(48, 48)),
          child: _busy
              ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: colors.onInk))
              : Text(l10n.aiConsentAccept),
        ),
      ],
    );
  }
}

/// Perfil > Privacidad y datos: ver y cambiar el consentimiento de Guíame.
/// Apagarlo lo retira en el servidor; prenderlo pide el mismo consentimiento
/// que la primera vez.
class AiTransferConsentTile extends StatefulWidget {
  const AiTransferConsentTile({super.key, required this.consent});

  final IAiTransferConsent consent;

  @override
  State<AiTransferConsentTile> createState() => _AiTransferConsentTileState();
}

class _AiTransferConsentTileState extends State<AiTransferConsentTile> {
  /// null mientras carga o si no se pudo leer.
  bool? _granted;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    bool? granted;
    try {
      granted = await widget.consent.status() == AiTransferStatus.granted;
      AppServices.aiTransferGranted = granted;
    } on PolicyConsentException {
      granted = null;
    }
    if (mounted) {
      setState(() {
        _granted = granted;
        _busy = false;
      });
    }
  }

  Future<void> _change(bool value) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (value) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AiTransferConsentDialog(onGrant: () => widget.consent.grant(AppServices.legalInfo.policyVersion)),
      );
      if (ok != true || !mounted) return;
      AppServices.aiTransferGranted = true;
      setState(() => _granted = true);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.consent.withdraw();
      AppServices.aiTransferGranted = false;
      if (!mounted) return;
      setState(() => _granted = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.privacyAiConsentWithdrawn)));
    } on PolicyConsentException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.aiConsentError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final granted = _granted;
    return SwitchListTile(
      key: const ValueKey('privacy-ai-consent'),
      contentPadding: EdgeInsets.zero,
      value: granted ?? false,
      onChanged: _busy || granted == null ? null : _change,
      title: Text(l10n.privacyAiConsentLabel, style: GoogleFonts.inter(color: context.colors.ink, fontWeight: FontWeight.w600)),
      subtitle: Text(granted == null && !_busy ? l10n.aiConsentError : l10n.privacyAiConsentDesc,
          style: GoogleFonts.inter(color: context.colors.muted, height: 1.4)),
    );
  }
}
