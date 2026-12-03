import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/theme/app_colors.dart';

import '../domain/coach_assistant.dart';

/// Panel de la guía con IA: la persona escribe o dice una pregunta, la IA
/// (Claude, a través del servidor) responde y la respuesta se muestra y se
/// dice en voz alta ([onReply]). Va en un bottom sheet sobre la cámara.
///
/// La conversación ([conversation]) la guarda la pantalla de la guía, así no
/// se pierde al cerrar y volver a abrir el panel. Claude recibe el look
/// ([look]) y lo que midió la guía en ese momento ([state]); nunca imágenes.
class CoachAskSheet extends StatefulWidget {
  const CoachAskSheet({
    super.key,
    required this.assistant,
    required this.conversation,
    required this.locale,
    required this.look,
    required this.state,
    required this.onReply,
    required this.onStopSpeaking,
    this.listener,
    this.micPermission,
    this.onOpenPaywall,
  });

  final ICoachAssistant assistant;
  final List<CoachChatMessage> conversation;
  final String locale;
  final Map<String, Object?> look;
  final Map<String, Object?> Function() state;
  final void Function(String reply) onReply;

  /// Calla la voz de la guía antes de escuchar (si no, el micrófono la oye).
  final VoidCallback onStopSpeaking;

  /// Sin [listener] (iOS por ahora) solo se escribe.
  final ICoachListener? listener;
  final ICoachMicPermission? micPermission;
  final Future<void> Function()? onOpenPaywall;

  @override
  State<CoachAskSheet> createState() => _CoachAskSheetState();
}

