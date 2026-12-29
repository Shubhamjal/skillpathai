class AIContextManager {
  final Map<String, dynamic> _studentContext = {};

  final List<Map<String, String>> _recentMessages = [];

  static const int maxConversationMessages = 20;

  /// Returns a copy of the current student context.
  Map<String, dynamic> get studentContext {
    return Map<String, dynamic>.from(_studentContext);
  }

  /// Returns recent conversation messages.
  List<Map<String, String>> get recentMessages {
    return List<Map<String, String>>.from(_recentMessages);
  }

  /// Adds or updates student information.
  void updateStudentContext(
      Map<String, dynamic> context,
      ) {
    _studentContext.addAll(context);
  }

  /// Updates a single student detail.
  void updateStudentDetail(
      String key,
      dynamic value,
      ) {
    if (key.trim().isEmpty) return;

    _studentContext[key] = value;
  }

  /// Removes a student detail.
  void removeStudentDetail(String key) {
    _studentContext.remove(key);
  }

  /// Clears all student information from active context.
  void clearStudentContext() {
    _studentContext.clear();
  }

  /// Adds a conversation message.
  void addMessage({
    required String role,
    required String content,
  }) {
    if (content.trim().isEmpty) return;

    _recentMessages.add({
      'role': role,
      'content': content.trim(),
    });

    _trimConversation();
  }

  /// Keeps only the most recent conversation messages.
  void _trimConversation() {
    while (_recentMessages.length >
        maxConversationMessages) {
      _recentMessages.removeAt(0);
    }
  }

  /// Returns conversation messages for AI requests.
  List<Map<String, String>> getConversationContext() {
    return recentMessages;
  }

  /// Returns formatted student information.
  String getFormattedStudentContext() {
    if (_studentContext.isEmpty) {
      return 'No student profile information available.';
    }

    return _studentContext.entries
        .map(
          (entry) => '${entry.key}: ${entry.value}',
    )
        .join('\n');
  }

  /// Clears active conversation history.
  void clearConversation() {
    _recentMessages.clear();
  }

  /// Clears conversation and student context.
  void reset() {
    _recentMessages.clear();
    _studentContext.clear();
  }
}