import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_config.dart';

class AIClient {
  final http.Client _client;

  AIClient({http.Client? client})
      : _client = client ?? http.Client();

  Future<String> sendMessage({
    required List<Map<String, String>> messages,
    double? temperature,
    int? maxTokens,
    bool jsonMode = false,
  }) async {
    try {
      final uri = Uri.parse(AIConfig.chatEndpoint);

      final body = <String, dynamic>{
        'model': AIConfig.model,
        'messages': messages,
        'temperature': temperature ?? AIConfig.temperature,
        'max_tokens': maxTokens ?? AIConfig.maxTokens,
        'stream': false,
      };

      if (jsonMode) {
        body['response_format'] = {
          'type': 'json_object',
        };
      }

      final response = await _client
          .post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      )
          .timeout(AIConfig.receiveTimeout);

      if (response.statusCode != 200) {
        throw Exception(
          'LM Studio Error (${response.statusCode}): '
              '${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      final choices = data['choices'];

      if (choices == null || choices.isEmpty) {
        throw Exception('LM Studio returned an empty response.');
      }

      final content = choices[0]['message']?['content'];

      if (content == null || content.toString().trim().isEmpty) {
        throw Exception('AI generated an empty response.');
      }

      return content.toString().trim();
    } on TimeoutException {
      throw Exception(
        'AI request timed out. Check whether the model is loaded.',
      );
    } on FormatException {
      throw Exception('Invalid response received from LM Studio.');
    } on http.ClientException catch (error) {
      throw Exception('Could not connect to LM Studio: $error');
    }
  }

  Future<bool> checkConnection() async {
    try {
      final response = await _client
          .get(
        Uri.parse('${AIConfig.baseUrl}/models'),
      )
          .timeout(AIConfig.connectionTimeout);

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> getAvailableModels() async {
    final response = await _client
        .get(
      Uri.parse('${AIConfig.baseUrl}/models'),
    )
        .timeout(AIConfig.connectionTimeout);

    if (response.statusCode != 200) {
      throw Exception('Unable to retrieve available models.');
    }

    final data = jsonDecode(response.body);

    final models = data['data'] as List? ?? [];

    return models
        .map((model) => model['id'].toString())
        .toList();
  }

  void dispose() {
    _client.close();
  }
}