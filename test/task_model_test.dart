import 'package:flutter_test/flutter_test.dart';
import 'package:gigtask/features/tasks/data/models/task_model.dart';
import 'package:gigtask/features/tasks/domain/entities/task.dart';

void main() {
  group('TaskModel JSON serialization', () {
    test('toJson and fromJson preserve all fields and priority enum', () {
      final due = DateTime(2026, 12, 16, 14, 30);
      final created = DateTime(2026, 12, 15, 9, 0);

      final model = TaskModel(
        id: 'task-42',
        title: 'Deliver downtown catering order',
        description: 'Suite 400 loading dock',
        dueDate: due,
        priority: TaskPriority.high,
        isCompleted: true,
        createdAt: created,
      );

      final json = model.toJson();
      final restored = TaskModel.fromJson(json);

      expect(restored, equals(model));
      expect(restored.priority, TaskPriority.high);
      expect(restored.isCompleted, isTrue);
      expect(restored.dueDate, due);
      expect(restored.createdAt, created);
    });

    test('fromJson defaults unknown priority to medium', () {
      final json = {
        'id': 't1',
        'title': 'Parcel drop',
        'description': '',
        'dueDate': DateTime(2026, 12, 16).toIso8601String(),
        'priority': 'unknown_value',
        'isCompleted': false,
        'createdAt': DateTime(2026, 12, 15).toIso8601String(),
      };

      final restored = TaskModel.fromJson(json);
      expect(restored.priority, TaskPriority.medium);
    });
  });
}

