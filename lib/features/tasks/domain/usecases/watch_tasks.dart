import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';

/// Use case for streaming tasks belonging to a user.
class WatchTasks {
  const WatchTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<Task>> call(String uid) => _repository.watchTasks(uid);
}

