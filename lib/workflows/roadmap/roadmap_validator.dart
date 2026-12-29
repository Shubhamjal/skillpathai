import '../../models/roadmap_model.dart';

class RoadmapValidationException implements Exception {
  final String message;
  const RoadmapValidationException(this.message);

  @override
  String toString() => message;
}

class RoadmapValidator {
  RoadmapValidator._();

  static const int maxPhases = 10;
  static const int maxTasksPerPhase = 12;

  /// Validates AI-generated roadmap JSON and constructs a clean [RoadmapModel]
  /// with locally generated unique IDs (never trusting AI-supplied IDs).
  static RoadmapModel validateAndBuild(Map<String, dynamic> json) {
    final rawTitle = json['title']?.toString().trim() ?? '';
    final title = rawTitle.isNotEmpty
        ? rawTitle
        : 'Personalized Learning Roadmap';
    final description = json['description']?.toString().trim() ?? '';

    final rawPhases = json['phases'];
    if (rawPhases is! List || rawPhases.isEmpty) {
      throw const RoadmapValidationException(
        'AI response did not include any roadmap phases.',
      );
    }

    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final phases = <RoadmapPhaseModel>[];

    for (var pIdx = 0; pIdx < rawPhases.length && pIdx < maxPhases; pIdx++) {
      final rawPhase = rawPhases[pIdx];
      if (rawPhase is! Map) continue;

      final phaseTitle = rawPhase['title']?.toString().trim() ?? '';
      if (phaseTitle.isEmpty) continue;

      final subtitle = rawPhase['subtitle']?.toString().trim() ?? '';
      final duration = rawPhase['duration']?.toString().trim() ?? '2 weeks';

      final rawTasks = rawPhase['tasks'];
      final tasks = <RoadmapTaskModel>[];

      if (rawTasks is List) {
        for (
          var tIdx = 0;
          tIdx < rawTasks.length && tIdx < maxTasksPerPhase;
          tIdx++
        ) {
          final rawTask = rawTasks[tIdx];
          if (rawTask is! Map) continue;

          final taskTitle = rawTask['title']?.toString().trim() ?? '';
          if (taskTitle.isEmpty) continue;

          final taskDesc = rawTask['description']?.toString().trim() ?? '';
          final rawHours =
              (rawTask['estimatedHours'] as num?)?.toDouble() ?? 2.0;
          final hours = rawHours.clamp(0.5, 80.0);

          final rawPriority = (rawTask['priority'] ?? 'medium')
              .toString()
              .toLowerCase()
              .trim();
          final priority = const {'low', 'medium', 'high'}.contains(rawPriority)
              ? rawPriority
              : 'medium';

          tasks.add(
            RoadmapTaskModel(
              id: 'rt_${timestamp}_${pIdx}_$tIdx',
              title: taskTitle,
              description: taskDesc,
              estimatedHours: hours,
              priority: priority,
              completed: false,
            ),
          );
        }
      }

      if (tasks.isEmpty) continue;

      phases.add(
        RoadmapPhaseModel(
          id: 'rp_${timestamp}_$pIdx',
          title: phaseTitle,
          subtitle: subtitle,
          duration: duration,
          tasks: tasks,
        ),
      );
    }

    if (phases.isEmpty) {
      throw const RoadmapValidationException(
        'Generated roadmap had no valid phases with tasks. Please try again.',
      );
    }

    return RoadmapModel(
      title: title,
      description: description,
      phases: phases,
      createdAt: DateTime.now(),
    );
  }
}
