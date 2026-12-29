import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../models/roadmap_model.dart';
import 'task_validator.dart';

class TaskWorkflow {
  final AIService _aiService;

  TaskWorkflow(this._aiService);

  /// Generates a draft list of study tasks for user review & approval.
  Future<GeneratedTasksDraft> generateTasks({
    required String request,
    required Map<String, dynamic> studentContext,
    DateTime? targetDate,
    double? availableHours,
    RoadmapPhaseModel? phase,
  }) async {
    final trimmed = request.trim();
    if (trimmed.isEmpty) {
      throw Exception('Please describe what tasks you want to generate.');
    }

    final buffer = StringBuffer()..writeln('User request: "$trimmed"');

    if (availableHours != null && availableHours > 0) {
      buffer.writeln(
        'Available study hours for this plan: $availableHours hours total.',
      );
    }
    if (phase != null) {
      final pending = phase.tasks
          .where((t) => !t.completed)
          .map((t) => t.title)
          .toList();
      buffer.writeln(
        'Focus on roadmap phase "${phase.title}" (${phase.subtitle}). '
        'Pending topics in phase: ${pending.join(', ')}.',
      );
    }
    buffer.writeln(
      'Create realistic, actionable tasks matching the student context. '
      'Return ONLY valid JSON following the schema.',
    );

    final json = await _aiService.generateJSON(
      prompt: buffer.toString(),
      task: AITaskType.taskGeneration,
      schemaInstructions: AIPromptManager.tasksJsonSchema,
      studentContext: studentContext,
    );

    return TaskValidator.validateAndBuild(
      json,
      baseDate: targetDate,
      fallbackPhaseId: phase?.id,
      fallbackPhaseTitle: phase?.title,
    );
  }
}
