import 'package:gigtask/features/tasks/domain/entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasks(String uid);
  Future<void> addTask({required String uid, required Task task});
  Future<void> updateTask({required String uid, required Task task});
  Future<void> deleteTask({required String uid, required String taskId});
  Future<void> toggleTaskCompletion({required String uid, required Task task});
  Future<void> clearCache();
}

