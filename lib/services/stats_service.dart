import '../data/models/enums.dart';
import '../data/models/reminder.dart';

/// Datos agregados de productividad.
class ProductivityStats {
  final int total;
  final int completed;
  final int pending;
  final int flagged;
  final int todayTotal;
  final int todayCompleted;
  final int overdue;
  final Map<Priority, int> byPriority;
  final Map<int, int> completedLast7Days; // weekday -> count
  final double completionRate;
  final int currentStreak;

  ProductivityStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.flagged,
    required this.todayTotal,
    required this.todayCompleted,
    required this.overdue,
    required this.byPriority,
    required this.completedLast7Days,
    required this.completionRate,
    required this.currentStreak,
  });
}

/// Calcula estadisticas de productividad a partir de los recordatorios.
class StatsService {
  StatsService._();
  static final StatsService instance = StatsService._();

  ProductivityStats compute(List<Reminder> reminders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final completed = reminders.where((r) => r.isCompleted).toList();
    final pending = reminders.where((r) => !r.isCompleted).toList();

    final byPriority = <Priority, int>{
      Priority.low: 0,
      Priority.medium: 0,
      Priority.high: 0,
    };
    for (final r in reminders) {
      byPriority[r.priority] = (byPriority[r.priority] ?? 0) + 1;
    }

    final last7 = <int, int>{};
    for (var i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: i));
      final count = completed.where((r) {
        final at = r.completedAt;
        return at != null &&
            at.year == day.year &&
            at.month == day.month &&
            at.day == day.day;
      }).length;
      last7[day.weekday] = count;
    }

    final todayTotal = reminders.where((r) => _isSameDay(r.dueDate, today)).length;
    final todayCompleted = completed
        .where((r) => _isSameDay(r.completedAt, today))
        .length;

    // Racha: dias consecutivos (hacia atras) con al menos 1 completado.
    var streak = 0;
    for (var i = 0; i < 60; i++) {
      final day = today.subtract(Duration(days: i));
      final count = completed.where((r) => _isSameDay(r.completedAt, day)).length;
      if (count > 0) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }

    return ProductivityStats(
      total: reminders.length,
      completed: completed.length,
      pending: pending.length,
      flagged: reminders.where((r) => r.isFlagged).length,
      todayTotal: todayTotal,
      todayCompleted: todayCompleted,
      overdue: pending
          .where((r) =>
              r.dueDate != null && r.dueDate!.isBefore(DateTime.now()))
          .length,
      byPriority: byPriority,
      completedLast7Days: last7,
      completionRate: reminders.isEmpty
          ? 0
          : completed.length / reminders.length,
      currentStreak: streak,
    );
  }

  bool _isSameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;
}
