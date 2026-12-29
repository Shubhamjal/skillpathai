import '../core/ai/ai_config.dart';
import '../core/ai/ai_connection_manager.dart';
import '../core/ai/ai_service.dart';

class LMStudioTestResult {
  final bool success;
  final String message;
  final int? responseTimeMs;
  final List<String> availableModels;
  final AIConnectionStatus status;

  const LMStudioTestResult({
    required this.success,
    required this.message,
    this.responseTimeMs,
    this.availableModels = const [],
    this.status = AIConnectionStatus.disconnected,
  });

  factory LMStudioTestResult.fromCheck(AIConnectionCheckResult check) {
    return LMStudioTestResult(
      success: check.success,
      message: check.message,
      responseTimeMs: check.responseTimeMs,
      availableModels: check.availableModels,
      status: check.status,
    );
  }
}

class LMStudioSettingsService {
  final AIService _aiService;

  LMStudioSettingsService(this._aiService);

  AIConfig get config => _aiService.config;
  String get baseUrl => _aiService.config.normalizedBaseUrl;
  String get model => _aiService.config.model;
  AIConnectionManager get connectionManager => _aiService.connectionManager;

  Future<void> saveConfig(AIConfig newConfig) async {
    await _aiService.updateConfig(newConfig, persist: true);
  }

  Future<void> resetConfig() async {
    await _aiService.resetConfig();
  }

  Future<LMStudioTestResult> checkServer() async {
    final result = await _aiService.connectionManager.checkServer();
    return LMStudioTestResult.fromCheck(result);
  }

  Future<LMStudioTestResult> checkModel() async {
    final result = await _aiService.connectionManager.checkModel();
    return LMStudioTestResult.fromCheck(result);
  }

  Future<LMStudioTestResult> testGeneration() async {
    final result = await _aiService.connectionManager.testGeneration();
    return LMStudioTestResult.fromCheck(result);
  }
}
