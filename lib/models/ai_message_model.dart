enum AIMessageRole { user, assistant, system }

enum AIMessageStatus { sending, sent, failed }

class AIMessageModel {
  final String id;
  final String content;
  final AIMessageRole role;
  final DateTime timestamp;
  final AIMessageStatus status;

  const AIMessageModel({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
    this.status = AIMessageStatus.sent,
  });

  bool get isUser => role == AIMessageRole.user;

  bool get isAssistant => role == AIMessageRole.assistant;

  bool get isSystem => role == AIMessageRole.system;

  AIMessageModel copyWith({
    String? id,
    String? content,
    AIMessageRole? role,
    DateTime? timestamp,
    AIMessageStatus? status,
  }) {
    return AIMessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'role': role.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
    };
  }

  factory AIMessageModel.fromJson(Map<String, dynamic> json) {
    return AIMessageModel(
      id: json['id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      role: AIMessageRole.values.firstWhere(
        (value) => value.name == json['role'],
        orElse: () => AIMessageRole.user,
      ),
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      status: AIMessageStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => AIMessageStatus.sent,
      ),
    );
  }
}
