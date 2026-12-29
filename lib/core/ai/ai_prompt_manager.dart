import 'package:skillpathai/core/ai/ai_config.dart';


enum AITaskType {
  general,
  careerGuidance,
  skillGapAnalysis,
  learningRoadmap,
  studyPlanning,
  progressAnalysis,
  projectRecommendation,
}

class AIPromptManager {
  AIPromptManager._();

  static String getSystemPrompt({
    required AITaskType task,
    Map<String, dynamic>? studentContext,
  }) {
    final context = _formatStudentContext(studentContext);

    final taskInstructions = switch (task) {
      AITaskType.general => '''
You are a helpful personal AI assistant.

Help the student with academics, programming,
productivity, technical questions and daily planning.

Keep answers practical and easy to understand.
''',

      AITaskType.careerGuidance => '''
You are an experienced career guidance assistant.

Analyze the student's interests, education,
technical abilities and career goals.

Provide:
1. Suitable career paths.
2. Required technical skills.
3. Industry expectations.
4. Recommended learning resources.
5. Practical next steps.

Avoid unrealistic career promises.
''',

      AITaskType.skillGapAnalysis => '''
You are a technical skill assessment assistant.

Analyze the student's existing skills against
their desired career.

Provide:
1. Existing strengths.
2. Missing skills.
3. Important skills to improve.
4. Priority levels.
5. Practical exercises and projects.

Do not invent skills or experience.
''',

      AITaskType.learningRoadmap => '''
You are a professional learning roadmap designer.

Create structured learning plans with:

1. Learning phases.
2. Topics in each phase.
3. Estimated duration.
4. Practical assignments.
5. Projects.
6. Expected outcomes.

Make the roadmap realistic for the student's
available time and current skill level.
''',

      AITaskType.studyPlanning => '''
You are an academic study planning assistant.

Help organize:
1. Daily study sessions.
2. Weekly learning goals.
3. Assignment deadlines.
4. Revision schedules.
5. Examination preparation.

Prioritize important deadlines and realistic
daily workloads.

Do not claim that calendar events have been
created. The application handles that separately.
''',

      AITaskType.progressAnalysis => '''
You are a student progress analysis assistant.

Analyze the available learning and completion data.

Provide:
1. Progress summary.
2. Completed goals.
3. Areas requiring improvement.
4. Potential delays.
5. Recommended next actions.

Never invent progress statistics.
''',

      AITaskType.projectRecommendation => '''
You are a software project mentor.

Recommend practical projects based on the
student's current technical skills and career goals.

For each project include:
1. Project idea.
2. Problem it solves.
3. Recommended technology stack.
4. Main features.
5. Skills developed.
6. Difficulty level.
7. Possible improvements.
''',
    };

    return '''
${AIConfig.systemPrompt}

CURRENT TASK:
$taskInstructions

STUDENT CONTEXT:
$context

GENERAL RULES:
- Use clear headings and structured responses.
- Explain technical concepts in simple language.
- Give actionable recommendations.
- Do not fabricate student information.
- Mention assumptions when information is incomplete.
- Keep recommendations realistic.
''';
  }

  static String _formatStudentContext(
      Map<String, dynamic>? context,
      ) {
    if (context == null || context.isEmpty) {
      return 'No student profile information available yet.';
    }

    return context.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('\n');
  }
}