class AIConfig {
  AIConfig._();

  // ==========================================
  // LOCAL LM STUDIO CONFIGURATION
  // ==========================================

  static const String baseUrl =
      'http://192.168.56.1:1234/v1';

  static const String model =
      'qwen/qwen3-vl-4b';

  static const String chatEndpoint =
      '$baseUrl/chat/completions';

  // ==========================================
  // TIMEOUT SETTINGS
  // ==========================================

  static const Duration connectionTimeout =
  Duration(seconds: 15);

  static const Duration receiveTimeout =
  Duration(seconds: 180);

  // ==========================================
  // AI GENERATION SETTINGS
  // ==========================================

  static const double temperature = 0.7;

  static const int maxTokens = 2048;

  // ==========================================
  // SYSTEM PROMPT
  // ==========================================

  static const String systemPrompt = '''
You are SkillPathAI, an intelligent personal career
and academic assistant.

Your responsibilities:
1. Help students develop technical skills.
2. Provide career guidance.
3. Create structured learning roadmaps.
4. Help organize academic schedules.
5. Analyze student progress.
6. Provide practical project recommendations.

Instructions:
- Give clear and structured answers.
- Use simple language.
- Avoid inventing student information.
- Ask for missing information when necessary.
- Break complicated tasks into smaller steps.
- Provide realistic recommendations.
- Never claim an action was completed unless
  the application confirms its execution.

You are operating as the AI engine of SkillPathAI.
''';
}