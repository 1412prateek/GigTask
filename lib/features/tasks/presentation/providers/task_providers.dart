import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gigtask/core/utils/date_utils.dart';
import 'package:gigtask/features/auth/presentation/providers/auth_providers.dart';
import 'package:gigtask/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:gigtask/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:gigtask/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/domain/repositories/task_repository.dart';
import 'package:gigtask/features/tasks/domain/usecases/add_task.dart';
import 'package:gigtask/features/tasks/domain/usecases/delete_task.dart';
import 'package:gigtask/features/tasks/domain/usecases/toggle_task_completion.dart';
import 'package:gigtask/features/tasks/domain/usecases/update_task.dart';
import 'package:gigtask/features/tasks/domain/usecases/watch_tasks.dart';

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>(
  (ref) => TaskRemoteDataSource(ref.watch(firestoreProvider)),
);

final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>(
  (ref) => TaskLocalDataSource(ref.watch(hiveBoxProvider)),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepositoryImpl(
    ref.watch(taskRemoteDataSourceProvider),
    ref.watch(taskLocalDataSourceProvider),
  ),
);

final watchTasksUseCaseProvider = Provider<WatchTasks>(
  (ref) => WatchTasks(ref.watch(taskRepositoryProvider)),
);

final addTaskUseCaseProvider = Provider<AddTask>(
  (ref) => AddTask(ref.watch(taskRepositoryProvider)),
);

final updateTaskUseCaseProvider = Provider<UpdateTask>(
  (ref) => UpdateTask(ref.watch(taskRepositoryProvider)),
);

final deleteTaskUseCaseProvider = Provider<DeleteTask>(
  (ref) => DeleteTask(ref.watch(taskRepositoryProvider)),
);

final toggleTaskCompletionUseCaseProvider = Provider<ToggleTaskCompletion>(
  (ref) => ToggleTaskCompletion(ref.watch(taskRepositoryProvider)),
);

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value(const []);
  }
  return ref.watch(watchTasksUseCaseProvider)(user.uid);
});

class PriorityFilterNotifier extends Notifier<TaskPriority?> {
  @override
  TaskPriority? build() => null;

  void setPriority(TaskPriority? priority) => state = priority;
}

final priorityFilterProvider =
    NotifierProvider<PriorityFilterNotifier, TaskPriority?>(
      PriorityFilterNotifier.new,
    );

class StatusFilterNotifier extends Notifier<StatusFilter> {
  @override
  StatusFilter build() => StatusFilter.all;

  void setStatus(StatusFilter status) => state = status;
}

final statusFilterProvider =
    NotifierProvider<StatusFilterNotifier, StatusFilter>(
      StatusFilterNotifier.new,
    );

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Pure client-side filtering and ascending due-date sorting (tie-broken by
/// [Task.createdAt]).
List<Task> filterAndSortTasks(
  List<Task> tasks, {
  TaskPriority? priority,
  StatusFilter status = StatusFilter.all,
  String query = '',
}) {
  final normalizedQuery = query.trim().toLowerCase();

  final filtered = tasks.where((task) {
    if (priority != null && task.priority != priority) {
      return false;
    }
    switch (status) {
      case StatusFilter.all:
        break;
      case StatusFilter.incomplete:
        if (task.isCompleted) return false;
      case StatusFilter.completed:
        if (!task.isCompleted) return false;
    }
    if (normalizedQuery.isNotEmpty) {
      final inTitle = task.title.toLowerCase().contains(normalizedQuery);
      final inDesc = task.description.toLowerCase().contains(normalizedQuery);
      if (!inTitle && !inDesc) return false;
    }
    return true;
  }).toList();

  filtered.sort((a, b) {
    final dueCompare = a.dueDate.compareTo(b.dueDate);
    if (dueCompare != 0) return dueCompare;
    return a.createdAt.compareTo(b.createdAt);
  });

  return filtered;
}

final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);
  final priority = ref.watch(priorityFilterProvider);
  final status = ref.watch(statusFilterProvider);
  final query = ref.watch(searchQueryProvider);

  return tasksAsync.whenData(
    (tasks) => filterAndSortTasks(
      tasks,
      priority: priority,
      status: status,
      query: query,
    ),
  );
});

class TaskSummary {
  const TaskSummary({
    required this.total,
    required this.completed,
    required this.overdue,
    required this.remaining,
  });

  final int total;
  final int completed;
  final int overdue;
  final int remaining;
}

final taskSummaryProvider = Provider<TaskSummary>((ref) {
  final tasks = ref.watch(tasksStreamProvider).value ?? const [];
  final now = DateTime.now();
  var completed = 0;
  var overdue = 0;

  for (final task in tasks) {
    if (task.isCompleted) {
      completed++;
    } else if (AppDateUtils.isOverdue(
      task.dueDate,
      isCompleted: false,
      now: now,
    )) {
      overdue++;
    }
  }

  return TaskSummary(
    total: tasks.length,
    completed: completed,
    overdue: overdue,
    remaining: tasks.length - completed,
  );
});

/// Handles task mutations (add, update, delete, toggle, undo).
class TaskController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  String? get _uid => ref.read(authStateProvider).value?.uid;

  Future<bool> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
    bool isCompleted = false,
  }) async {
    final uid = _uid;
    if (uid == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final task = Task(
        id: '',
        title: title.trim(),
        description: description.trim(),
        dueDate: dueDate,
        priority: priority,
        isCompleted: isCompleted,
        createdAt: DateTime.now(),
      );
      await ref.read(addTaskUseCaseProvider)(uid: uid, task: task);
    });
    return !state.hasError;
  }

  Future<bool> updateTask(Task task) async {
    final uid = _uid;
    if (uid == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(updateTaskUseCaseProvider)(uid: uid, task: task);
    });
    return !state.hasError;
  }

  Future<bool> deleteTask(String taskId) async {
    final uid = _uid;
    if (uid == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(deleteTaskUseCaseProvider)(uid: uid, taskId: taskId);
    });
    return !state.hasError;
  }

  Future<bool> restoreTask(Task task) async {
    final uid = _uid;
    if (uid == null) return false;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(addTaskUseCaseProvider)(uid: uid, task: task);
    });
    return !state.hasError;
  }

  Future<void> toggleCompletion(Task task) async {
    final uid = _uid;
    if (uid == null) return;

    state = await AsyncValue.guard(() async {
      await ref.read(toggleTaskCompletionUseCaseProvider)(uid: uid, task: task);
    });
  }
}

final taskControllerProvider = AsyncNotifierProvider<TaskController, void>(
  TaskController.new,
);
