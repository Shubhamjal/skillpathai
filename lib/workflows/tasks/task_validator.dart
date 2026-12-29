import '../../models/task_model.dart';

class TaskValidationException implements Exception {
  final String message;
  const TaskValidationException(this.message);

  @override
  String toString() => message;
}

class GeneratedTasksDraft {
  final String title;
  final String summary;
  final List<TaskModel> tasks;

  const GeneratedTasksDraft({
    required this.title,
    required this.summary,
    required this.tasks,
  });
}

class TaskValidator {
  TaskValidator._();

  static const int maxTasks = 15;

  /// Validates AI-generated task JSON and generates unique local IDs.
  static GeneratedTasksDraft validateAndBuild(
    Map<String, dynamic> json, {
    DateTime? baseDate,
    String? fallbackPhaseId,
    String? fallbackPhaseTitle,
  }) {
    final title = json['title']?.toString().trim().isNotEmpty == true
        ? json['title'].toString().trim()
        : 'AI Study Tasks';
    final summary = json['summary']?.toString().trim() ?? '';

    final rawTasks = json['tasks'];
    if (rawTasks is! List || rawTasks.isEmpty) {
      throw const TaskValidationException(
        'AI response did not include any tasks. Please try again.',
      );
    }

    final now = DateTime.now();
    final start = baseDate ?? DateTime(now.year, now.month, now.day);
    final stamp = now.microsecondsSinceEpoch;
    final tasks = <TaskModel>[];
    final seenTitles = <String>{};

    for (var i = 0; i < rawTasks.length && i < maxTasks; i++) {
      final raw = rawTasks[i];
      if (raw is! Map) continue;

      final taskTitle = raw['title']?.toString().trim() ?? '';
      if (taskTitle.isEmpty) continue;

      final key = taskTitle.toLowerCase();
      if (seenTitles.contains(key)) continue;
      seenTitles.add(key);

      final desc = raw['description']?.toString().trim() ?? '';
      final phaseTitle =
          raw['relatedPhaseTitle']?.toString().trim().isNotEmpty == true
          ? raw['relatedPhaseTitle'].toString().trim()
          : fallbackPhaseTitle;

      final rawHours = (raw['estimatedHours'] as num?)?.toDouble() ?? 1.0;
      final hours = rawHours.clamp(0.25, 16.0);

      final priority = TaskPriority.fromString(raw['priority']?.toString());

      final rawOffset = (raw['dayOffset'] as num?)?.toInt() ?? 0;
      final safeOffset = rawOffset.clamp(0, 60);
      final dueDate = DateTime(
        start.year,
        start.month,
        start.day,
      ).add(Duration(days: safeOffset));

      tasks.add(
        TaskModel(
          id: 'tk_${stamp}_$i',
          title: taskTitle,
          description: desc,
          relatedPhaseId: fallbackPhaseId,
          relatedPhaseTitle: phaseTitle,
          estimatedHours: hours,
          priority: priority,
          dueDate: dueDate,
          isCompleted: false,
          createdAt: now,
        ),
      );
    }

    if (tasks.isEmpty) {
      throw const TaskValidationException(
        'No valid tasks were found in the AI response.',
      );
    }

    return GeneratedTasksDraft(title: title, summary: summary, tasks: tasks);
  }
}
