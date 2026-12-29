enum TaskPriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  static TaskPriority fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'high':
        return TaskPriority.high;
      case 'low':
        return TaskPriority.low;
      default:
        return TaskPriority.medium;
    }
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String? relatedPhaseId;
  final String? relatedPhaseTitle;
  final double estimatedHours;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.relatedPhaseId,
    this.relatedPhaseTitle,
    this.estimatedHours = 1.0,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
  });

  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(today);
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isUpcoming {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isAfter(today);
  }

  static const Object _unset = Object();

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    Object? relatedPhaseId = _unset,
    Object? relatedPhaseTitle = _unset,
    double? estimatedHours,
    TaskPriority? priority,
    Object? dueDate = _unset,
    bool? isCompleted,
    Object? completedAt = _unset,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      relatedPhaseId: relatedPhaseId == _unset
          ? this.relatedPhaseId
          : relatedPhaseId as String?,
      relatedPhaseTitle: relatedPhaseTitle == _unset
          ? this.relatedPhaseTitle
          : relatedPhaseTitle as String?,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      priority: priority ?? this.priority,
      dueDate: dueDate == _unset ? this.dueDate : dueDate as DateTime?,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt == _unset
          ? this.completedAt
          : completedAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'relatedPhaseId': relatedPhaseId,
      'relatedPhaseTitle': relatedPhaseTitle,
      'estimatedHours': estimatedHours,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      relatedPhaseId: json['relatedPhaseId']?.toString(),
      relatedPhaseTitle: json['relatedPhaseTitle']?.toString(),
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble() ?? 1.0,
      priority: TaskPriority.fromString(json['priority']?.toString()),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'].toString())
          : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
