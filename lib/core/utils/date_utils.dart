import 'package:intl/intl.dart';

abstract final class AppDateUtils {
  static final DateFormat _shortDateTime = DateFormat('d MMM, h:mm a');
  static final DateFormat _headerDate = DateFormat('EEE, d MMM');
  static final DateFormat _dateOnly = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _timeOnly = DateFormat('h:mm a');

  static String formatDueDateTime(DateTime dateTime) {
    return _shortDateTime.format(dateTime);
  }

  static String formatHeaderDate(DateTime dateTime) {
    return _headerDate.format(dateTime);
  }

  static String formatDateOnly(DateTime dateTime) {
    return _dateOnly.format(dateTime);
  }

  static String formatTimeOnly(DateTime dateTime) {
    return _timeOnly.format(dateTime);
  }

  static bool isOverdue(
    DateTime dueDate, {
    required bool isCompleted,
    DateTime? now,
  }) {
    if (isCompleted) return false;
    final reference = now ?? DateTime.now();
    return dueDate.isBefore(reference);
  }

  static String groupLabel(DateTime dueDate, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final todayStart = DateTime(ref.year, ref.month, ref.day);
    final tomorrowStart = todayStart.add(const Duration(days: 1));
    final dayAfterTomorrowStart = todayStart.add(const Duration(days: 2));
    final weekEnd = todayStart.add(const Duration(days: 7));

    if (dueDate.isBefore(todayStart)) {
      return 'Overdue';
    }
    if (dueDate.isBefore(tomorrowStart)) {
      return 'Today';
    }
    if (dueDate.isBefore(dayAfterTomorrowStart)) {
      return 'Tomorrow';
    }
    if (dueDate.isBefore(weekEnd)) {
      return 'This week';
    }
    return 'Upcoming';
  }
}

