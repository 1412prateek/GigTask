import 'package:flutter_test/flutter_test.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';
import 'package:gigtask/features/tasks/presentation/providers/task_providers.dart';

void main() {
  final baseDate = DateTime(2026, 12, 15, 10, 0);

  final tasks = [
    Task(
      id: '1',
      title: 'Later high incomplete',
      dueDate: baseDate.add(const Duration(hours: 6)),
      priority: TaskPriority.high,
      isCompleted: false,
      createdAt: baseDate,
    ),
    Task(
      id: '2',
      title: 'Earlier medium completed',
      dueDate: baseDate.add(const Duration(hours: 1)),
      priority: TaskPriority.medium,
      isCompleted: true,
      createdAt: baseDate,
    ),
    Task(
      id: '3',
      title: 'Tie-breaker newer',
      dueDate: baseDate.add(const Duration(hours: 3)),
      priority: TaskPriority.low,
      isCompleted: false,
      createdAt: baseDate.add(const Duration(minutes: 10)),
    ),
    Task(
      id: '4',
      title: 'Tie-breaker older',
      dueDate: baseDate.add(const Duration(hours: 3)),
      priority: TaskPriority.high,
      isCompleted: false,
      createdAt: baseDate.add(const Duration(minutes: 2)),
    ),
  ];

  group('filterAndSortTasks', () {
    test('sorts by dueDate ascending and tie-breaks by createdAt', () {
      final result = filterAndSortTasks(tasks);
      expect(result.map((t) => t.id).toList(), ['2', '4', '3', '1']);
    });

    test('filters by priority only', () {
      final result = filterAndSortTasks(tasks, priority: TaskPriority.high);
      expect(result.map((t) => t.id).toList(), ['4', '1']);
    });

    test('filters by status only', () {
      final completed = filterAndSortTasks(
        tasks,
        status: StatusFilter.completed,
      );
      expect(completed.map((t) => t.id).toList(), ['2']);

      final incomplete = filterAndSortTasks(
        tasks,
        status: StatusFilter.incomplete,
      );
      expect(incomplete.map((t) => t.id).toList(), ['4', '3', '1']);
    });

    test('combines priority and status filters with AND logic', () {
      final result = filterAndSortTasks(
        tasks,
        priority: TaskPriority.high,
        status: StatusFilter.incomplete,
      );
      expect(result.map((t) => t.id).toList(), ['4', '1']);

      final empty = filterAndSortTasks(
        tasks,
        priority: TaskPriority.high,
        status: StatusFilter.completed,
      );
      expect(empty, isEmpty);
    });
  });
}

