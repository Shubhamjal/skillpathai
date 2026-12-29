import 'ai_message_model.dart';

class AIConversationModel {
  final String id;
  final String title;
  final List<AIMessageModel> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AIConversationModel({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  int get messageCount => messages.length;

  AIMessageModel? get lastMessage {
    if (messages.isEmpty) return null;

    return messages.last;
  }

  String get preview {
    final message = lastMessage;

    if (message == null) {
      return 'No messages yet';
    }

    return message.content.length > 80
        ? '${message.content.substring(0, 80)}...'
        : message.content;
  }

  AIConversationModel copyWith({
    String? id,
    String? title,
    List<AIMessageModel>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AIConversationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((message) => message.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AIConversationModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final messages = rawMessages is List
        ? rawMessages
              .whereType<Map>()
              .map(
                (message) =>
                    AIMessageModel.fromJson(Map<String, dynamic>.from(message)),
              )
              .toList()
        : <AIMessageModel>[];

    final now = DateTime.now();
    return AIConversationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Conversation',
      messages: messages,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? now,
    );
  }
}
