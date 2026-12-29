import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'ai_config.dart';

class AIClientException implements Exception {
  final String message;
  final int? statusCode;

  const AIClientException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AIClient {
  final http.Client _client;
  AIConfig _config;

  AIClient({http.Client? client, AIConfig? config})
    : _client = client ?? http.Client(),
      _config = config ?? const AIConfig();

  AIConfig get config => _config;

  void updateConfig(AIConfig newConfig) {
    _config = newConfig;
  }

  String _friendlyNetworkError(Object error) {
    final raw = error.toString();
    final lower = raw.toLowerCase();
    final buffer = StringBuffer(
      'Cannot reach LM Studio at ${_config.normalizedBaseUrl}.',
    );

    if (_config.isLikelyVirtualBoxAdapter) {
      buffer.write(
        '\n• Note: 192.168.56.1 is usually the VirtualBox Host-Only adapter '
        'IP, NOT your Wi-Fi IP. Run `ipconfig` on the LM Studio laptop and '
        'use the Wireless LAN adapter Wi-Fi IPv4 address (e.g. 192.168.1.x).',
      );
    }

    if (lower.contains('errno = 121') || lower.contains('semaphore timeout')) {
      buffer.write(
        '\n• Connection timed out (Windows errno 121): Either the IP address '
        'is unreachable from this device, Windows Firewall is blocking port '
        '1234, or the two devices are not on the same Wi-Fi network.',
      );
    } else if (lower.contains('connection refused')) {
      buffer.write(
        '\n• Connection refused: Make sure LM Studio Local Server is started '
        'with "Serve on Local Network" enabled on port 1234.',
      );
    } else {
      buffer.write(
        '\n• Check that LM Studio is running on the same network and port '
        '1234 is allowed through Windows Firewall.',
      );
    }

    buffer.write(
      '\n• Open the Connection Help Guide below for step-by-step '
      'fixes for Same Laptop, Two Laptops, and Android Phone.',
    );

    return buffer.toString();
  }

  Future<String> sendMessage({
    required List<Map<String, String>> messages,
    double? temperature,
    int? maxTokens,
    bool jsonMode = false,
  }) async {
    if (!_config.hasValidUrl) {
      throw const AIClientException(
        'Invalid LM Studio server URL. Check AI Settings.',
      );
    }
    if (_config.model.trim().isEmpty) {
      throw const AIClientException(
        'No AI model is configured. Set a model name in AI Settings.',
      );
    }

    final uri = Uri.parse(_config.chatEndpoint);

    final body = <String, dynamic>{
      'model': _config.model.trim(),
      'messages': messages,
      'temperature': temperature ?? _config.temperature,
      'max_tokens': maxTokens ?? _config.maxTokens,
      'stream': false,
    };

    if (jsonMode) {
      body['response_format'] = {'type': 'json_object'};
    }

    try {
      var response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AIConfig.receiveTimeout);

      // Some LM Studio builds / models reject response_format: json_object
      // with HTTP 400. Retry once without response_format.
      if (jsonMode &&
          response.statusCode == 400 &&
          (response.body.toLowerCase().contains('response_format') ||
              response.body.toLowerCase().contains('json_schema') ||
              response.body.toLowerCase().contains('structured'))) {
        debugPrint(
          'Model rejected response_format json_object; retrying without it.',
        );
        body.remove('response_format');
        response = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode(body),
            )
            .timeout(AIConfig.receiveTimeout);
      }

      if (response.statusCode == 404) {
        throw AIClientException(
          'Model "${_config.model}" or endpoint not found (HTTP 404) at '
          '${_config.chatEndpoint}. Verify the URL ends with /v1 and the model '
          'is loaded in LM Studio.',
          statusCode: 404,
        );
      }

      if (response.statusCode != 200) {
        String detail = response.body;
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map && parsed['error'] != null) {
            final err = parsed['error'];
            detail = err is Map
                ? (err['message']?.toString() ?? detail)
                : err.toString();
          }
        } catch (_) {}
        throw AIClientException(
          'LM Studio error (HTTP ${response.statusCode}): $detail',
          statusCode: response.statusCode,
        );
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map) {
        throw const AIClientException(
          'Invalid response format from LM Studio.',
        );
      }

      final choices = data['choices'];
      if (choices is! List || choices.isEmpty) {
        throw const AIClientException('LM Studio returned an empty response.');
      }

      final rawContent = choices[0]?['message']?['content'];
      if (rawContent == null) {
        throw const AIClientException('AI returned no message content.');
      }

      final cleaned = _stripThinkingBlocks(rawContent.toString()).trim();
      if (cleaned.isEmpty) {
        throw const AIClientException('AI generated an empty response.');
      }

      return cleaned;
    } on AIClientException {
      rethrow;
    } on TimeoutException {
      throw const AIClientException(
        'AI request timed out. Check whether the model is loaded and responsive.',
      );
    } on SocketException catch (e) {
      throw AIClientException(_friendlyNetworkError(e));
    } on FormatException {
      throw const AIClientException(
        'Invalid JSON response received from LM Studio.',
      );
    } on http.ClientException catch (error) {
      throw AIClientException(_friendlyNetworkError(error));
    }
  }

  /// Removes `<think>...</think>` blocks emitted by some reasoning models.
  String _stripThinkingBlocks(String text) {
    final pattern = RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false);
    return text.replaceAll(pattern, '').trim();
  }

  Future<bool> checkConnection() async {
    if (!_config.hasValidUrl) return false;
    try {
      final response = await _client
          .get(Uri.parse(_config.modelsEndpoint))
          .timeout(AIConfig.connectionTimeout);

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> getAvailableModels() async {
    if (!_config.hasValidUrl) {
      throw const AIClientException('Invalid LM Studio server URL.');
    }

    try {
      final response = await _client
          .get(Uri.parse(_config.modelsEndpoint))
          .timeout(AIConfig.connectionTimeout);

      if (response.statusCode != 200) {
        throw AIClientException(
          'Unable to retrieve available models (HTTP ${response.statusCode}) '
          'from ${_config.modelsEndpoint}. Make sure the URL ends with /v1.',
          statusCode: response.statusCode,
        );
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final models = data is Map ? (data['data'] as List? ?? []) : [];

      return models
          .whereType<Map>()
          .map((model) => model['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
    } on AIClientException {
      rethrow;
    } on TimeoutException {
      throw AIClientException(_friendlyNetworkError('Connection timed out'));
    } on SocketException catch (e) {
      throw AIClientException(_friendlyNetworkError(e));
    } on FormatException {
      throw const AIClientException(
        'Invalid models response received from LM Studio.',
      );
    } on http.ClientException catch (e) {
      throw AIClientException(_friendlyNetworkError(e));
    }
  }

  void dispose() {
    _client.close();
  }
}
