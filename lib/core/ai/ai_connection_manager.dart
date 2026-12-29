import 'dart:async';

import 'package:flutter/foundation.dart';

import 'ai_client.dart';
import 'ai_config.dart';

enum AIConnectionStatus {
  disconnected,
  connecting,
  connected,
  modelUnavailable,
  generationFailed,
}

extension AIConnectionStatusLabel on AIConnectionStatus {
  String get label {
    switch (this) {
      case AIConnectionStatus.connected:
        return 'Connected';
      case AIConnectionStatus.connecting:
        return 'Connecting...';
      case AIConnectionStatus.disconnected:
        return 'Disconnected';
      case AIConnectionStatus.modelUnavailable:
        return 'Model unavailable';
      case AIConnectionStatus.generationFailed:
        return 'Generation failed';
    }
  }
}

class AIConnectionCheckResult {
  final bool success;
  final AIConnectionStatus status;
  final String message;
  final int? responseTimeMs;
  final List<String> availableModels;

  const AIConnectionCheckResult({
    required this.success,
    required this.status,
    required this.message,
    this.responseTimeMs,
    this.availableModels = const [],
  });
}

class AIConnectionManager extends ChangeNotifier {
  final AIClient _client;

  AIConnectionManager({AIClient? client}) : _client = client ?? AIClient();

  AIConnectionStatus _status = AIConnectionStatus.disconnected;
  String? _errorMessage;
  int? _responseTimeMs;
  DateTime? _lastChecked;
  List<String> _availableModels = [];
  String? _lastTestOutput;

  AIConfig get config => _client.config;
  String get serverUrl => _client.config.normalizedBaseUrl;
  String get modelName => _client.config.model;

  AIConnectionStatus get status => _status;
  String? get errorMessage => _errorMessage;
  int? get responseTimeMs => _responseTimeMs;
  DateTime? get lastChecked => _lastChecked;
  List<String> get availableModels => List.unmodifiable(_availableModels);
  String? get lastTestOutput => _lastTestOutput;

  bool get isConnected => _status == AIConnectionStatus.connected;

  void updateConfig(AIConfig newConfig) {
    _client.updateConfig(newConfig);
    _status = AIConnectionStatus.disconnected;
    _errorMessage = null;
    _responseTimeMs = null;
    _availableModels = [];
    notifyListeners();
  }

  /// Step 1: Checks whether the LM Studio server is reachable and lists models.
  Future<AIConnectionCheckResult> checkServer() async {
    _status = AIConnectionStatus.connecting;
    _errorMessage = null;
    notifyListeners();

    final stopwatch = Stopwatch()..start();

    try {
      final models = await _client.getAvailableModels();
      stopwatch.stop();

      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      _availableModels = models;

      final modelExists = models.any((id) => id == modelName);
      if (modelExists) {
        _status = AIConnectionStatus.connected;
        _errorMessage = null;
        notifyListeners();
        return AIConnectionCheckResult(
          success: true,
          status: _status,
          message: 'LM Studio is reachable (${models.length} model(s) loaded).',
          responseTimeMs: _responseTimeMs,
          availableModels: models,
        );
      } else {
        _status = AIConnectionStatus.modelUnavailable;
        _errorMessage =
            'Server is reachable, but configured model "$modelName" is not loaded.';
        notifyListeners();
        return AIConnectionCheckResult(
          success: true,
          status: _status,
          message:
              'Server is reachable, but "$modelName" is not in the loaded models list.',
          responseTimeMs: _responseTimeMs,
          availableModels: models,
        );
      }
    } catch (e) {
      stopwatch.stop();
      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      _status = AIConnectionStatus.disconnected;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return AIConnectionCheckResult(
        success: false,
        status: _status,
        message: _errorMessage!,
        responseTimeMs: _responseTimeMs,
      );
    }
  }

