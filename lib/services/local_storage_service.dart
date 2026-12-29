import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_conversation_model.dart';
import '../models/roadmap_model.dart';
import '../models/skill_model.dart';
import '../models/student_profile_model.dart';
import '../models/study_plan_model.dart';
import '../models/task_model.dart';

class LocalStorageService {
  static const String _skillsKey = 'skillpath_skills_v1';
  static const String _roadmapKey = 'skillpath_roadmap_v1';
  static const String _roadmapMetaKey = 'skillpath_roadmap_meta_v1';
  static const String _studentProfileKey = 'skillpath_student_profile_v1';
  static const String _tasksKey = 'skillpath_tasks_v1';
  static const String _studyPlansKey = 'skillpath_study_plans_v1';
  static const String _aiConfigKey = 'skillpath_ai_config_v1';
  static const String _aiConversationsKey = 'skillpath_ai_conversations_v1';
  static const String _themeModeKey = 'skillpath_theme_mode_v1';

  late SharedPreferences _preferences;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    _preferences = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ==========================================
  // THEME MODE
  // ==========================================

  Future<void> saveThemeMode(String mode) async {
    await _preferences.setString(_themeModeKey, mode);
  }

  String? loadThemeMode() {
    return _preferences.getString(_themeModeKey);
  }

  // ==========================================
  // STUDENT PROFILE
  // ==========================================

  Future<void> saveStudentProfile(StudentProfileModel profile) async {
    final encoded = jsonEncode(profile.toJson());
    final ok = await _preferences.setString(_studentProfileKey, encoded);
    if (!ok) {
      throw Exception('Failed to save student profile to local storage.');
    }
  }

  StudentProfileModel? loadStudentProfile() {
    final data = _preferences.getString(_studentProfileKey);
    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map) return null;
      return StudentProfileModel.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e) {
      debugPrint('Failed to decode student profile: $e');
      return null;
    }
  }

  bool hasStudentProfile() {
    return loadStudentProfile() != null;
  }

  Future<void> deleteStudentProfile() async {
    await _preferences.remove(_studentProfileKey);
  }

  // ==========================================
  // SKILLS
  // ==========================================

  Future<void> saveSkills(List<SkillModel> skills) async {
    final encoded = jsonEncode(skills.map((skill) => skill.toJson()).toList());
    final ok = await _preferences.setString(_skillsKey, encoded);
    if (!ok) {
      throw Exception('Failed to save skills to local storage.');
    }
  }

  List<SkillModel>? loadSkills() {
    final data = _preferences.getString(_skillsKey);
    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((item) => SkillModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (e) {
      debugPrint('Failed to decode skills: $e');
      return null;
    }
  }

  Future<void> deleteSkills() async {
    await _preferences.remove(_skillsKey);
  }

  // ==========================================
  // ROADMAP
  // ==========================================

  Future<void> saveRoadmap(List<RoadmapPhaseModel> phases) async {
    final encoded = jsonEncode(phases.map((phase) => phase.toJson()).toList());
    final ok = await _preferences.setString(_roadmapKey, encoded);
    if (!ok) {
      throw Exception('Failed to save roadmap to local storage.');
    }
  }

  List<RoadmapPhaseModel>? loadRoadmap() {
    final data = _preferences.getString(_roadmapKey);
    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                RoadmapPhaseModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (e) {
      debugPrint('Failed to decode roadmap: $e');
      return null;
    }
  }

  Future<void> saveRoadmapMeta({
    required String title,
    required String description,
  }) async {
    final encoded = jsonEncode({'title': title, 'description': description});
    await _preferences.setString(_roadmapMetaKey, encoded);
  }

  Map<String, String>? loadRoadmapMeta() {
    final data = _preferences.getString(_roadmapMetaKey);
    if (data == null) return null;
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map) return null;
      return {
        'title': decoded['title']?.toString() ?? '',
        'description': decoded['description']?.toString() ?? '',
      };
    } catch (e) {
      debugPrint('Failed to decode roadmap meta: $e');
      return null;
    }
  }

  Future<void> deleteRoadmap() async {
    await _preferences.remove(_roadmapKey);
    await _preferences.remove(_roadmapMetaKey);
  }

  // ==========================================
  // TASKS
  // ==========================================

  Future<void> saveTasks(List<TaskModel> tasks) async {
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    final ok = await _preferences.setString(_tasksKey, encoded);
    if (!ok) {
      throw Exception('Failed to save tasks to local storage.');
    }
  }

  List<TaskModel> loadTasks() {
    final data = _preferences.getString(_tasksKey);
    if (data == null) return [];

    try {
      final decoded = jsonDecode(data);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => TaskModel.fromJson(Map<String, dynamic>.from(item)))
          .where((task) => task.id.isNotEmpty && task.title.trim().isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Failed to decode tasks: $e');
      return [];
    }
  }

  Future<void> deleteTasks() async {
    await _preferences.remove(_tasksKey);
  }

  // ==========================================
  // STUDY PLANS
  // ==========================================

  Future<void> saveStudyPlans(List<StudyPlanModel> plans) async {
    final encoded = jsonEncode(plans.map((p) => p.toJson()).toList());
    final ok = await _preferences.setString(_studyPlansKey, encoded);
    if (!ok) {
      throw Exception('Failed to save study plans to local storage.');
    }
  }

  List<StudyPlanModel> loadStudyPlans() {
    final data = _preferences.getString(_studyPlansKey);
    if (data == null) return [];

    try {
      final decoded = jsonDecode(data);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map(
            (item) => StudyPlanModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((plan) => plan.id.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Failed to decode study plans: $e');
      return [];
    }
  }

  Future<void> deleteStudyPlans() async {
    await _preferences.remove(_studyPlansKey);
  }

  // ==========================================
  // AI CONFIG
  // ==========================================

  Future<void> saveAIConfigJson(Map<String, dynamic> config) async {
    final encoded = jsonEncode(config);
    final ok = await _preferences.setString(_aiConfigKey, encoded);
    if (!ok) {
      throw Exception('Failed to save AI configuration.');
    }
  }

  Map<String, dynamic>? loadAIConfigJson() {
    final data = _preferences.getString(_aiConfigKey);
    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (e) {
      debugPrint('Failed to decode AI config: $e');
      return null;
    }
  }

  Future<void> deleteAIConfig() async {
    await _preferences.remove(_aiConfigKey);
  }

  // ==========================================
  // AI CONVERSATIONS
  // ==========================================

  Future<void> saveConversations(
    List<AIConversationModel> conversations,
  ) async {
    // Cap stored conversations to prevent unbounded SharedPreferences growth.
    final capped = conversations.take(25).toList();
    final encoded = jsonEncode(capped.map((c) => c.toJson()).toList());
    await _preferences.setString(_aiConversationsKey, encoded);
  }

  List<AIConversationModel> loadConversations() {
    final data = _preferences.getString(_aiConversationsKey);
    if (data == null) return [];

    try {
      final decoded = jsonDecode(data);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                AIConversationModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((c) => c.id.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Failed to decode AI conversations: $e');
      return [];
    }
  }

  Future<void> deleteConversations() async {
    await _preferences.remove(_aiConversationsKey);
  }
}
