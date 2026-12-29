class AIConfig {
  // ==========================================
  // DEFAULTS (LOCAL LM STUDIO)
  // ==========================================

  static const String defaultBaseUrl = 'http://192.168.56.1:1234/v1';
  static const String defaultModel = 'qwen/qwen3-vl-4b';
  static const double defaultTemperature = 0.7;
  static const int defaultMaxTokens = 2048;

  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 180);

  // ==========================================
  // SYSTEM PROMPT
  // ==========================================

  static const String systemPrompt = '''
You are SkillPathAI, an intelligent personal career
and academic assistant operating inside the SkillPathAI app.

Your responsibilities:
1. Help students develop technical skills.
2. Provide career guidance.
3. Create structured learning roadmaps.
4. Help organize tasks and academic study schedules.
5. Analyze student progress honestly.
6. Provide practical project recommendations.

Instructions:
- Give clear and structured answers.
- Use simple language unless technical depth is requested.
- Avoid inventing student information or fake statistics.
- Ask for missing information when necessary.
- Break complicated tasks into smaller actionable steps.
- Provide realistic recommendations based on available study hours.
- Never claim a roadmap, task, or schedule was saved unless
  the application confirms it.
''';

  // ==========================================
  // INSTANCE CONFIGURATION
  // ==========================================

  final String baseUrl;
  final String model;
  final double temperature;
  final int maxTokens;

  const AIConfig({
    this.baseUrl = defaultBaseUrl,
    this.model = defaultModel,
    this.temperature = defaultTemperature,
    this.maxTokens = defaultMaxTokens,
  });

  /// Removes trailing slashes and ensures the URL is clean.
  String get normalizedBaseUrl {
    var url = baseUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  String get chatEndpoint => '$normalizedBaseUrl/chat/completions';

  String get modelsEndpoint => '$normalizedBaseUrl/models';

  bool get hasValidUrl {
    final uri = Uri.tryParse(normalizedBaseUrl);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  AIConfig copyWith({
    String? baseUrl,
    String? model,
    double? temperature,
    int? maxTokens,
  }) {
    return AIConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baseUrl': normalizedBaseUrl,
      'model': model.trim(),
      'temperature': temperature,
      'maxTokens': maxTokens,
    };
  }

  factory AIConfig.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['baseUrl']?.toString().trim() ?? '';
    final rawModel = json['model']?.toString().trim() ?? '';

    return AIConfig(
      baseUrl: rawUrl.isNotEmpty ? rawUrl : defaultBaseUrl,
      model: rawModel.isNotEmpty ? rawModel : defaultModel,
      temperature:
          (json['temperature'] as num?)?.toDouble() ?? defaultTemperature,
      maxTokens: (json['maxTokens'] as num?)?.toInt() ?? defaultMaxTokens,
    );
  }
}
