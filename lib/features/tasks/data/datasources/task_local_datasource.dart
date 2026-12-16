import 'dart:convert';

import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/features/tasks/data/models/task_model.dart';
import 'package:hive/hive.dart';

/// Local cache data source storing per-user task lists as JSON in Hive.
class TaskLocalDataSource {
  const TaskLocalDataSource(this._box);

  final Box<String> _box;

  List<TaskModel> getCachedTasks(String uid) {
    try {
      final raw = _box.get(uid);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => TaskModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const CacheFailure('Failed to read cached tasks.');
    }
  }

  Future<void> cacheTasks(String uid, List<TaskModel> tasks) async {
    try {
      final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
      await _box.put(uid, encoded);
    } catch (_) {
      throw const CacheFailure('Failed to save tasks locally.');
    }
  }

  Future<void> clearCache() async {
    try {
      await _box.clear();
    } catch (_) {
      throw const CacheFailure('Failed to clear local task cache.');
    }
  }
}

