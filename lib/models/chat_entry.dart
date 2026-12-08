/// Represents a single Q&A knowledge entry loaded from `data.json`.
class KnowledgeEntry {
  final String input;
  final List<String> responses;

  const KnowledgeEntry({
    required this.input,
    required this.responses,
  });

  factory KnowledgeEntry.fromJson(Map<String, dynamic> json) {
    final rawInput = json['input']?.toString() ?? '';
    final rawResponses = json['response'];

    final List<String> parsedResponses;
    if (rawResponses is List) {
      parsedResponses = rawResponses
          .map((item) => item.toString())
          .where((text) => text.isNotEmpty)
          .toList();
    } else if (rawResponses != null) {
      parsedResponses = [rawResponses.toString()];
    } else {
      parsedResponses = const [];
    }

    return KnowledgeEntry(
      input: rawInput,
      responses: parsedResponses,
    );
  }
}

/// Represents a chat message displayed in the conversation list.
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? sourceLabel;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.sourceLabel,
  });
}

/// Result returned by the chatbot engine (PHP API or local JSON).
class ChatbotReply {
  final String text;
  final String? sourceLabel;
  final bool isFallback;

  const ChatbotReply({
    required this.text,
    required this.sourceLabel,
    required this.isFallback,
  });
}
