import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../models/ai_conversation_model.dart';
import '../../models/ai_message_model.dart';
import '../../services/local_storage_service.dart';
import 'ai_client.dart';
import 'ai_config.dart';
import 'ai_connection_manager.dart';
import 'ai_context_manager.dart';
import 'ai_prompt_manager.dart';

class AIService {
  final AIClient _client;
  final AIConnectionManager connectionManager;
  final AIContextManager contextManager;
  final LocalStorageService? _storage;

  AIService._(
    this._client,
    this.connectionManager,
    this.contextManager,
    this._storage,
  );

  factory AIService({
    AIClient? client,
    AIConnectionManager? connectionManager,
    AIContextManager? contextManager,
    LocalStorageService? storage,
  }) {
    final resolvedClient = client ?? AIClient();
    return AIService._(
      resolvedClient,
      connectionManager ?? AIConnectionManager(client: resolvedClient),
      contextManager ?? AIContextManager(),
      storage,
    );
  }

  bool _disposed = false;

  AIConfig get config => _client.config;

  /// Creates an [AIService] sharing a single [AIClient] instance and loading
  /// persisted [AIConfig] from [LocalStorageService] if available.
  factory AIService.withStorage(LocalStorageService storage) {
    final savedJson = storage.loadAIConfigJson();
    final initialConfig = savedJson != null
        ? AIConfig.fromJson(savedJson)
        : const AIConfig();
    final client = AIClient(config: initialConfig);
    final connectionManager = AIConnectionManager(client: client);
    return AIService(
      client: client,
      connectionManager: connectionManager,
      storage: storage,
    );
  }

  Future<void> updateConfig(AIConfig newConfig, {bool persist = true}) async {
    _client.updateConfig(newConfig);
    connectionManager.updateConfig(newConfig);
    if (persist && _storage != null) {
      await _storage.saveAIConfigJson(newConfig.toJson());
    }
  }

  Future<void> resetConfig() async {
    const defaults = AIConfig();
    await updateConfig(defaults, persist: true);
  }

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
      contextManager.setStudentContext(studentContext);
    }

    final systemPrompt = AIPromptManager.getSystemPrompt(
      task: task,
      studentContext: contextManager.studentContext,
    );

    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      ...contextManager.getConversationContext(),
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final response = await _client.sendMessage(messages: messages);

      if (_disposed) {
        throw Exception('AI service has been disposed.');
      }

      connectionManager.markGenerationSuccess();

      contextManager.addMessage(role: 'user', content: userMessage);
      contextManager.addMessage(role: 'assistant', content: response);

      return response;
    } catch (e) {
      if (!_disposed) {
        connectionManager.markGenerationFailure(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
      rethrow;
    }
  }

  /// Requests structured JSON output from the local LLM, extracts the JSON
  /// object robustly (handling code fences, reasoning text, or unsupported
  /// `response_format`), and parses it into a `Map<String, dynamic>`.
  Future<Map<String, dynamic>> generateJSON({
    required String prompt,
    required AITaskType task,
    String? schemaInstructions,
    Map<String, dynamic>? studentContext,
    int? maxTokens,
  }) async {
    if (prompt.trim().isEmpty) {
      throw Exception('Prompt cannot be empty.');
    }

    if (studentContext != null) {
      contextManager.setStudentContext(studentContext);
    }

    final systemPrompt =
        '''
${AIPromptManager.getSystemPrompt(task: task, studentContext: contextManager.studentContext)}

${schemaInstructions ?? ''}

CRITICAL OUTPUT FORMAT:
Return ONLY a single valid JSON object.
Do not include markdown code fences (```).
Do not include any explanation before or after the JSON object.
''';

    try {
      final response = await _client.sendMessage(
        messages: [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': prompt},
        ],
        temperature: 0.25,
        maxTokens: maxTokens ?? _client.config.maxTokens,
        jsonMode: true,
      );

      if (_disposed) {
        throw Exception('AI service has been disposed.');
      }

      connectionManager.markGenerationSuccess();

      final decoded = extractJsonObject(response);
      if (decoded == null) {
        debugPrint('Raw invalid JSON from AI:\n$response');
        throw Exception(
          'AI returned an unexpected format instead of valid JSON. '
          'Please try again.',
        );
      }

      return decoded;
    } catch (e) {
      if (!_disposed) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        if (!msg.contains('unexpected format')) {
          connectionManager.markGenerationFailure(msg);
        }
      }
      rethrow;
    }
  }

  /// Robustly extracts the first valid JSON object from raw model text.
  static Map<String, dynamic>? extractJsonObject(String raw) {
    var cleaned = raw.trim();

    // Remove common markdown fences.
    final fenceMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)```',
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (fenceMatch != null) {
      cleaned = fenceMatch.group(1)!.trim();
    }

    // Attempt direct decode.
    try {
      final direct = jsonDecode(cleaned);
      if (direct is Map<String, dynamic>) return direct;
      if (direct is Map) return Map<String, dynamic>.from(direct);
    } catch (_) {}

    // Fallback: slice from first '{' to last '}'.
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end > start) {
      final candidate = cleaned.substring(start, end + 1);
      try {
        final parsed = jsonDecode(candidate);
        if (parsed is Map<String, dynamic>) return parsed;
        if (parsed is Map) return Map<String, dynamic>.from(parsed);
      } catch (_) {}
    }

    return null;
  }

  Future<bool> isConnected() {
    return connectionManager.checkConnection();
  }

  // ==========================================
  // CONVERSATION PERSISTENCE
  // ==========================================

  List<AIConversationModel> loadConversations() {
    return _storage?.loadConversations() ?? [];
  }

  Future<void> saveConversations(
    List<AIConversationModel> conversations,
  ) async {
    await _storage?.saveConversations(conversations);
  }

  Future<void> clearConversations() async {
    await _storage?.deleteConversations();
  }

  void restoreConversationMessages(List<AIMessageModel> messages) {
    final mapped = messages
        .where(
          (m) =>
              m.role == AIMessageRole.user || m.role == AIMessageRole.assistant,
        )
        .map((m) => {'role': m.role.name, 'content': m.content})
        .toList();
    contextManager.loadMessages(mapped);
  }

  List<Map<String, String>> get conversationHistory {
    return contextManager.recentMessages;
  }

  void dispose() {
    _disposed = true;
    connectionManager.dispose();
    _client.dispose();
  }
}
