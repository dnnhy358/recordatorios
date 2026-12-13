import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/enums.dart';
import '../data/models/reminder.dart';
import '../data/models/repeat_rule.dart';

/// Utilidades de formato y estilos visuales compartidos.
class Utils {
  static String priorityLabel(Priority p, {bool en = false}) {
    switch (p) {
      case Priority.low:
        return en ? 'Low' : 'Baja';
      case Priority.medium:
        return en ? 'Medium' : 'Media';
      case Priority.high:
        return en ? 'High' : 'Alta';
    }
  }

  static Color priorityColor(Priority p) {
    switch (p) {
      case Priority.low:
        return const Color(0xFF34C759);
      case Priority.medium:
        return const Color(0xFFFF9500);
      case Priority.high:
        return const Color(0xFFFF3B30);
    }
  }

  static IconData priorityIcon(Priority p) {
    switch (p) {
      case Priority.low:
        return Icons.keyboard_arrow_down_rounded;
      case Priority.medium:
        return Icons.drag_handle_rounded;
      case Priority.high:
        return Icons.keyboard_arrow_up_rounded;
    }
  }

  /// Texto legible de vencimiento ("Hoy 17:00", "Manana", etc.).
  static String dueLabel(DateTime? due, {bool hasTime = true, bool en = false}) {
    if (due == null) return en ? 'No date' : 'Sin fecha';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(due.year, due.month, due.day);
    final diff = d.difference(today).inDays;

    final time = hasTime ? ' ' + DateFormat.Hm().format(due) : '';

    if (diff == 0) return (en ? 'Today' : 'Hoy') + time;
    if (diff == 1) return (en ? 'Tomorrow' : 'Manana') + time;
    if (diff == -1) return (en ? 'Yesterday' : 'Ayer') + time;
    if (diff > 1 && diff < 7) {
      return DateFormat('EEE', en ? 'en' : 'es').format(due) + time;
    }
    return DateFormat(hasTime ? 'd MMM, HH:mm' : 'd MMM', en ? 'en' : 'es')
        .format(due);
  }

  static bool isOverdue(Reminder r) =>
      !r.isCompleted && r.dueDate != null && r.dueDate!.isBefore(DateTime.now());

  static String repeatLabel(RepeatRule rule, {bool en = false}) {
    switch (rule.type) {
      case RepeatType.none:
        return en ? 'Never' : 'No repetir';
      case RepeatType.daily:
        return en ? 'Daily' : 'Diariamente';
      case RepeatType.weekly:
        return en ? 'Weekly' : 'Semanalmente';
      case RepeatType.monthly:
        return en ? 'Monthly' : 'Mensualmente';
      case RepeatType.yearly:
        return en ? 'Yearly' : 'Anualmente';
      case RepeatType.customWeekdays:
        return en ? 'Custom days' : 'Dias personalizados';
      case RepeatType.everyXHours:
        return (en ? 'Every ' : 'Cada ') + '${rule.interval} h';
      case RepeatType.everyXDays:
        return (en ? 'Every ' : 'Cada ') + '${rule.interval} ' + (en ? 'days' : 'dias');
    }
  }
}

/// Devuelve el primer elemento de la coleccion que cumple [test], o `null`.
/// Se define aqui para no depender de `package:collection`.
extension IterableFirstWhere<T> on Iterable<T> {
  T? firstOrNullWhere(bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
