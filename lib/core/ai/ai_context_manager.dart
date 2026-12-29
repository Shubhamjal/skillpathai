import '../../models/roadmap_model.dart';
import '../../models/skill_model.dart';
import '../../models/student_profile_model.dart';
import '../../models/task_model.dart';

class AIContextManager {
  final Map<String, dynamic> _studentContext = {};

  final List<Map<String, String>> _recentMessages = [];

  static const int maxConversationMessages = 16;

  /// Returns a copy of the current student context.
  Map<String, dynamic> get studentContext {
    return Map<String, dynamic>.from(_studentContext);
  }

  /// Returns recent conversation messages.
  List<Map<String, String>> get recentMessages {
    return List<Map<String, String>>.from(_recentMessages);
  }

  /// Builds a concise, structured student context map from live app data.
  static Map<String, dynamic> buildContextMap({
    StudentProfileModel? profile,
    List<SkillModel> skills = const [],
    List<RoadmapPhaseModel> phases = const [],
    String? roadmapTitle,
    List<TaskModel> tasks = const [],
    double? dailyStudyHoursOverride,
  }) {
    final totalRoadmapTasks = phases.fold<int>(
      0,
      (sum, p) => sum + p.tasks.length,
    );
    final completedRoadmapTasks = phases.fold<int>(
      0,
      (sum, p) => sum + p.tasks.where((t) => t.completed).length,
    );
    final completedPhases = phases
        .where((p) => p.tasks.isNotEmpty && p.tasks.every((t) => t.completed))
        .length;

    final pendingStandaloneTasks = tasks
        .where((t) => !t.isCompleted)
        .take(12)
        .toList();
    final overdueCount = tasks.where((t) => t.isOverdue).length;
    final completedStandaloneCount = tasks.where((t) => t.isCompleted).length;

    final summary = <String, dynamic>{
      'profile': profile == null
          ? 'Not provided yet'
          : {
              'name': profile.name,
              if (profile.age != null) 'age': profile.age,
              if (profile.location != null) 'location': profile.location,
              if (profile.college != null) 'college': profile.college,
              if (profile.degree != null) 'degree': profile.degree,
              if (profile.branch != null) 'branch': profile.branch,
              if (profile.semester != null) 'semester': profile.semester,
              if (profile.graduationYear != null)
                'graduation_year': profile.graduationYear,
              if (profile.careerGoal != null) 'career_goal': profile.careerGoal,
              if (profile.preferredJobRole != null)
                'preferred_job_role': profile.preferredJobRole,
              if (profile.preferredDomain != null)
                'preferred_domain': profile.preferredDomain,
              if (profile.targetCompanies.isNotEmpty)
                'target_companies': profile.targetCompanies,
              if (profile.programmingLanguages.isNotEmpty)
                'programming_languages': profile.programmingLanguages,
              if (profile.frameworks.isNotEmpty)
                'frameworks': profile.frameworks,
              if (profile.tools.isNotEmpty) 'tools': profile.tools,
              if (profile.skillLevels.isNotEmpty)
                'skill_levels': profile.skillLevels,
              'daily_available_hours':
                  dailyStudyHoursOverride ?? profile.dailyAvailableHours ?? 2.0,
              if (profile.learningPreference != null)
                'learning_style': profile.learningPreference,
              if (profile.preferredLanguage != null)
                'preferred_language': profile.preferredLanguage,
              if (profile.aiResponseStyle != null)
                'ai_response_style': profile.aiResponseStyle,
              if (profile.shortTermGoals.isNotEmpty)
                'short_term_goals': profile.shortTermGoals,
              if (profile.longTermGoals.isNotEmpty)
                'long_term_goals': profile.longTermGoals,
            },
      'skills': skills
          .map(
            (s) =>
                '${s.name} (${s.category}, ${s.level}, ${(s.progress * 100).round()}%)',
          )
          .toList(),
      'roadmap': {
        'title': roadmapTitle ?? 'My Learning Roadmap',
        'total_phases': phases.length,
        'completed_phases': completedPhases,
        'total_roadmap_tasks': totalRoadmapTasks,
        'completed_roadmap_tasks': completedRoadmapTasks,
        'completion_percent': totalRoadmapTasks == 0
            ? 0
            : ((completedRoadmapTasks / totalRoadmapTasks) * 100).round(),
        'phases': phases
            .map(
              (p) => {
                'title': p.title,
                'duration': p.duration,
                'completed': p.tasks.where((t) => t.completed).length,
                'total': p.tasks.length,
                'pending_tasks': p.tasks
                    .where((t) => !t.completed)
                    .map((t) => t.title)
                    .take(6)
                    .toList(),
              },
            )
            .toList(),
      },
      'tasks': {
        'total': tasks.length,
        'completed': completedStandaloneCount,
        'overdue': overdueCount,
        'pending_preview': pendingStandaloneTasks
            .map(
              (t) =>
                  '${t.title} [${t.priority.label}, ${t.estimatedHours}h${t.dueDate != null ? ', due ${t.dueDate!.toIso8601String().split('T').first}' : ''}]',
            )
            .toList(),
      },
    };

    return summary;
  }

  /// Replaces the active student context with fresh app data.
  void setStudentContext(Map<String, dynamic> context) {
    _studentContext
      ..clear()
      ..addAll(context);
  }

  /// Adds or updates student information.
  void updateStudentContext(Map<String, dynamic> context) {
    _studentContext.addAll(context);
  }

  /// Updates a single student detail.
  void updateStudentDetail(String key, dynamic value) {
    if (key.trim().isEmpty) return;
    _studentContext[key] = value;
  }

  /// Removes a student detail.
  void removeStudentDetail(String key) {
    _studentContext.remove(key);
  }

  /// Clears all student information from active context.
  void clearStudentContext() {
    _studentContext.clear();
  }

  /// Loads messages from a persisted conversation into active context.
  void loadMessages(List<Map<String, String>> messages) {
    _recentMessages
      ..clear()
      ..addAll(messages.where((m) => (m['content'] ?? '').trim().isNotEmpty));
    _trimConversation();
  }

  /// Adds a conversation message.
  void addMessage({required String role, required String content}) {
    if (content.trim().isEmpty) return;

    _recentMessages.add({'role': role, 'content': content.trim()});

    _trimConversation();
  }

  /// Keeps only the most recent conversation messages.
  void _trimConversation() {
    while (_recentMessages.length > maxConversationMessages) {
      _recentMessages.removeAt(0);
    }
  }

  /// Returns conversation messages for AI requests.
  List<Map<String, String>> getConversationContext() {
    return recentMessages;
  }

  /// Returns formatted student information.
  String getFormattedStudentContext() {
    if (_studentContext.isEmpty) {
      return 'No student profile information available.';
    }

    return _studentContext.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('\n');
  }

  /// Clears active conversation history.
  void clearConversation() {
    _recentMessages.clear();
  }

  /// Clears conversation and student context.
  void reset() {
    _recentMessages.clear();
    _studentContext.clear();
  }
}
