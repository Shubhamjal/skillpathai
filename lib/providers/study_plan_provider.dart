import 'package:flutter/foundation.dart';

import '../models/study_plan_model.dart';
import '../services/local_storage_service.dart';

class StudyPlanProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  StudyPlanProvider(this._storage);

  List<StudyPlanModel> _plans = [];
  bool _isLoading = true;

  List<StudyPlanModel> get plans => List.unmodifiable(_plans);
  bool get isLoading => _isLoading;

  StudyPlanModel? get activePlan => _plans.isEmpty ? null : _plans.first;

  Future<void> initialize() async {
    try {
      _plans = _storage.loadStudyPlans();
    } catch (e) {
      debugPrint('StudyPlanProvider initialize error: $e');
      _plans = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<StudySessionModel> get allSessions {
    return _plans.expand((plan) => plan.sessions).toList();
  }

  List<StudySessionModel> sessionsForDate(DateTime date) {
    return allSessions
        .where(
          (s) =>
              s.date.year == date.year &&
              s.date.month == date.month &&
              s.date.day == date.day,
        )
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  double get totalPlannedHours =>
      allSessions.fold<double>(0, (sum, s) => sum + s.durationHours);

  double get totalCompletedHours => allSessions
      .where((s) => s.isCompleted)
      .fold<double>(0, (sum, s) => sum + s.durationHours);

  int get completedSessionsCount =>
      allSessions.where((s) => s.isCompleted).length;

  int get totalSessionsCount => allSessions.length;

  Future<void> savePlan(StudyPlanModel plan) async {
    final updated = List<StudyPlanModel>.from(_plans);
    final index = updated.indexWhere((p) => p.id == plan.id);
    if (index >= 0) {
      updated[index] = plan;
    } else {
      updated.insert(0, plan);
    }

    await _storage.saveStudyPlans(updated);
    _plans = updated;
    notifyListeners();
  }

  Future<void> addSession(String planId, StudySessionModel session) async {
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) return;

    final plan = _plans[index];
    final updatedSessions = List<StudySessionModel>.from(plan.sessions)
      ..add(session);
    final updated = List<StudyPlanModel>.from(_plans);
    updated[index] = plan.copyWith(sessions: updatedSessions);

    await _storage.saveStudyPlans(updated);
    _plans = updated;
    notifyListeners();
  }

  Future<void> toggleSessionCompletion(String planId, String sessionId) async {
    final planIndex = _plans.indexWhere((p) => p.id == planId);
    if (planIndex == -1) return;

    final plan = _plans[planIndex];
    final sessionIndex = plan.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final updatedSessions = List<StudySessionModel>.from(plan.sessions);
    final session = updatedSessions[sessionIndex];
    updatedSessions[sessionIndex] = session.copyWith(
      isCompleted: !session.isCompleted,
    );

    final updated = List<StudyPlanModel>.from(_plans);
    updated[planIndex] = plan.copyWith(sessions: updatedSessions);

    await _storage.saveStudyPlans(updated);
    _plans = updated;
    notifyListeners();
  }

  Future<void> toggleSessionById(String sessionId) async {
    for (final plan in _plans) {
      if (plan.sessions.any((s) => s.id == sessionId)) {
        await toggleSessionCompletion(plan.id, sessionId);
        return;
      }
    }
  }

  Future<void> deletePlan(String planId) async {
    final updated = _plans.where((p) => p.id != planId).toList();
    await _storage.saveStudyPlans(updated);
    _plans = updated;
    notifyListeners();
  }

  Future<void> clearAllPlans() async {
    await _storage.deleteStudyPlans();
    _plans = [];
    notifyListeners();
  }
}
