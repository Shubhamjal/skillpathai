import 'dart:async';

import 'ai_client.dart';
import 'ai_config.dart';

enum AIConnectionStatus {
  checking,
  connected,
  disconnected,
}

class AIConnectionManager {
  final AIClient _client;

  AIConnectionManager({
    AIClient? client,
  }) : _client = client ?? AIClient();

  AIConnectionStatus _status =
      AIConnectionStatus.checking;

  String? _errorMessage;

  AIConnectionStatus get status => _status;

  String? get errorMessage => _errorMessage;

  bool get isConnected =>
      _status == AIConnectionStatus.connected;

  Future<bool> checkConnection() async {
    _status = AIConnectionStatus.checking;
    _errorMessage = null;

    try {
      final connected = await _client
          .checkConnection()
          .timeout(AIConfig.connectionTimeout);

      if (connected) {
        _status = AIConnectionStatus.connected;
        return true;
      }

      _status = AIConnectionStatus.disconnected;
      _errorMessage =
      'LM Studio is not responding. Check the server.';
      return false;
    } on TimeoutException {
      _status = AIConnectionStatus.disconnected;
      _errorMessage =
      'Connection timed out. Check your network.';
      return false;
    } catch (error) {
      _status = AIConnectionStatus.disconnected;
      _errorMessage = error.toString();
      return false;
    }
  }

  void resetStatus() {
    _status = AIConnectionStatus.checking;
    _errorMessage = null;
  }

  void dispose() {
    _client.dispose();
  }
}