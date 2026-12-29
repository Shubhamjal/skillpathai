import 'dart:convert';

import 'ai_client.dart';
import 'ai_config.dart';
import 'ai_context_manager.dart';
import 'ai_prompt_manager.dart';

class AIService {
  final AIClient _client;
  final AIContextManager contextManager;

  AIService({
    AIClient? client,
    AIContextManager? contextManager,
  })  : _client = client ?? AIClient(),
        contextManager = contextManager ?? AIContextManager();

  bool _disposed = false;

  void startNewConversation() {
    contextManager.clearConversation();
  }

  Future<String> sendMessage(
      String message, {
        AITaskType task = AITaskType.general,
        Map<String, dynamic>? studentContext,
      }) async {
    final userMessage = message.trim();

    if (userMessage.isEmpty) {
      throw Exception('Message cannot be empty.');
    }

    if (studentContext != null) {
      contextManager.updateStudentContext(studentContext);
    }

    final systemPrompt = AIPromptManager.getSystemPrompt(
      task: task,
      studentContext: contextManager.studentContext,
    );

    final messages = <Map<String, String>>[
      {
        'role': 'system',
        'content': systemPrompt,
      },
      ...contextManager.getConversationContext(),
      {
        'role': 'user',
        'content': userMessage,
      },
    ];

    final response = await _client.sendMessage(
      messages: messages,
    );

    if (_disposed) {
      throw Exception('AI service has been disposed.');
    }

    contextManager.addMessage(
      role: 'user',
      content: userMessage,
    );

    contextManager.addMessage(
      role: 'assistant',
      content: response,
    );

    return response;
  }

  Future<Map<String, dynamic>> generateJSON({
    required String prompt,
    required AITaskType task,
    Map<String, dynamic>? studentContext,
  }) async {
    if (prompt.trim().isEmpty) {
      throw Exception('Prompt cannot be empty.');
    }

    final systemPrompt = '''
${AIPromptManager.getSystemPrompt(
      task: task,
      studentContext: studentContext,
    )}

IMPORTANT:
Return ONLY valid JSON.
Do not include markdown code fences.
Do not include explanations outside JSON.
''';

    final response = await _client.sendMessage(
      messages: [
        {
          'role': 'system',
          'content': systemPrompt,
        },
        {
          'role': 'user',
          'content': prompt,
        },
      ],
      temperature: 0.3,
      jsonMode: true,
    );

    try {
      final cleaned = response
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final decoded = jsonDecode(cleaned);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException(
          'Expected a JSON object.',
        );
      }

      return decoded;
    } catch (_) {
      throw Exception(
        'AI returned invalid JSON. Please try again.',
      );
    }
  }

  Future<bool> isConnected() {
    return _client.checkConnection();
  }

  List<Map<String, String>> get conversationHistory {
    return contextManager.recentMessages;
  }

  void dispose() {
    _disposed = true;
    _client.dispose();
  }
}