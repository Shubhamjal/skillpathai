class RoadmapTaskModel {
  final String id;
  final String title;
  final String description;
  final double estimatedHours;
  final String priority; // 'low', 'medium', 'high'
  final bool completed;

  const RoadmapTaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.estimatedHours = 2.0,
    this.priority = 'medium',
    this.completed = false,
  });

  RoadmapTaskModel copyWith({
    String? id,
    String? title,
    String? description,
    double? estimatedHours,
    String? priority,
    bool? completed,
  }) {
    return RoadmapTaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'estimatedHours': estimatedHours,
      'priority': priority,
      'completed': completed,
    };
  }

  factory RoadmapTaskModel.fromJson(Map<String, dynamic> json) {
    final rawPriority = (json['priority'] ?? 'medium').toString().toLowerCase();
    final validPriority = const {'low', 'medium', 'high'}.contains(rawPriority)
        ? rawPriority
        : 'medium';

    return RoadmapTaskModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble() ?? 2.0,
      priority: validPriority,
      completed: json['completed'] as bool? ?? false,
    );
  }
}

class RoadmapPhaseModel {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final List<RoadmapTaskModel> tasks;

  const RoadmapPhaseModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.tasks,
  });

  double get progress {
    if (tasks.isEmpty) return 0;

    final completedTasks = tasks.where((task) => task.completed).length;

    return completedTasks / tasks.length;
  }

  double get totalEstimatedHours {
    return tasks.fold<double>(0, (sum, task) => sum + task.estimatedHours);
  }

  RoadmapPhaseModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? duration,
    List<RoadmapTaskModel>? tasks,
  }) {
    return RoadmapPhaseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      duration: duration ?? this.duration,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'duration': duration,
      'tasks': tasks.map((task) => task.toJson()).toList(),
    };
  }

  factory RoadmapPhaseModel.fromJson(Map<String, dynamic> json) {
    final rawTasks = json['tasks'];
    final taskList = rawTasks is List
        ? rawTasks
              .whereType<Map>()
              .map(
                (task) =>
                    RoadmapTaskModel.fromJson(Map<String, dynamic>.from(task)),
              )
              .toList()
        : <RoadmapTaskModel>[];

    return RoadmapPhaseModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      tasks: taskList,
    );
  }
}

class RoadmapModel {
  final String title;
  final String description;
  final List<RoadmapPhaseModel> phases;
  final DateTime createdAt;

  const RoadmapModel({
    required this.title,
    this.description = '',
    required this.phases,
    required this.createdAt,
  });

  int get totalTasks =>
      phases.fold<int>(0, (sum, phase) => sum + phase.tasks.length);

  double get totalEstimatedHours =>
      phases.fold<double>(0, (sum, phase) => sum + phase.totalEstimatedHours);

  RoadmapModel copyWith({
    String? title,
    String? description,
    List<RoadmapPhaseModel>? phases,
    DateTime? createdAt,
  }) {
    return RoadmapModel(
      title: title ?? this.title,
      description: description ?? this.description,
      phases: phases ?? this.phases,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'phases': phases.map((phase) => phase.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RoadmapModel.fromJson(Map<String, dynamic> json) {
    final rawPhases = json['phases'];
    final phaseList = rawPhases is List
        ? rawPhases
              .whereType<Map>()
              .map(
                (phase) => RoadmapPhaseModel.fromJson(
                  Map<String, dynamic>.from(phase),
                ),
              )
              .toList()
        : <RoadmapPhaseModel>[];

    return RoadmapModel(
      title: json['title']?.toString() ?? 'My Learning Roadmap',
      description: json['description']?.toString() ?? '',
      phases: phaseList,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
