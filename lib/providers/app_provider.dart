import 'package:flutter/foundation.dart';

import '../models/roadmap_model.dart';
import '../models/skill_model.dart';
import '../models/student_profile_model.dart';
import '../services/local_storage_service.dart';

class AppProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  AppProvider(this._storage);

  List<SkillModel> _skills = [];
  List<RoadmapPhaseModel> _phases = [];
  String _roadmapTitle = 'AI & Career Learning Roadmap';
  String _roadmapDescription =
      'Build knowledge, complete projects, and develop job-ready skills.';

  StudentProfileModel? _studentProfile;

  bool _isLoading = true;

  // ==========================================
  // GETTERS
  // ==========================================

  List<SkillModel> get skills => List.unmodifiable(_skills);

  List<RoadmapPhaseModel> get phases => List.unmodifiable(_phases);

  String get roadmapTitle => _roadmapTitle;

  String get roadmapDescription => _roadmapDescription;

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
      final savedMeta = _storage.loadRoadmapMeta();

      _studentProfile = _storage.loadStudentProfile();

      _skills = savedSkills ?? _defaultSkills();
      _phases = savedRoadmap ?? _defaultRoadmap();

      if (savedMeta != null) {
        final t = savedMeta['title']?.trim() ?? '';
        final d = savedMeta['description']?.trim() ?? '';
        if (t.isNotEmpty) _roadmapTitle = t;
        if (d.isNotEmpty) _roadmapDescription = d;
      }

      if (savedSkills == null) {
        await _storage.saveSkills(_skills);
      }

      if (savedRoadmap == null) {
        await _storage.saveRoadmap(_phases);
      }
    } catch (e) {
      debugPrint('AppProvider initialize error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // STUDENT PROFILE OPERATIONS
  // ==========================================

  Future<void> saveStudentProfile(StudentProfileModel profile) async {
    await _storage.saveStudentProfile(profile);
    _studentProfile = profile;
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

    final total = _skills.fold<double>(0, (sum, skill) => sum + skill.progress);

    return total / _skills.length;
  }

  int get strongSkills =>
      _skills.where((skill) => skill.progress >= 0.75).length;

  List<String> get skillCategories {
    final categories = <String>{'All'};
    for (final skill in _skills) {
      if (skill.category.trim().isNotEmpty) {
        categories.add(skill.category.trim());
      }
    }
    return categories.toList();
  }

  List<SkillModel> getSkillsByCategory(String category) {
    if (category == 'All') return skills;

    return _skills.where((skill) => skill.category == category).toList();
  }

  // ==========================================
  // SKILL OPERATIONS
  // ==========================================

  Future<void> updateSkillProgress(String skillId, double progress) async {
    final index = _skills.indexWhere((skill) => skill.id == skillId);
    if (index == -1) return;

    final safeProgress = progress.clamp(0.0, 1.0);
    final updatedSkill = _skills[index].copyWith(
      progress: safeProgress,
      level: levelFromProgress(safeProgress),
    );

    final updated = List<SkillModel>.from(_skills);
    updated[index] = updatedSkill;

    await _storage.saveSkills(updated);
    _skills = updated;
    notifyListeners();
  }

  Future<void> updateSkill(SkillModel updatedSkill) async {
    final index = _skills.indexWhere((skill) => skill.id == updatedSkill.id);
    if (index == -1) return;

    final safeProgress = updatedSkill.progress.clamp(0.0, 1.0);
    final normalized = updatedSkill.copyWith(
      progress: safeProgress,
      level: updatedSkill.level.trim().isEmpty
          ? levelFromProgress(safeProgress)
          : updatedSkill.level.trim(),
    );

    final updated = List<SkillModel>.from(_skills);
    updated[index] = normalized;

    await _storage.saveSkills(updated);
    _skills = updated;
    notifyListeners();
  }

  Future<bool> addSkill(SkillModel skill) async {
    final nameLower = skill.name.trim().toLowerCase();
    if (_skills.any(
      (item) =>
          item.id == skill.id || item.name.trim().toLowerCase() == nameLower,
    )) {
      return false;
    }

    final updated = List<SkillModel>.from(_skills)..add(skill);
    await _storage.saveSkills(updated);
    _skills = updated;
    notifyListeners();
    return true;
  }

  Future<void> deleteSkill(String skillId) async {
    final updated = _skills.where((skill) => skill.id != skillId).toList();
    await _storage.saveSkills(updated);
    _skills = updated;
    notifyListeners();
  }

  Future<void> clearAllSkills() async {
    await _storage.saveSkills(const []);
    _skills = [];
    notifyListeners();
  }

  Future<void> restoreDefaultSkills() async {
    final defaults = _defaultSkills();
    await _storage.saveSkills(defaults);
    _skills = defaults;
    notifyListeners();
  }

  static String levelFromProgress(double progress) {
    if (progress >= 0.80) return 'Advanced';
    if (progress >= 0.50) return 'Intermediate';
    return 'Beginner';
  }

  // ==========================================
  // ROADMAP STATISTICS
  // ==========================================

  int get totalTasks {
    return _phases.fold<int>(0, (sum, phase) => sum + phase.tasks.length);
  }

  int get completedTasks {
    return _phases.fold<int>(
      0,
      (sum, phase) => sum + phase.tasks.where((task) => task.completed).length,
    );
  }

  int get completedPhases {
    return _phases
        .where(
          (phase) =>
              phase.tasks.isNotEmpty &&
              phase.tasks.every((task) => task.completed),
        )
        .length;
  }

  double get totalRoadmapHours {
    return _phases.fold<double>(
      0,
      (sum, phase) => sum + phase.totalEstimatedHours,
    );
  }

  double get completedRoadmapHours {
    return _phases.fold<double>(
      0,
      (sum, phase) =>
          sum +
          phase.tasks
              .where((t) => t.completed)
              .fold<double>(0, (s, t) => s + t.estimatedHours),
    );
  }

  double get overallProgress {
    if (totalTasks == 0) return 0;
    return completedTasks / totalTasks;
  }

  // ==========================================
  // ROADMAP OPERATIONS
  // ==========================================

  Future<void> toggleTask(String phaseId, String taskId) async {
    final phaseIndex = _phases.indexWhere((phase) => phase.id == phaseId);
    if (phaseIndex == -1) return;

    final phase = _phases[phaseIndex];
    final taskIndex = phase.tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return;

    final updatedTasks = List<RoadmapTaskModel>.from(phase.tasks);
    final task = updatedTasks[taskIndex];
    updatedTasks[taskIndex] = task.copyWith(completed: !task.completed);

    final updatedPhases = List<RoadmapPhaseModel>.from(_phases);
    updatedPhases[phaseIndex] = phase.copyWith(tasks: updatedTasks);

    await _storage.saveRoadmap(updatedPhases);
    _phases = updatedPhases;
    notifyListeners();
  }

  Future<void> replaceRoadmap(
    List<RoadmapPhaseModel> newPhases, {
    String? title,
    String? description,
  }) async {
    if (newPhases.isEmpty) {
      throw Exception('Cannot save an empty roadmap.');
    }

    await _storage.saveRoadmap(newPhases);

    if (title != null || description != null) {
      final newTitle = title?.trim().isNotEmpty == true
          ? title!.trim()
          : _roadmapTitle;
      final newDescription = description?.trim() ?? _roadmapDescription;
      await _storage.saveRoadmapMeta(
        title: newTitle,
        description: newDescription,
      );
      _roadmapTitle = newTitle;
      _roadmapDescription = newDescription;
    }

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
    _roadmapTitle = 'My Learning Roadmap';
    _roadmapDescription = 'Generate a personalized roadmap with SkillPath AI or restore the default roadmap.';
    notifyListeners();
  }

  Future<void> restoreDefaultRoadmap() async {
    final defaults = _defaultRoadmap();
    await _storage.saveRoadmap(defaults);
    await _storage.saveRoadmapMeta(
      title: 'AI & Career Learning Roadmap',
      description:
          'Build strong foundations, master ML/DL, and launch your career.',
    );
    _phases = defaults;
    _roadmapTitle = 'AI & Career Learning Roadmap';
    _roadmapDescription =
        'Build strong foundations, master ML/DL, and launch your career.';
    notifyListeners();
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
        level: 'Intermediate',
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
            description: 'Variables, loops, functions, and data types',
            estimatedHours: 6,
            priority: 'high',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_2',
            title: 'Object-Oriented Programming',
            description: 'Classes, inheritance, polymorphism, encapsulation',
            estimatedHours: 5,
            priority: 'high',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_3',
            title: 'Data Structures Basics',
            description: 'Arrays, linked lists, stacks, queues, hash maps',
            estimatedHours: 8,
            priority: 'high',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_1_4',
            title: 'Build a Python Project',
            description: 'CLI or utility app to practice problem solving',
            estimatedHours: 6,
            priority: 'medium',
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
            description: 'Vectors, matrices, dot products, eigenvalues',
            estimatedHours: 8,
            priority: 'high',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_2_2',
            title: 'Statistics and Probability',
            description: 'Distributions, Bayes theorem, hypothesis testing',
            estimatedHours: 8,
            priority: 'high',
            completed: true,
          ),
          RoadmapTaskModel(
            id: 'task_2_3',
            title: 'Calculus Fundamentals',
            description: 'Derivatives, gradients, and chain rule',
            estimatedHours: 6,
            priority: 'medium',
          ),
          RoadmapTaskModel(
            id: 'task_2_4',
            title: 'Practical Mathematics',
            description: 'Apply concepts using NumPy and Matplotlib',
            estimatedHours: 5,
            priority: 'medium',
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
            description: 'ML workflow, data preprocessing, feature engineering',
            estimatedHours: 6,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_3_2',
            title: 'Supervised Learning',
            description: 'Regression, decision trees, random forests, SVM',
            estimatedHours: 10,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_3_3',
            title: 'Unsupervised Learning',
            description: 'Clustering, K-Means, PCA, dimensionality reduction',
            estimatedHours: 8,
            priority: 'medium',
          ),
          RoadmapTaskModel(
            id: 'task_3_4',
            title: 'Model Evaluation',
            description: 'Cross-validation, confusion matrix, ROC-AUC',
            estimatedHours: 5,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_3_5',
            title: 'Build an ML Project',
            description: 'End-to-end dataset to deployed prediction model',
            estimatedHours: 10,
            priority: 'high',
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
            description: 'Perceptrons, activation functions, backpropagation',
            estimatedHours: 8,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_4_2',
            title: 'TensorFlow or PyTorch',
            description: 'Tensors, autograd, building training loops',
            estimatedHours: 10,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_4_3',
            title: 'Computer Vision',
            description: 'CNNs, transfer learning, image classification',
            estimatedHours: 8,
            priority: 'medium',
          ),
          RoadmapTaskModel(
            id: 'task_4_4',
            title: 'Natural Language Processing',
            description: 'Embeddings, transformers, text classification',
            estimatedHours: 8,
            priority: 'medium',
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
            description: 'Polish 2–3 showcase projects with clear READMEs',
            estimatedHours: 10,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_5_2',
            title: 'Publish Projects on GitHub',
            description: 'Clean commits, documentation, and demos',
            estimatedHours: 4,
            priority: 'medium',
          ),
          RoadmapTaskModel(
            id: 'task_5_3',
            title: 'Prepare Technical Resume',
            description: 'Highlight projects, skills, and measurable impact',
            estimatedHours: 4,
            priority: 'high',
          ),
          RoadmapTaskModel(
            id: 'task_5_4',
            title: 'Interview Preparation',
            description: 'Practice DSA problems and system/ML questions',
            estimatedHours: 12,
            priority: 'high',
          ),
        ],
      ),
    ];
  }
}
