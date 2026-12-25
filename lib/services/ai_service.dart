import '../core/config/app_config.dart';
import '../models/chat_message.dart';
import 'api_client.dart';

typedef AssistantReply = ({String text, List<String> eventIds});

/// Échange déjà affiché, renvoyé avec chaque question.
typedef ChatTurn = ({ChatRole role, String text});

/// Assistant conversationnel (IA générative) : Gemini, appelé par notre
/// serveur (Cloud Function `assistant`).
///
/// La clé Gemini reste sur le serveur, qui ajoute aussi les consignes et le
/// catalogue du moment : le modèle ne recommande que des événements réels. Il
/// les signale avec `[[event:ID]]`, que l'application transforme en cartes
/// cliquables.
class AiService {
  AiService(this._api);

  final ApiClient _api;

  /// Réponse à [message], diffusée morceau par morceau (streaming). Le serveur
  /// ne garde rien : les échanges précédents ([history]) partent avec chaque
  /// question.
  Stream<String> reply({
    required String message,
    required List<ChatTurn> history,
    required String languageCode,
    required List<String> favoriteCategories,
  }) async* {
    final events = _api.postStream(AppConfig.assistantUrl, {
      'message': message,
      'history': [
        for (final turn in history) {'role': turn.role.name, 'text': turn.text},
      ],
      'language': languageCode,
      'favoriteCategories': favoriteCategories,
    });
    await for (final event in events) {
      if (event['error'] case final String code) {
        throw ApiException(ApiErrorType.server, serverCode: code);
      }
      if (event['text'] case final String text) yield text;
      if (event['done'] == true) return;
    }
    // Le serveur termine toujours par `done` : la réponse a été coupée.
    throw const ApiException(ApiErrorType.network);
  }

  static final _eventTag = RegExp(r'\[\[event:([A-Za-z0-9_-]+)\]\]');
  static final _partialTag = RegExp(r'\[\[[^\]]*\]?$');

  /// Sépare le texte affiché des identifiants d'événements recommandés.
  /// Une balise encore incomplète pendant le streaming est masquée.
  static AssistantReply parseReply(String raw) {
    final ids = <String>[];
    for (final match in _eventTag.allMatches(raw)) {
      final id = match.group(1)!;
      if (!ids.contains(id)) ids.add(id);
    }
    final text = raw
        .replaceAll(_eventTag, '')
        .replaceAll(_partialTag, '')
        .replaceAll('**', '')
        .replaceAll(RegExp(r'[ \t]+\n'), '\n')
        .replaceAll(RegExp(r' {2,}'), ' ')
        // « derby [[event:x]]. » laisse un espace avant le point.
        .replaceAllMapped(RegExp(r' +([.,])'), (match) => match.group(1)!)
        .trim();
    return (text: text, eventIds: ids);
  }
}
