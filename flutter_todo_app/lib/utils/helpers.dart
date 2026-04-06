import 'package:intl/intl.dart';

/// Formats a DateTime to a readable long date string (e.g. "Jan 15, 2024").
String formatDate(DateTime? date) {
  if (date == null) return 'No due date';
  return DateFormat('MMM d, yyyy').format(date);
}

/// Formats a DateTime to a short date string (e.g. "Jan 15").
String formatDateShort(DateTime? date) {
  if (date == null) return '';
  return DateFormat('MMM d').format(date);
}

/// Returns true if [dueDate] is in the past and the todo is not completed.
bool isOverdue(DateTime? dueDate, bool isCompleted) {
  if (dueDate == null || isCompleted) return false;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
  return due.isBefore(today);
}

/// Returns true if [dueDate] falls on today.
bool isDueToday(DateTime? dueDate) {
  if (dueDate == null) return false;
  final now = DateTime.now();
  return dueDate.year == now.year &&
      dueDate.month == now.month &&
      dueDate.day == now.day;
}
