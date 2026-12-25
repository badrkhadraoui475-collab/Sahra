import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n_helpers.dart';
import '../../core/routing/route_args.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/bidi.dart';
import '../../core/utils/error_messages.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/content_text.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../models/chat_message.dart';
import '../../models/event.dart';
import '../../providers/assistant_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/tickets_provider.dart';
import '../../services/recommendation_service.dart';

/// Assistant IA (Gemini) : conversation en streaming, recommandations
/// cliquables tirées du catalogue réel.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    if (preset == null && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final text = preset ?? _input.text;
    final events = context.read<EventsProvider>();
    final favorites = context.read<FavoritesProvider>();
    final tickets = context.read<TicketsProvider>();
    final booked = tickets.bookedEventIds
        .map(events.byId)
        .whereType<Event>()
        .toList();
    final profile = RecommendationService.buildProfile(
      booked: booked,
      liked: favorites.favorites,
      viewed: events.viewedEvents,
    );
    context.read<AssistantProvider>().send(
      text,
      languageCode: Localizations.localeOf(context).languageCode,
      favoriteCategories: RecommendationService.topCategories(profile),
    );
    _input.clear();
    _formKey.currentState?.reset();
  }

  void _retry(String replyId) {
    final prompt = context.read<AssistantProvider>().takeFailedPrompt(replyId);
    if (prompt != null) _send(prompt);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assistant = context.watch<AssistantProvider>();
    final online = context.watch<ConnectivityProvider>().isOnline;
    final messages = assistant.messages;
    if (messages.length != _lastCount || assistant.sending) {
      _lastCount = messages.length;
      _scrollToEnd();
    }

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(l10n.assistantTitle),
        actions: [
          if (!assistant.isEmpty)
            IconButton(
              tooltip: l10n.assistantReset,
              onPressed: assistant.sending ? null : assistant.reset,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: assistant.isEmpty
                ? _Intro(onSuggestion: online ? _send : null)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return _MessageBubble(
                        message: message,
                        error: assistant.errorOf(message.id),
                        onRetry: assistant.sending || !online
                            ? null
                            : () => _retry(message.id),
                      );
                    },
                  ),
          ),
          if (!online)
            Container(
              width: double.infinity,
              color: context.colors.errorContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                l10n.assistantOffline,
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onErrorContainer,
                ),
              ),
            ),
          _Composer(
            formKey: _formKey,
            controller: _input,
            enabled: online && !assistant.sending,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onSuggestion});

  final ValueChanged<String>? onSuggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final suggestions = [
      l10n.assistantSuggestion1,
      l10n.assistantSuggestion2,
      l10n.assistantSuggestion3,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        const Center(child: SahraLottie('assistant', size: 150)),
        const SizedBox(height: 8),
        Text(
          l10n.assistantIntroTitle,
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.assistantIntroBody,
          textAlign: TextAlign.center,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        for (final suggestion in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              onPressed: onSuggestion == null
                  ? null
                  : () => onSuggestion!(suggestion),
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: Text(suggestion),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.assistantPoweredBy,
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.error,
    required this.onRetry,
  });

  final ChatMessage message;
  final Object? error;

  /// `null` pendant l'envoi d'un autre message ou hors ligne : bouton inactif.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUser = message.role == ChatRole.user;
    final scheme = context.colors;
    const radius = Radius.circular(18);
    const tight = Radius.circular(6);

    Widget content;
    if (message.isError) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            describeAssistantError(l10n, error ?? Exception()),
            style: context.text.bodyMedium?.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l10n.commonRetry),
          ),
        ],
      );
    } else if (message.isStreaming && message.text.isEmpty) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SahraLottie('assistant', size: 28),
          const SizedBox(width: 8),
          Text(
            l10n.assistantThinking,
            style: context.text.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    } else {
      content = SelectableText(
        message.text,
        textDirection: contentDirection(context, message.text),
        style: context.text.bodyLarge?.copyWith(
          color: isUser ? scheme.onPrimary : scheme.onSurface,
        ),
      );
    }

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: message.isError
                    ? scheme.errorContainer
                    : isUser
                    ? scheme.primary
                    : scheme.surface,
                borderRadius: BorderRadiusDirectional.only(
                  topStart: radius,
                  topEnd: radius,
                  bottomStart: isUser ? radius : tight,
                  bottomEnd: isUser ? tight : radius,
                ),
              ),
              child: content,
            ),
            if (message.eventIds.isNotEmpty)
              _RecommendedEvents(
                eventIds: message.eventIds,
                messageId: message.id,
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _RecommendedEvents extends StatelessWidget {
  const _RecommendedEvents({required this.eventIds, required this.messageId});

  final List<String> eventIds;
  final String messageId;

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventsProvider>();
    final language = Localizations.localeOf(context).languageCode;
    final found = eventIds.map(events.byId).whereType<Event>().toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final event in found)
          ActionChip(
            avatar: Icon(categoryIcon(event.category), size: 18),
            // Sans points de suspension, une puce coupe le début d'un titre
            // arabe trop long.
            label: ContentText(
              event.titleIn(language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: () => Navigator.of(context).pushNamed(
              Routes.eventDetails,
              arguments: EventDetailsArgs(
                event: event,
                heroTag: 'chat-$messageId-${event.id}',
              ),
            ),
          ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.formKey,
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final validators = Validators.of(context);
    return Material(
      color: context.colors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
          child: Form(
            key: formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    enabled: enabled,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onFieldSubmitted: (_) => onSend(),
                    decoration: InputDecoration(
                      hintText: l10n.assistantInputHint,
                      fillColor: context.colors.surfaceContainer,
                    ),
                    validator: validators.maxLength(500, isRequired: true),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: IconButton.filled(
                    tooltip: l10n.assistantSend,
                    onPressed: enabled ? onSend : null,
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
