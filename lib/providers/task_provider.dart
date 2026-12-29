import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../services/local_storage_service.dart';

class TaskProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  TaskProvider(this._storage);

  List<TaskModel> _tasks = [];
  bool _isLoading = true;

  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    try {
      _tasks = _storage.loadTasks();
    } catch (e) {
      debugPrint('TaskProvider initialize error: $e');
      _tasks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ==========================================
  // FILTERED GETTERS
  // ==========================================

  int get totalCount => _tasks.length;

  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;

  double get completionRate =>
      _tasks.isEmpty ? 0 : completedCount / _tasks.length;

  double get totalEstimatedHours =>
      _tasks.fold<double>(0, (sum, t) => sum + t.estimatedHours);

  double get completedEstimatedHours => _tasks
      .where((t) => t.isCompleted)
      .fold<double>(0, (sum, t) => sum + t.estimatedHours);

  List<TaskModel> get todayTasks =>
      _sortTasks(_tasks.where((t) => t.isDueToday).toList());

  List<TaskModel> get upcomingTasks =>
      _sortTasks(_tasks.where((t) => t.isUpcoming).toList());

  List<TaskModel> get overdueTasks =>
      _sortTasks(_tasks.where((t) => t.isOverdue).toList());

  List<TaskModel> get pendingTasks =>
      _sortTasks(_tasks.where((t) => !t.isCompleted).toList());

  List<TaskModel> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList()..sort(
        (a, b) => (b.completedAt ?? b.createdAt).compareTo(
          a.completedAt ?? a.createdAt,
        ),
      );

  List<TaskModel> tasksForDate(DateTime date) {
    return _sortTasks(
      _tasks
          .where(
            (t) =>
                t.dueDate != null &&
                t.dueDate!.year == date.year &&
                t.dueDate!.month == date.month &&
                t.dueDate!.day == date.day,
          )
          .toList(),
    );
  }

  List<TaskModel> filterTasks({
    String status = 'All',
    TaskPriority? priority,
    DateTime? date,
  }) {
    Iterable<TaskModel> result = _tasks;

    switch (status) {
      case 'Today':
        result = result.where((t) => t.isDueToday);
        break;
      case 'Upcoming':
        result = result.where((t) => t.isUpcoming);
        break;
      case 'Overdue':
        result = result.where((t) => t.isOverdue);
        break;
      case 'Pending':
        result = result.where((t) => !t.isCompleted);
        break;
      case 'Completed':
        result = result.where((t) => t.isCompleted);
        break;
      default:
        break;
    }

    if (priority != null) {
      result = result.where((t) => t.priority == priority);
    }

    if (date != null) {
      result = result.where(
        (t) =>
            t.dueDate != null &&
            t.dueDate!.year == date.year &&
            t.dueDate!.month == date.month &&
            t.dueDate!.day == date.day,
      );
    }

    return _sortTasks(result.toList());
  }

  List<TaskModel> _sortTasks(List<TaskModel> list) {
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.dueDate != null && b.dueDate != null) {
        final cmp = a.dueDate!.compareTo(b.dueDate!);
        if (cmp != 0) return cmp;
      } else if (a.dueDate != null) {
        return -1;
      } else if (b.dueDate != null) {
        return 1;
      }
      final priorityOrder = {
        TaskPriority.high: 0,
        TaskPriority.medium: 1,
        TaskPriority.low: 2,
      };
      return (priorityOrder[a.priority] ?? 1).compareTo(
        priorityOrder[b.priority] ?? 1,
      );
    });
    return list;
  }

  // ==========================================
  // CRUD OPERATIONS
  // ==========================================

  Future<bool> addTask(TaskModel task) async {
    if (_isDuplicate(task)) return false;

    final updated = List<TaskModel>.from(_tasks)..add(task);
    await _storage.saveTasks(updated);
    _tasks = updated;
    notifyListeners();
    return true;
  }

  /// Adds multiple tasks while skipping duplicates by title + due date.
  /// Returns the number of newly added tasks.
  Future<int> addTasks(List<TaskModel> newTasks) async {
    final updated = List<TaskModel>.from(_tasks);
    int added = 0;

    for (final task in newTasks) {
      final exists = updated.any((existing) => _sameTask(existing, task));
      if (!exists) {
        updated.add(task);
        added++;
      }
    }

    if (added > 0) {
      await _storage.saveTasks(updated);
      _tasks = updated;
      notifyListeners();
    }

    return added;
  }

  bool _isDuplicate(TaskModel task) {
    return _tasks.any((existing) => _sameTask(existing, task));
  }

  bool _sameTask(TaskModel a, TaskModel b) {
    if (a.id == b.id) return true;
    final sameTitle =
        a.title.trim().toLowerCase() == b.title.trim().toLowerCase();
    if (!sameTitle) return false;
    if (a.dueDate == null && b.dueDate == null) return true;
    if (a.dueDate == null || b.dueDate == null) return false;
    return a.dueDate!.year == b.dueDate!.year &&
        a.dueDate!.month == b.dueDate!.month &&
        a.dueDate!.day == b.dueDate!.day;
  }

  Future<void> updateTask(TaskModel task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    final updated = List<TaskModel>.from(_tasks);
    updated[index] = task;

    await _storage.saveTasks(updated);
    _tasks = updated;
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    final nextCompleted = !task.isCompleted;
    final updated = List<TaskModel>.from(_tasks);
    updated[index] = task.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? DateTime.now() : null,
    );

    await _storage.saveTasks(updated);
    _tasks = updated;
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    final updated = _tasks.where((t) => t.id != taskId).toList();
    await _storage.saveTasks(updated);
    _tasks = updated;
    notifyListeners();
  }

  Future<void> clearAllTasks() async {
    await _storage.deleteTasks();
    _tasks = [];
    notifyListeners();
  }
}