class _CoachAskSheetState extends State<CoachAskSheet> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  bool _listening = false;
  bool _needsVip = false;
  String? _notice;
  int? _leftToday;

  @override
  void dispose() {
    if (_listening) unawaited(widget.listener?.cancel());
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (_sending || text.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final question = text.length > CoachChatLimits.maxQuestionLength
        ? text.substring(0, CoachChatLimits.maxQuestionLength)
        : text;
    widget.conversation.add(CoachChatMessage.user(question));
    _input.clear();
    setState(() {
      _sending = true;
      _notice = null;
    });
    _scrollToEnd();
    final answer = await widget.assistant.ask(
      locale: widget.locale,
      look: widget.look,
      state: widget.state(),
      messages: List.unmodifiable(widget.conversation),
    );
    final reply = answer.reply;
    if (!mounted) {
      // Se cerró el panel mientras esperaba: la respuesta (ya cobrada en el
      // cupo) queda en la conversación para la próxima vez y se dice igual.
      if (reply != null) {
        widget.conversation.add(CoachChatMessage.assistant(reply));
        widget.onReply(reply);
      } else {
        widget.conversation.removeLast();
      }
      return;
    }
    setState(() {
      _sending = false;
      if (reply != null) {
        widget.conversation.add(CoachChatMessage.assistant(reply));
        _leftToday = answer.leftToday;
      } else {
        // La pregunta no se respondió: sale de la conversación y vuelve al
        // campo para reintentar.
        widget.conversation.removeLast();
        _input.text = question;
        final failure = answer.failure ?? CoachAskFailure.invalid;
        _needsVip = failure == CoachAskFailure.notVip;
        _notice = _failureText(l10n, failure);
        if (failure == CoachAskFailure.quotaExhausted) _leftToday = 0;
      }
    });
    _scrollToEnd();
    if (reply != null) widget.onReply(reply);
  }

  String _failureText(AppLocalizations l10n, CoachAskFailure failure) => switch (failure) {
        CoachAskFailure.notVip => l10n.coachAskNeedVip,
        CoachAskFailure.quotaExhausted => l10n.coachAskQuota,
        CoachAskFailure.offline => l10n.coachAskOffline,
        CoachAskFailure.unavailable => l10n.coachAskUnavailable,
        CoachAskFailure.refused => l10n.coachAskRefused,
        CoachAskFailure.unauthenticated || CoachAskFailure.invalid => l10n.coachAskError,
      };

  /// Micrófono: explica antes de pedir el permiso, escucha y manda lo dicho.
  Future<void> _listen() async {
    final listener = widget.listener;
    if (listener == null || _sending) return;
    if (_listening) {
      await listener.cancel();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (!await _ensureMicPermission(l10n) || !mounted) return;
    widget.onStopSpeaking();
    setState(() {
      _listening = true;
      _notice = null;
    });
    final heard = await listener.listen(locale: widget.locale);
    if (!mounted) return;
    setState(() => _listening = false);
    final text = heard.text;
    switch (heard.status) {
      case CoachListenStatus.ok when text != null:
        _input.text = text;
        await _send();
      case CoachListenStatus.canceled:
        break;
      case CoachListenStatus.noPermission:
        setState(() => _notice = l10n.coachMicDenied);
      case CoachListenStatus.network:
        setState(() => _notice = l10n.coachMicNetwork);
      case CoachListenStatus.unavailable:
        setState(() => _notice = l10n.coachMicUnavailable);
      case CoachListenStatus.ok ||
            CoachListenStatus.noMatch ||
            CoachListenStatus.busy ||
            CoachListenStatus.error:
        setState(() => _notice = l10n.coachMicNoMatch);
    }
  }

  Future<bool> _ensureMicPermission(AppLocalizations l10n) async {
    final permission = widget.micPermission;
    if (permission == null) return true;
    final status = await permission.status();
    if (status == MicAccess.granted) return true;
    if (status == MicAccess.permanentlyDenied || !mounted) {
      if (mounted) setState(() => _notice = l10n.coachMicDenied);
      return false;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const ValueKey('coach-mic-explain'),
        content: Text(l10n.coachMicPermission),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.studioCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.aiContinue)),
        ],
      ),
    );
    if (accepted != true) return false;
    final granted = await permission.request() == MicAccess.granted;
    if (!granted && mounted) setState(() => _notice = l10n.coachMicDenied);
    return granted;
  }

  Future<void> _openPaywall() async {
    final open = widget.onOpenPaywall;
    if (open == null) return;
    await open();
    if (mounted) setState(() => _needsVip = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final notice = _notice;
    final left = _leftToday;
    final busy = _sending || _listening;
    return Padding(
      // Sube con el teclado.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Semantics(header: true, child: Text(l10n.coachAskTitle, style: theme.textTheme.titleMedium)),
              ),
              Flexible(
                child: ListView(
                  controller: _scroll,
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    if (widget.conversation.isEmpty)
                      Text(l10n.coachAskIntro, style: theme.textTheme.bodyMedium?.copyWith(color: context.colors.muted)),
                    for (final message in widget.conversation)
                      _Bubble(
                        message: message,
                        label: message.fromUser ? l10n.coachAskYou : l10n.coachAskAi,
                      ),
                    if (_sending)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                            const SizedBox(width: 8),
                            Text(l10n.coachAskThinking),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (notice != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(notice, key: const ValueKey('coach-ask-notice')),
                  ),
                ),
              if (_needsVip && widget.onOpenPaywall != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: FilledButton.icon(
                    key: const ValueKey('coach-ask-vip'),
                    onPressed: _openPaywall,
                    icon: const Icon(Icons.workspace_premium),
                    label: Text(l10n.becomeVip),
                  ),
                ),
              if (left != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(l10n.coachAskLeft(left), style: theme.textTheme.bodySmall),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                child: Row(
                  children: [
                    if (widget.listener != null)
                      IconButton(
                        key: const ValueKey('coach-ask-mic'),
                        tooltip: _listening ? l10n.coachAskStopListening : l10n.coachAskListen,
                        onPressed: _sending ? null : _listen,
                        icon: Icon(_listening ? Icons.stop_circle_outlined : Icons.mic_none),
                      ),
                    Expanded(
                      child: TextField(
                        key: const ValueKey('coach-ask-input'),
                        controller: _input,
                        enabled: !busy,
                        maxLength: CoachChatLimits.maxQuestionLength,
                        minLines: 1,
                        maxLines: 3,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => unawaited(_send()),
                        decoration: InputDecoration(
                          hintText: _listening ? l10n.coachAskListening : l10n.coachAskHint,
                          counterText: '',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('coach-ask-send'),
                      tooltip: l10n.coachAskSend,
                      onPressed: busy ? null : _send,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.label});

  final CoachChatMessage message;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final mine = message.fromUser;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        label: label,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: const BoxConstraints(maxWidth: 320),
          decoration: BoxDecoration(
            color: mine ? colors.primaryContainer : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            message.text,
            style: TextStyle(color: mine ? colors.onPrimaryContainer : colors.onSurface),
          ),
        ),
      ),
    );
  }
}
