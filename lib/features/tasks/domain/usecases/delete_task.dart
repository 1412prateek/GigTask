import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Use case for deleting a task by ID.
class DeleteTask {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  Future<void> call({required String uid, required String taskId}) {
    return _repository.deleteTask(uid: uid, taskId: taskId);
  }
}

