import '../../models/study_plan_model.dart';

class StudyPlanValidationException implements Exception {
  final String message;
  const StudyPlanValidationException(this.message);

  @override
  String toString() => message;
}

class StudyPlanValidator {
  StudyPlanValidator._();

  static const int maxSessions = 21;

  static StudyPlanModel validateAndBuild(
    Map<String, dynamic> json, {
    required DateTime startDate,
    required double dailyHours,
  }) {
    final now = DateTime.now();
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final stamp = now.microsecondsSinceEpoch;

    final title = json['title']?.toString().trim().isNotEmpty == true
        ? json['title'].toString().trim()
        : 'Weekly Study Plan';
    final description = json['description']?.toString().trim() ?? '';

    final rawSessions = json['sessions'];
    if (rawSessions is! List || rawSessions.isEmpty) {
      throw const StudyPlanValidationException(
        'AI response did not include any study sessions.',
      );
    }

    final sessions = <StudySessionModel>[];
    for (var i = 0; i < rawSessions.length && i < maxSessions; i++) {
      final raw = rawSessions[i];
      if (raw is! Map) continue;

      final sTitle = raw['title']?.toString().trim() ?? '';
      if (sTitle.isEmpty) continue;

      final topic = raw['topic']?.toString().trim() ?? '';
      final rawOffset = (raw['dayOffset'] as num?)?.toInt() ?? 0;
      final safeOffset = rawOffset.clamp(0, 13);
      final date = start.add(Duration(days: safeOffset));

      final rawTime = raw['startTime']?.toString().trim() ?? '18:00';
      final validTime = RegExp(r'^\d{1,2}:\d{2}$').hasMatch(rawTime)
          ? rawTime.padLeft(5, '0')
          : '18:00';

      final rawDuration = (raw['durationHours'] as num?)?.toDouble() ?? 1.0;
      final duration = rawDuration.clamp(0.5, 6.0);

      final rawPriority = (raw['priority'] ?? 'medium')
          .toString()
          .toLowerCase()
          .trim();
      final priority = const {'low', 'medium', 'high'}.contains(rawPriority)
          ? rawPriority
          : 'medium';

      sessions.add(
        StudySessionModel(
          id: 'ss_${stamp}_$i',
          title: sTitle,
          topic: topic,
          date: date,
          startTime: validTime,
          durationHours: duration,
          priority: priority,
          relatedPhaseTitle: raw['relatedPhaseTitle']?.toString().trim(),
          notes: raw['notes']?.toString().trim() ?? '',
          isCompleted: false,
        ),
      );
    }

    if (sessions.isEmpty) {
      throw const StudyPlanValidationException(
        'No valid study sessions found in AI response.',
      );
    }

    sessions.sort((a, b) {
      final dateCmp = a.date.compareTo(b.date);
      if (dateCmp != 0) return dateCmp;
      return a.startTime.compareTo(b.startTime);
    });

    return StudyPlanModel(
      id: 'sp_$stamp',
      title: title,
      description: description,
      startDate: start,
      endDate: start.add(const Duration(days: 6)),
      dailyHours: dailyHours,
      sessions: sessions,
      createdAt: now,
    );
  }
}
