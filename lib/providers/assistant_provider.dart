import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/ai_service.dart';

/// Conversation avec l'assistant Gemini (gardée entre les onglets).
class AssistantProvider extends ChangeNotifier {
  AssistantProvider(this._ai);

  final AiService _ai;
  final List<ChatMessage> _messages = [];
  final Map<String, Object> _errors = {};

  /// Échanges aboutis (texte brut de Gemini, balises comprises), renvoyés
  /// avec chaque nouvelle question.
  List<ChatTurn> _history = const [];
  String? _historyLanguage;
  bool _sending = false;
  int _counter = 0;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get sending => _sending;
  bool get isEmpty => _messages.isEmpty;

  Object? errorOf(String messageId) => _errors[messageId];

  String _nextId() => '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

  Future<void> send(
    String text, {
    required String languageCode,
    required List<String> favoriteCategories,
  }) async {
    final message = text.trim();
    if (_sending || message.isEmpty) return;

    // Autre langue : on repart d'un historique vide.
    if (_historyLanguage != languageCode) {
      _history = const [];
      _historyLanguage = languageCode;
    }

    _messages.add(
      ChatMessage(id: _nextId(), role: ChatRole.user, text: message),
    );
    final replyId = _nextId();
    _messages.add(
      ChatMessage(
        id: replyId,
        role: ChatRole.assistant,
        text: '',
        isStreaming: true,
      ),
    );
    _sending = true;
    notifyListeners();

    final buffer = StringBuffer();
    try {
      final chunks = _ai.reply(
        message: message,
        history: _history,
        languageCode: languageCode,
        favoriteCategories: favoriteCategories,
      );
      await for (final chunk in chunks) {
        buffer.write(chunk);
        final reply = AiService.parseReply(buffer.toString());
        _update(
          replyId,
          (current) =>
              current.copyWith(text: reply.text, eventIds: reply.eventIds),
        );
        notifyListeners();
      }
      final reply = AiService.parseReply(buffer.toString());
      final updated = _update(
        replyId,
        (current) => current.copyWith(
          text: reply.text.isEmpty ? '…' : reply.text,
          eventIds: reply.eventIds,
          isStreaming: false,
        ),
      );
      // Ni réponse vide (refusée par le serveur dans un historique), ni échange
      // d'une conversation effacée entre-temps (déconnexion).
      if (updated && buffer.toString().trim().isNotEmpty) {
        _history = [
          ..._history,
          (role: ChatRole.user, text: message),
          (role: ChatRole.assistant, text: buffer.toString()),
        ];
      }
    } catch (error) {
      debugPrint('Assistant : $error');
      _errors[replyId] = error;
      _update(
        replyId,
        (current) => current.copyWith(isStreaming: false, isError: true),
      );
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  /// Retire une réponse en erreur avec sa question, et renvoie celle-ci pour
  /// un nouvel essai. `null`, sans rien retirer, pendant l'envoi d'un autre
  /// message : [send] ignorerait la question et elle serait perdue.
  String? takeFailedPrompt(String replyId) {
    if (_sending) return null;
    // Chaque réponse suit sa question.
    final index = _messages.indexWhere((message) => message.id == replyId);
    if (index < 1 || !_messages[index].isError) return null;
    final prompt = _messages[index - 1].text;
    _messages.removeRange(index - 1, index + 1);
    _errors.remove(replyId);
    notifyListeners();
    return prompt;
  }

  void reset() {
    _messages.clear();
    _errors.clear();
    _history = const [];
    notifyListeners();
  }

  /// `false` si le message n'existe plus (conversation effacée).
  bool _update(String id, ChatMessage Function(ChatMessage) change) {
    final index = _messages.indexWhere((message) => message.id == id);
    if (index < 0) return false;
    _messages[index] = change(_messages[index]);
    return true;
  }
}
