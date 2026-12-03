import 'dart:convert';
import 'package:hive/hive.dart';
import '../core/constants.dart';
import '../domain/saving_goal.dart';

class GoalRepository {
  Box<String> get _box => Hive.box<String>(goalsBoxName);

  List<SavingGoal> getAll() {
    final list = _box.values
        .map((s) => SavingGoal.fromMap(
              jsonDecode(s) as Map<String, dynamic>,
            ))
        .toList();

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> save(SavingGoal goal) =>
      _box.put(goal.id, jsonEncode(goal.toMap()));

  Future<void> delete(String id) => _box.delete(id);
}
