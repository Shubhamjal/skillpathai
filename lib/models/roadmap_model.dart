class RoadmapTaskModel {
  final String id;
  final String title;
  final bool completed;

  const RoadmapTaskModel({
    required this.id,
    required this.title,
    this.completed = false,
  });

  RoadmapTaskModel copyWith({
    String? title,
    bool? completed,
  }) {
    return RoadmapTaskModel(
      id: id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
    };
  }

  factory RoadmapTaskModel.fromJson(Map<String, dynamic> json) {
    return RoadmapTaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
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

    final completedTasks =
        tasks.where((task) => task.completed).length;

    return completedTasks / tasks.length;
  }

  RoadmapPhaseModel copyWith({
    String? title,
    String? subtitle,
    String? duration,
    List<RoadmapTaskModel>? tasks,
  }) {
    return RoadmapPhaseModel(
      id: id,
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
    return RoadmapPhaseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      duration: json['duration'] as String,
      tasks: (json['tasks'] as List<dynamic>)
          .map(
            (task) => RoadmapTaskModel.fromJson(
          Map<String, dynamic>.from(task as Map),
        ),
      )
          .toList(),
    );
  }
}