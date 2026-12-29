import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/ai/ai_config.dart';

class LMStudioTestResult {
  final bool success;
  final String message;
  final int? responseTimeMs;

  const LMStudioTestResult({
    required this.success,
    required this.message,
    this.responseTimeMs,
  });
}

class LMStudioSettingsService {
  final http.Client _client;

  LMStudioSettingsService({http.Client? client})
      : _client = client ?? http.Client();

  String get baseUrl => AIConfig.baseUrl;
  String get model => AIConfig.model;

  Future<LMStudioTestResult> checkServer() async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/models'))
          .timeout(const Duration(seconds: 15));

      stopwatch.stop();

      if (response.statusCode == 200) {
        return LMStudioTestResult(
          success: true,
          message: 'LM Studio server is reachable.',
          responseTimeMs: stopwatch.elapsedMilliseconds,
        );
      }

      return LMStudioTestResult(
        success: false,
        message: 'Server returned HTTP ${response.statusCode}.',
        responseTimeMs: stopwatch.elapsedMilliseconds,
      );
    } catch (e) {
      stopwatch.stop();

      return LMStudioTestResult(
        success: false,
        message: 'Connection failed: $e',
      );
    }
  }

  Future<LMStudioTestResult> checkModel() async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .get(Uri.parse('$baseUrl/models'))
          .timeout(const Duration(seconds: 15));

      stopwatch.stop();

      if (response.statusCode != 200) {
        return LMStudioTestResult(
          success: false,
          message: 'Unable to retrieve available models.',
        );
      }

      final decoded = jsonDecode(response.body);

      final models = decoded['data'] as List<dynamic>? ?? [];

      final available = models.any((item) {
        final id = item['id']?.toString();
        return id == model;
      });

      return LMStudioTestResult(
        success: available,
        message: available
            ? 'Configured model is available: $model'
            : 'Configured model was not found. Load it in LM Studio.',
        responseTimeMs: stopwatch.elapsedMilliseconds,
      );
    } catch (e) {
      return LMStudioTestResult(
        success: false,
        message: 'Model check failed: $e',
      );
    }
  }

  Future<LMStudioTestResult> testGeneration() async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _client
          .post(
        Uri.parse(AIConfig.chatEndpoint),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful AI assistant.',
            },
            {
              'role': 'user',
              'content': 'Reply with exactly: SkillPathAI AI test successful.',
            },
          ],
          'temperature': 0,
          'max_tokens': 50,
          'stream': false,
        }),
      )
          .timeout(const Duration(seconds: 180));

      stopwatch.stop();

      if (response.statusCode != 200) {
        return LMStudioTestResult(
          success: false,
          message: 'Generation failed: HTTP ${response.statusCode}.',
          responseTimeMs: stopwatch.elapsedMilliseconds,
        );
      }

      final decoded = jsonDecode(response.body);
      final content =
      decoded['choices']?[0]?['message']?['content']?.toString();

      if (content == null || content.trim().isEmpty) {
        return LMStudioTestResult(
          success: false,
          message: 'Model returned an empty response.',
          responseTimeMs: stopwatch.elapsedMilliseconds,
        );
      }

      return LMStudioTestResult(
        success: true,
        message: content.trim(),
        responseTimeMs: stopwatch.elapsedMilliseconds,
      );
    } catch (e) {
      stopwatch.stop();

      return LMStudioTestResult(
        success: false,
        message: 'AI generation test failed: $e',
        responseTimeMs: stopwatch.elapsedMilliseconds,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}