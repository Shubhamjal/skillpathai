import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/skill_model.dart';
import '../models/roadmap_model.dart';
import '../models/student_profile_model.dart';

class LocalStorageService {
  static const String _skillsKey = 'skillpath_skills_v1';
  static const String _roadmapKey = 'skillpath_roadmap_v1';
  static const String _studentProfileKey = 'skillpath_student_profile_v1';

  late final SharedPreferences _preferences;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // ==========================================
  // STUDENT PROFILE
  // ==========================================

  Future<void> saveStudentProfile(StudentProfileModel profile) async {
    final encoded = jsonEncode(profile.toJson());

    await _preferences.setString(_studentProfileKey, encoded);
  }

  StudentProfileModel? loadStudentProfile() {
    final data = _preferences.getString(_studentProfileKey);

    if (data == null) return null;

    try {
      final decoded = jsonDecode(data);

      if (decoded is! Map) return null;

      return StudentProfileModel.fromJson(
        Map<String, dynamic>.from(decoded),
      );
    } catch (_) {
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
    final encoded = jsonEncode(
      skills.map((skill) => skill.toJson()).toList(),
    );

    await _preferences.setString(_skillsKey, encoded);
  }

  List<SkillModel>? loadSkills() {
    final data = _preferences.getString(_skillsKey);

    if (data == null) return null;

    try {
      final decoded = jsonDecode(data) as List<dynamic>;

      return decoded
          .map(
            (item) => SkillModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList();
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // ROADMAP
  // ==========================================

  Future<void> saveRoadmap(
      List<RoadmapPhaseModel> phases,
      ) async {
    final encoded = jsonEncode(
      phases.map((phase) => phase.toJson()).toList(),
    );

    await _preferences.setString(_roadmapKey, encoded);
  }

  List<RoadmapPhaseModel>? loadRoadmap() {
    final data = _preferences.getString(_roadmapKey);

    if (data == null) return null;

    try {
      final decoded = jsonDecode(data) as List<dynamic>;

      return decoded
          .map(
            (item) => RoadmapPhaseModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteRoadmap() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roadmapKey);
  }
}