import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Use case for adding a new task.
class AddTask {
  const AddTask(this._repository);

  final TaskRepository _repository;

  Future<void> call({required String uid, required Task task}) {
    return _repository.addTask(uid: uid, task: task);
  }
}

