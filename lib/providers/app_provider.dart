import 'package:flutter/foundation.dart';

import '../models/skill_model.dart';
import '../models/roadmap_model.dart';
import '../models/student_profile_model.dart';
import '../services/local_storage_service.dart';

class AppProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  AppProvider(this._storage);

  List<SkillModel> _skills = [];
  List<RoadmapPhaseModel> _phases = [];

  StudentProfileModel? _studentProfile;

  bool _isLoading = true;

  // ==========================================
  // GETTERS
  // ==========================================

  List<SkillModel> get skills => List.unmodifiable(_skills);

  List<RoadmapPhaseModel> get phases => List.unmodifiable(_phases);

  StudentProfileModel? get studentProfile => _studentProfile;

  bool get hasStudentProfile => _studentProfile != null;

  bool get isLoading => _isLoading;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  Future<void> initialize() async {
    try {
      final savedSkills = _storage.loadSkills();
      final savedRoadmap = _storage.loadRoadmap();

      _studentProfile = _storage.loadStudentProfile();

      _skills = savedSkills ?? _defaultSkills();
      _phases = savedRoadmap ?? _defaultRoadmap();

      if (savedSkills == null) {
        await _storage.saveSkills(_skills);
      }

      if (savedRoadmap == null) {
        await _storage.saveRoadmap(_phases);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // STUDENT PROFILE OPERATIONS
  // ==========================================

  Future<void> saveStudentProfile(
      StudentProfileModel profile,
      ) async {
    _studentProfile = profile;

    await _storage.saveStudentProfile(profile);

    notifyListeners();
  }

  Future<void> clearStudentProfile() async {
    await _storage.deleteStudentProfile();

    _studentProfile = null;

    notifyListeners();
  }

  // ==========================================
  // SKILL STATISTICS
  // ==========================================

  int get totalSkills => _skills.length;

  double get averageSkillProgress {
    if (_skills.isEmpty) return 0;

    final total = _skills.fold<double>(
      0,
          (sum, skill) => sum + skill.progress,
    );

    return total / _skills.length;
  }

  int get strongSkills =>
      _skills.where((skill) => skill.progress >= 0.75).length;

  List<SkillModel> getSkillsByCategory(String category) {
    if (category == 'All') return skills;

    return _skills
        .where((skill) => skill.category == category)
        .toList();
  }

  // ==========================================
  // SKILL OPERATIONS
  // ==========================================

  Future<void> updateSkillProgress(
      String skillId,
      double progress,
      ) async {
    final index = _skills.indexWhere(
          (skill) => skill.id == skillId,
    );

    if (index == -1) return;

    final safeProgress = progress.clamp(0.0, 1.0);

    final updatedSkill = _skills[index].copyWith(
      progress: safeProgress,
      level: _levelFromProgress(safeProgress),
    );

    _skills[index] = updatedSkill;

    notifyListeners();

    await _storage.saveSkills(_skills);
  }

  Future<void> addSkill(SkillModel skill) async {
    if (_skills.any((item) => item.id == skill.id)) return;

    _skills.add(skill);

    notifyListeners();

    await _storage.saveSkills(_skills);
  }

  Future<void> deleteSkill(String skillId) async {
    _skills.removeWhere((skill) => skill.id == skillId);

    notifyListeners();

    await _storage.saveSkills(_skills);
  }

  String _levelFromProgress(double progress) {
    if (progress >= 0.85) return 'Advanced';
    if (progress >= 0.60) return 'Intermediate';

    return 'Beginner';
  }

  // ==========================================
  // ROADMAP STATISTICS
  // ==========================================

  int get totalTasks {
    return _phases.fold<int>(
      0,
          (sum, phase) => sum + phase.tasks.length,
    );
  }

  int get completedTasks {
    return _phases.fold<int>(
      0,
          (sum, phase) =>
      sum + phase.tasks.where((task) => task.completed).length,
    );
  }

  int get completedPhases {
    return _phases.where(
          (phase) =>
      phase.tasks.isNotEmpty &&
          phase.tasks.every((task) => task.completed),
    ).length;
  }

  double get overallProgress {
    if (totalTasks == 0) return 0;

    return completedTasks / totalTasks;
  }

  // ==========================================
  // ROADMAP OPERATIONS
  // ==========================================

  Future<void> toggleTask(
      String phaseId,
      String taskId,
      ) async {
    final phaseIndex = _phases.indexWhere(
          (phase) => phase.id == phaseId,
    );

    if (phaseIndex == -1) return;

    final phase = _phases[phaseIndex];

    final taskIndex = phase.tasks.indexWhere(
          (task) => task.id == taskId,
    );

    if (taskIndex == -1) return;

    final updatedTasks = List<RoadmapTaskModel>.from(
      phase.tasks,
    );

    final task = updatedTasks[taskIndex];

    updatedTasks[taskIndex] = task.copyWith(
      completed: !task.completed,
    );

    _phases[phaseIndex] = phase.copyWith(
      tasks: updatedTasks,
    );

    notifyListeners();

    await _storage.saveRoadmap(_phases);
  }

  // ==========================================
  // DEFAULT SKILLS
  // ==========================================

  List<SkillModel> _defaultSkills() {
    return const [
      SkillModel(
        id: 'python',
        name: 'Python',
        category: 'Programming',
        level: 'Advanced',
        progress: 0.85,
        iconName: 'code',
      ),
      SkillModel(
        id: 'cpp',
        name: 'C++',
        category: 'Programming',
        level: 'Intermediate',
        progress: 0.65,
        iconName: 'terminal',
      ),
      SkillModel(
        id: 'dart',
        name: 'Dart',
        category: 'Programming',
        level: 'Intermediate',
        progress: 0.60,
        iconName: 'code',
      ),
      SkillModel(
        id: 'flutter',
        name: 'Flutter',
        category: 'Development',
        level: 'Intermediate',
        progress: 0.70,
        iconName: 'phone_android',
      ),
      SkillModel(
        id: 'sql',
        name: 'SQL',
        category: 'Database',
        level: 'Beginner',
        progress: 0.35,
        iconName: 'storage',
      ),
      SkillModel(
        id: 'ml',
        name: 'Machine Learning',
        category: 'AI & ML',
        level: 'Beginner',
        progress: 0.25,
        iconName: 'psychology',
      ),
      SkillModel(
        id: 'dsa',
        name: 'Data Structures',
        category: 'Programming',
        level: 'Beginner',
        progress: 0.55,
        iconName: 'account_tree',
      ),
      SkillModel(
        id: 'git',
        name: 'Git & GitHub',
        category: 'Development',
        level: 'Intermediate',
        progress: 0.60,
        iconName: 'cloud',
      ),
    ];
  }

  // ==========================================
// ROADMAP MANAGEMENT
// ==========================================

  Future<void> replaceRoadmap(List<RoadmapPhaseModel> newPhases) async {
    if (newPhases.isEmpty) return;

    await _storage.saveRoadmap(newPhases);

    _phases = List<RoadmapPhaseModel>.from(newPhases);

    notifyListeners();
  }

  Future<void> resetRoadmapProgress() async {
    final resetPhases = _phases.map((phase) {
      final resetTasks = phase.tasks.map((task) {
        return task.copyWith(completed: false);
      }).toList();

      return phase.copyWith(tasks: resetTasks);
    }).toList();

    await _storage.saveRoadmap(resetPhases);

    _phases = resetPhases;

    notifyListeners();
  }

  Future<void> clearRoadmap() async {
    await _storage.deleteRoadmap();

    _phases = [];

    notifyListeners();
  }

  Future<void> restoreDefaultRoadmap() async {
    final defaults = _defaultRoadmap();

    await _storage.saveRoadmap(defaults);

    _phases = defaults;

    notifyListeners();
  }

  // ==========================================
  // DEFAULT ROADMAP
  // ==========================================

  List<RoadmapPhaseModel> _defaultRoadmap() {
    return const [
      RoadmapPhaseModel(
        id: 'phase_1',
        title: 'Programming Foundations',
        subtitle: 'Build strong programming fundamentals',
        duration: '4 weeks',
        tasks: [
          RoadmapTaskModel(
            id: 'task_1_1',
            title: 'Python Fundamentals',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_2',
            title: 'Object-Oriented Programming',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_3',
            title: 'Data Structures Basics',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_4',
            title: 'Build a Python Project',
            completed: true,
          ),
        ],
      ),
      RoadmapPhaseModel(
        id: 'phase_2',
        title: 'Mathematics for AI',
        subtitle: 'Learn the mathematics behind machine learning',
        duration: '5 weeks',
        tasks: [
          RoadmapTaskModel(
            id: 'task_2_1',
            title: 'Linear Algebra',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_2_2',
            title: 'Statistics and Probability',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_2_3',
            title: 'Calculus Fundamentals',
          ),
          RoadmapTaskModel(
            id: 'task_2_4',
            title: 'Practical Mathematics',
          ),
        ],
      ),
      RoadmapPhaseModel(
        id: 'phase_3',
        title: 'Machine Learning',
        subtitle: 'Understand and implement ML algorithms',
        duration: '8 weeks',
        tasks: [
          RoadmapTaskModel(
            id: 'task_3_1',
            title: 'Introduction to Machine Learning',
          ),
          RoadmapTaskModel(
            id: 'task_3_2',
            title: 'Supervised Learning',
          ),
          RoadmapTaskModel(
            id: 'task_3_3',
            title: 'Unsupervised Learning',
          ),
          RoadmapTaskModel(
            id: 'task_3_4',
            title: 'Model Evaluation',
          ),
          RoadmapTaskModel(
            id: 'task_3_5',
            title: 'Build an ML Project',
          ),
        ],
      ),
      RoadmapPhaseModel(
        id: 'phase_4',
        title: 'Deep Learning',
        subtitle: 'Explore neural networks and modern AI',
        duration: '8 weeks',
        tasks: [
          RoadmapTaskModel(
            id: 'task_4_1',
            title: 'Neural Network Fundamentals',
          ),
          RoadmapTaskModel(
            id: 'task_4_2',
            title: 'TensorFlow or PyTorch',
          ),
          RoadmapTaskModel(
            id: 'task_4_3',
            title: 'Computer Vision',
          ),
          RoadmapTaskModel(
            id: 'task_4_4',
            title: 'Natural Language Processing',
          ),
        ],
      ),
      RoadmapPhaseModel(
        id: 'phase_5',
        title: 'Portfolio and Career',
        subtitle: 'Turn your knowledge into practical experience',
        duration: '4 weeks',
        tasks: [
          RoadmapTaskModel(
            id: 'task_5_1',
            title: 'Build Portfolio Projects',
          ),
          RoadmapTaskModel(
            id: 'task_5_2',
            title: 'Publish Projects on GitHub',
          ),
          RoadmapTaskModel(
            id: 'task_5_3',
            title: 'Prepare Technical Resume',
          ),
          RoadmapTaskModel(
            id: 'task_5_4',
            title: 'Interview Preparation',
          ),
        ],
      ),
    ];
  }
}