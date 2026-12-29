class StudySessionModel {
  final String id;
  final String title;
  final String topic;
  final DateTime date;
  final String startTime; // e.g. '09:00'
  final double durationHours;
  final String priority; // 'low', 'medium', 'high'
  final String? relatedPhaseTitle;
  final String notes;
  final bool isCompleted;

  const StudySessionModel({
    required this.id,
    required this.title,
    this.topic = '',
    required this.date,
    this.startTime = '18:00',
    this.durationHours = 1.0,
    this.priority = 'medium',
    this.relatedPhaseTitle,
    this.notes = '',
    this.isCompleted = false,
  });

  StudySessionModel copyWith({
    String? id,
    String? title,
    String? topic,
    DateTime? date,
    String? startTime,
    double? durationHours,
    String? priority,
    String? relatedPhaseTitle,
    String? notes,
    bool? isCompleted,
  }) {
    return StudySessionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      topic: topic ?? this.topic,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationHours: durationHours ?? this.durationHours,
      priority: priority ?? this.priority,
      relatedPhaseTitle: relatedPhaseTitle ?? this.relatedPhaseTitle,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'topic': topic,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'durationHours': durationHours,
      'priority': priority,
      'relatedPhaseTitle': relatedPhaseTitle,
      'notes': notes,
      'isCompleted': isCompleted,
    };
  }

  factory StudySessionModel.fromJson(Map<String, dynamic> json) {
    final rawPriority = (json['priority'] ?? 'medium').toString().toLowerCase();
    final validPriority = const {'low', 'medium', 'high'}.contains(rawPriority)
        ? rawPriority
        : 'medium';

    return StudySessionModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      topic: json['topic']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      startTime: json['startTime']?.toString() ?? '18:00',
      durationHours: (json['durationHours'] as num?)?.toDouble() ?? 1.0,
      priority: validPriority,
      relatedPhaseTitle: json['relatedPhaseTitle']?.toString(),
      notes: json['notes']?.toString() ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class StudyPlanModel {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final double dailyHours;
  final List<StudySessionModel> sessions;
  final DateTime createdAt;

  const StudyPlanModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.startDate,
    required this.endDate,
    this.dailyHours = 2.0,
    this.sessions = const [],
    required this.createdAt,
  });

  double get totalPlannedHours =>
      sessions.fold<double>(0, (sum, s) => sum + s.durationHours);

  double get totalCompletedHours => sessions
      .where((s) => s.isCompleted)
      .fold<double>(0, (sum, s) => sum + s.durationHours);

  int get completedSessionsCount => sessions.where((s) => s.isCompleted).length;

  double get progress =>
      sessions.isEmpty ? 0 : completedSessionsCount / sessions.length;

  StudyPlanModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    double? dailyHours,
    List<StudySessionModel>? sessions,
    DateTime? createdAt,
  }) {
    return StudyPlanModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      dailyHours: dailyHours ?? this.dailyHours,
      sessions: sessions ?? this.sessions,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'dailyHours': dailyHours,
      'sessions': sessions.map((s) => s.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudyPlanModel.fromJson(Map<String, dynamic> json) {
    final rawSessions = json['sessions'];
    final sessionList = rawSessions is List
        ? rawSessions
              .whereType<Map>()
              .map(
                (s) => StudySessionModel.fromJson(Map<String, dynamic>.from(s)),
              )
              .toList()
        : <StudySessionModel>[];

    final now = DateTime.now();
    return StudyPlanModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Weekly Study Plan',
      description: json['description']?.toString() ?? '',
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? '') ?? now,
      endDate:
          DateTime.tryParse(json['endDate']?.toString() ?? '') ??
          now.add(const Duration(days: 6)),
      dailyHours: (json['dailyHours'] as num?)?.toDouble() ?? 2.0,
      sessions: sessionList,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? now,
    );
  }
}
