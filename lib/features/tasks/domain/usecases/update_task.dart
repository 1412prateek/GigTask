import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Use case for updating an existing task.
class UpdateTask {
  const UpdateTask(this._repository);

  final TaskRepository _repository;

  Future<void> call({required String uid, required Task task}) {
    return _repository.updateTask(uid: uid, task: task);
  }
}

