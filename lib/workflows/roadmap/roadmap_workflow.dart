import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../models/roadmap_model.dart';
import 'roadmap_validator.dart';

class RoadmapWorkflow {
  final AIService _aiService;

  RoadmapWorkflow(this._aiService);

  /// Generates a validated [RoadmapModel] draft for user preview & approval.
  /// Never modifies AppProvider or local storage directly.
  Future<RoadmapModel> generateRoadmap({
    required String goal,
    required Map<String, dynamic> studentContext,
    String? focusNotes,
  }) async {
    final trimmedGoal = goal.trim();
    if (trimmedGoal.isEmpty) {
      throw Exception('Please enter a learning goal.');
    }

    final extra = focusNotes?.trim().isNotEmpty == true
        ? '\nAdditional preferences: ${focusNotes!.trim()}'
        : '';

    final prompt =
        '''
Create a personalized, practical learning roadmap for this goal:
"$trimmedGoal"$extra

Base the starting level, pace, and duration strictly on the student context
(existing skills, graduation year, daily available hours, and learning style).
Return ONLY valid JSON following the schema.
''';

    final json = await _aiService.generateJSON(
      prompt: prompt,
      task: AITaskType.learningRoadmap,
      schemaInstructions: AIPromptManager.roadmapJsonSchema,
      studentContext: studentContext,
      maxTokens: 3072,
    );

    return RoadmapValidator.validateAndBuild(json);
  }
}
