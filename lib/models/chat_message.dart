enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.eventIds = const [],
    this.isError = false,
    this.isStreaming = false,
  });

  final String id;
  final ChatRole role;
  final String text;

  /// Événements recommandés par l'assistant (balises `[[event:ID]]`).
  final List<String> eventIds;
  final bool isError;
  final bool isStreaming;

  ChatMessage copyWith({
    String? text,
    List<String>? eventIds,
    bool? isError,
    bool? isStreaming,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      text: text ?? this.text,
      eventIds: eventIds ?? this.eventIds,
      isError: isError ?? this.isError,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
