import 'dart:async';

import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:gigtask/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:gigtask/features/tasks/data/models/task_model.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Repository coordinating Firestore streams and Hive offline caching.
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final TaskRemoteDataSource _remoteDataSource;
  final TaskLocalDataSource _localDataSource;

  @override
  Stream<List<Task>> watchTasks(String uid) {
    late StreamController<List<Task>> controller;
    StreamSubscription<List<TaskModel>>? subscription;
    var hasEmittedCache = false;

    controller = StreamController<List<Task>>(
      onListen: () {
        try {
          final cached = _localDataSource.getCachedTasks(uid);
          if (cached.isNotEmpty) {
            hasEmittedCache = true;
            controller.add(cached.map((m) => m.toEntity()).toList());
          }
        } catch (_) {
          // Ignore cache read error and proceed with remote stream.
        }

        subscription = _remoteDataSource.watchTasks(uid).listen(
          (models) async {
            try {
              await _localDataSource.cacheTasks(uid, models);
            } catch (_) {
              // Cache write failure should not block live Firestore updates.
            }
            if (!controller.isClosed) {
              controller.add(models.map((m) => m.toEntity()).toList());
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed) {
              if (!hasEmittedCache) {
                controller.addError(
                  error is Failure
                      ? error
                      : const ServerFailure('Unable to load tasks.'),
                  stackTrace,
                );
              }
            }
          },
        );
      },
      onCancel: () async {
        await subscription?.cancel();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> addTask({required String uid, required Task task}) {
    return _remoteDataSource.addTask(
      uid: uid,
      task: TaskModel.fromEntity(task),
    );
  }

  @override
  Future<void> updateTask({required String uid, required Task task}) {
    return _remoteDataSource.updateTask(
      uid: uid,
      task: TaskModel.fromEntity(task),
    );
  }

  @override
  Future<void> deleteTask({required String uid, required String taskId}) {
    return _remoteDataSource.deleteTask(uid: uid, taskId: taskId);
  }

  @override
  Future<void> toggleTaskCompletion({
    required String uid,
    required Task task,
  }) {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    return updateTask(uid: uid, task: updated);
  }

  @override
  Future<void> clearCache() => _localDataSource.clearCache();
}
