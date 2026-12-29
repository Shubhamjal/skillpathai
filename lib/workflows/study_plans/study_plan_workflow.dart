import '../../core/ai/ai_prompt_manager.dart';
import '../../core/ai/ai_service.dart';
import '../../models/study_plan_model.dart';
import 'study_plan_validator.dart';

class StudyPlanWorkflow {
  final AIService _aiService;

  StudyPlanWorkflow(this._aiService);

  Future<StudyPlanModel> generateWeeklyPlan({
    required Map<String, dynamic> studentContext,
    required DateTime startDate,
    required double dailyHours,
    String? focusGoal,
  }) async {
    final safeHours = dailyHours.clamp(0.5, 12.0);
    final focusLine = focusGoal?.trim().isNotEmpty == true
        ? 'Focus specifically on: "${focusGoal!.trim()}".\n'
        : '';

    final prompt =
        '''
Create a realistic 7-day weekly study plan starting from ${startDate.toIso8601String().split('T').first}.
The student can study up to $safeHours hours per day.
$focusLine
Prioritize pending roadmap phases, overdue/pending tasks, and the student's career goal.
Spread sessions sensibly across dayOffset 0 through 6.
Return ONLY valid JSON following the schema.
''';

    final json = await _aiService.generateJSON(
      prompt: prompt,
      task: AITaskType.studyPlanning,
      schemaInstructions: AIPromptManager.studyPlanJsonSchema,
      studentContext: studentContext,
      maxTokens: 2560,
    );

    return StudyPlanValidator.validateAndBuild(
      json,
      startDate: startDate,
      dailyHours: safeHours,
    );
  }
}
