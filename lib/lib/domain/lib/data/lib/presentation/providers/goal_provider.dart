import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../data/goal_repository.dart';
import '../../domain/saving_goal.dart';

class GoalProvider extends ChangeNotifier {
  final GoalRepository _repository;
  final Uuid _uuid = const Uuid();

  List<SavingGoal> _goals = [];

  GoalProvider(this._repository) {
    load();
  }

  List<SavingGoal> get goals => List.unmodifiable(_goals);

  List<SavingGoal> get activeGoals =>
      _goals.where((goal) => !goal.isCompleted).toList();

  int get totalSavedActive =>
      activeGoals.fold(0, (sum, goal) => sum + goal.totalSaved);

  int get totalTargetActive =>
      activeGoals.fold(0, (sum, goal) => sum + goal.targetAmount);

  double get overallProgress {
    if (totalTargetActive == 0) return 0;
    return (totalSavedActive / totalTargetActive)
        .clamp(0.0, 1.0);
  }

  SavingGoal? byId(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  void load() {
    _goals = _repository.getAll();
    notifyListeners();
  }

  Future<void> addGoal({
    required String name,
    required int targetAmount,
    required int durationWeeks,
    required SavingMode mode,
  }) async {
    final goal = SavingGoal(
      id: _uuid.v4(),
      name: name,
      targetAmount: targetAmount,
      durationWeeks: durationWeeks,
      mode: mode,
      createdAt: DateTime.now(),
    );

    await _repository.save(goal);
    _goals.insert(0, goal);
    notifyListeners();
  }

  Future<void> markPaid(String id, int week) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index == -1) return;

    final goal = _goals[index];

    if (week < 1 ||
        week > goal.durationWeeks ||
        goal.paidWeeks.containsKey(week)) {
      return;
    }

    final paid = Map<int, DateTime>.from(goal.paidWeeks);
    paid[week] = DateTime.now();

    final updated = goal.copyWith(paidWeeks: paid);

    await _repository.save(updated);
    _goals[index] = updated;
    notifyListeners();
  }

  Future<void> undoPaid(String id, int week) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index == -1) return;

    final paid = Map<int, DateTime>.from(_goals[index].paidWeeks);
    paid.remove(week);

    final updated = _goals[index].copyWith(paidWeeks: paid);

    await _repository.save(updated);
    _goals[index] = updated;
    notifyListeners();
  }

  Future<void> setReminder(
    String id,
    ReminderSetting? reminder,
  ) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index == -1) return;

    final updated = _goals[index].copyWith(
      reminder: reminder,
      clearReminder: reminder == null,
    );

    await _repository.save(updated);
    _goals[index] = updated;
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    await _repository.delete(id);
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }
}
