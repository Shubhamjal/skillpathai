import 'dart:convert';

import 'ai_config.dart';

enum AITaskType {
  general,
  careerGuidance,
  skillGapAnalysis,
  learningRoadmap,
  studyPlanning,
  taskGeneration,
  progressAnalysis,
  projectRecommendation,
}

class AIPromptManager {
  AIPromptManager._();

  // ==========================================
  // JSON SCHEMAS (CENTRALIZED)
  // ==========================================

  static const String roadmapJsonSchema = '''
{
  "title": "Android Developer Roadmap",
  "description": "Personalized learning roadmap",
  "phases": [
    {
      "title": "Programming Fundamentals",
      "subtitle": "Build strong foundations",
      "duration": "3 weeks",
      "tasks": [
        {
          "title": "Learn Kotlin fundamentals",
          "description": "Variables, functions, classes and collections",
          "estimatedHours": 8,
          "priority": "high"
        }
      ]
    }
  ]
}
Rules for JSON:
- Output ONLY valid JSON matching the object structure above.
- Include 4 to 6 realistic phases.
- Include 3 to 6 actionable tasks per phase.
- priority must be one of: "low", "medium", "high".
- estimatedHours must be a positive number (e.g. 2, 4, 8).
- Do NOT include IDs, markdown fences, or commentary outside JSON.
''';

  static const String tasksJsonSchema = '''
{
  "title": "Study Tasks Plan",
  "summary": "Realistic tasks tailored to your available hours",
  "tasks": [
    {
      "title": "Practice Kotlin collections",
      "description": "Solve 5 exercises using List, Set, and Map",
      "relatedPhaseTitle": "Programming Fundamentals",
      "estimatedHours": 1.5,
      "priority": "high",
      "dayOffset": 0
    }
  ]
}
Rules for JSON:
- Output ONLY valid JSON matching the object structure above.
- Include 3 to 8 specific, actionable tasks.
- priority must be one of: "low", "medium", "high".
- estimatedHours must be a positive number between 0.25 and 12.
- dayOffset is an integer number of days from the target start date (0 = first day, 1 = next day, etc.).
- Do NOT include IDs, markdown fences, or commentary outside JSON.
''';

  static const String studyPlanJsonSchema = '''
{
  "title": "Weekly Study Plan",
  "description": "Balanced 7-day learning plan",
  "sessions": [
    {
      "title": "Kotlin Basics & Syntax",
      "topic": "Variables, control flow, functions",
      "dayOffset": 0,
      "startTime": "18:00",
      "durationHours": 1.5,
      "priority": "high",
      "relatedPhaseTitle": "Programming Fundamentals",
      "notes": "Focus on writing small runnable examples"
    }
  ]
}
Rules for JSON:
- Output ONLY valid JSON matching the object structure above.
- Include 5 to 14 sessions across dayOffset 0 to 6.
- startTime must use 24-hour HH:MM format (e.g. "09:00", "18:30").
- durationHours must be a positive number between 0.5 and 6.
- priority must be one of: "low", "medium", "high".
- Respect the student's daily available study hours per day.
- Do NOT include IDs, markdown fences, or commentary outside JSON.
''';

  static const String skillGapJsonSchema = '''
{
  "summary": "Brief analysis of current strengths and skill gaps",
  "strengths": ["Python", "Dart"],
  "recommendations": [
    {
      "name": "System Design",
      "category": "Architecture",
      "reason": "Important for backend and software engineering interviews",
      "priority": "high",
      "targetLevel": "Intermediate",
      "suggestedProject": "Design a URL shortener API"
    }
  ]
}
Rules for JSON:
- Output ONLY valid JSON matching the object structure above.
- Recommend 4 to 7 relevant skills the student does NOT already have at an advanced level.
- category should be concise (e.g. "Programming", "Development", "AI & ML", "Database", "Cloud", "Tools").
- priority must be one of: "low", "medium", "high".
- Do NOT include markdown fences or commentary outside JSON.
''';

  // ==========================================
  // SYSTEM PROMPTS
  // ==========================================

  static String getSystemPrompt({
    required AITaskType task,
    Map<String, dynamic>? studentContext,
  }) {
    final context = _formatStudentContext(studentContext);

    final taskInstructions = switch (task) {
      AITaskType.general =>
        '''
You are SkillPathAI, a helpful personal student assistant.
Help with academics, programming, career advice, study planning,
roadmap explanations, and progress analysis.
Use the student context below to personalize every answer.
''',
      AITaskType.careerGuidance =>
        '''
You are an experienced career guidance assistant.
Analyze the student's education, technical abilities, and career goals.
Provide suitable career paths, required skills, industry expectations,
learning resources, and realistic next steps.
''',
      AITaskType.skillGapAnalysis =>
        '''
You are a technical skill assessment assistant.
Compare the student's existing skills against their career goal.
Identify strengths, missing skills, priority levels, and practice projects.
Do not invent skills the student did not list.
''',
      AITaskType.learningRoadmap =>
        '''
You are a professional learning roadmap designer.
Create structured, realistic learning roadmaps with phases, topics,
durations, actionable tasks, estimated hours, and priorities tailored
to the student's current level and daily available study hours.
''',
      AITaskType.studyPlanning =>
        '''
You are an academic study planning assistant.
Organize realistic daily and weekly study sessions based on the student's
roadmap, pending tasks, deadlines, and daily available study hours.
Do not claim calendar events were saved; the app handles persistence.
''',
      AITaskType.taskGeneration =>
        '''
You are a study task breakdown assistant.
Break learning goals and roadmap phases into clear, bite-sized,
actionable study tasks with realistic hour estimates and priorities.
''',
      AITaskType.progressAnalysis =>
        '''
You are a student progress analysis assistant.
Analyze the student's actual roadmap, task, and skill completion data.
Provide an honest progress summary, strengths, bottlenecks, and concrete
next actions. Never invent statistics.
''',
      AITaskType.projectRecommendation =>
        '''
You are a software project mentor.
Recommend practical portfolio projects aligned with the student's skills
and career goal, including problem, stack, key features, and difficulty.
''',
    };

    return '''
${AIConfig.systemPrompt}

CURRENT TASK:
$taskInstructions

STUDENT CONTEXT:
$context

GENERAL RULES:
- Use clear headings and concise bullet points when helpful.
- Match the student's preferred language and AI response style if specified in context.
- Do not fabricate student data or progress numbers.
- Keep recommendations realistic and actionable.
''';
  }

  static String _formatStudentContext(Map<String, dynamic>? context) {
    if (context == null || context.isEmpty) {
      return 'No student profile information available yet.';
    }

    try {
      return const JsonEncoder.withIndent('  ').convert(context);
    } catch (_) {
      return context.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
    }
  }
}