  /// Step 2: Verifies that the configured model is available on the server.
  Future<AIConnectionCheckResult> checkModel() async {
    _status = AIConnectionStatus.connecting;
    _errorMessage = null;
    notifyListeners();

    final stopwatch = Stopwatch()..start();

    try {
      final models = await _client.getAvailableModels();
      stopwatch.stop();

      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      _availableModels = models;

      final available = models.any((id) => id == modelName);
      if (available) {
        _status = AIConnectionStatus.connected;
        _errorMessage = null;
        notifyListeners();
        return AIConnectionCheckResult(
          success: true,
          status: _status,
          message: 'Configured model is available: $modelName',
          responseTimeMs: _responseTimeMs,
          availableModels: models,
        );
      }

      _status = AIConnectionStatus.modelUnavailable;
      final hint = models.isEmpty
          ? 'No models are currently loaded in LM Studio.'
          : 'Available models: ${models.join(', ')}';
      _errorMessage = 'Model "$modelName" was not found. $hint';
      notifyListeners();
      return AIConnectionCheckResult(
        success: false,
        status: _status,
        message: _errorMessage!,
        responseTimeMs: _responseTimeMs,
        availableModels: models,
      );
    } catch (e) {
      stopwatch.stop();
      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      _status = AIConnectionStatus.disconnected;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return AIConnectionCheckResult(
        success: false,
        status: _status,
        message: _errorMessage!,
        responseTimeMs: _responseTimeMs,
      );
    }
  }

  /// Step 3: Sends a lightweight test prompt (no student data) to verify generation.
  Future<AIConnectionCheckResult> testGeneration() async {
    _status = AIConnectionStatus.connecting;
    _errorMessage = null;
    _lastTestOutput = null;
    notifyListeners();

    final stopwatch = Stopwatch()..start();

    try {
      final output = await _client.sendMessage(
        messages: const [
          {'role': 'system', 'content': 'You are a helpful AI assistant.'},
          {
            'role': 'user',
            'content': 'Reply with exactly: SkillPathAI AI test successful.',
          },
        ],
        temperature: 0,
        maxTokens: 60,
      );
      stopwatch.stop();

      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      _lastTestOutput = output;
      _status = AIConnectionStatus.connected;
      _errorMessage = null;
      notifyListeners();

      return AIConnectionCheckResult(
        success: true,
        status: _status,
        message: output,
        responseTimeMs: _responseTimeMs,
        availableModels: _availableModels,
      );
    } catch (e) {
      stopwatch.stop();
      _responseTimeMs = stopwatch.elapsedMilliseconds;
      _lastChecked = DateTime.now();
      final msg = e.toString().replaceFirst('Exception: ', '');
      _status =
          msg.toLowerCase().contains('cannot reach') ||
              msg.toLowerCase().contains('could not connect')
          ? AIConnectionStatus.disconnected
          : AIConnectionStatus.generationFailed;
      _errorMessage = msg;
      notifyListeners();

      return AIConnectionCheckResult(
        success: false,
        status: _status,
        message: msg,
        responseTimeMs: _responseTimeMs,
      );
    }
  }

  /// Convenience check used by AI Assistant and workflows.
  Future<bool> checkConnection() async {
    final result = await checkServer();
    return result.status == AIConnectionStatus.connected;
  }

  void markGenerationSuccess() {
    _status = AIConnectionStatus.connected;
    _errorMessage = null;
    _lastChecked = DateTime.now();
    notifyListeners();
  }

  void markGenerationFailure(String error) {
    final lower = error.toLowerCase();
    _status =
        lower.contains('cannot reach') || lower.contains('could not connect')
        ? AIConnectionStatus.disconnected
        : AIConnectionStatus.generationFailed;
    _errorMessage = error;
    _lastChecked = DateTime.now();
    notifyListeners();
  }

  void resetStatus() {
    _status = AIConnectionStatus.disconnected;
    _errorMessage = null;
    notifyListeners();
  }
}
