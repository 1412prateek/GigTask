import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Use case for toggling a task's completion status.
class ToggleTaskCompletion {
  const ToggleTaskCompletion(this._repository);

  final TaskRepository _repository;

  Future<void> call({required String uid, required Task task}) {
    return _repository.toggleTaskCompletion(uid: uid, task: task);
  }
}

