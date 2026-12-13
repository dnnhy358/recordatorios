import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import '../data/models/app_settings.dart';
import '../data/models/reminder.dart';

/// Sincroniza los recordatorios de hoy con el widget de pantalla de inicio
/// de Android (home_widget) y solicita su actualizacion.
class WidgetService {
  WidgetService._();
  static final WidgetService instance = WidgetService._();

  static const String _androidProvider = 'ReminderWidgetProvider';
  static const String _qualifiedName =
      'com.example.recordatorios.ReminderWidgetProvider';

  Future<void> update({required List<Reminder> reminders, required AppSettings settings}) async {
    final now = DateTime.now();
    final today = reminders
        .where((r) =>
            !r.isCompleted &&
            r.dueDate != null &&
            r.dueDate!.year == now.year &&
            r.dueDate!.month == now.month &&
            r.dueDate!.day == now.day)
        .toList()
      ..sort((a, b) => (a.dueDate ?? a.createdAt)
          .compareTo(b.dueDate ?? b.createdAt));

    final items = today.take(5).map((r) {
      final hh = r.dueDate!.hour.toString().padLeft(2, '0');
      final mm = r.dueDate!.minute.toString().padLeft(2, '0');
      return r.hasTime ? '$hh:$mm  ${r.title}' : r.title;
    }).toList();

    await HomeWidget.saveWidgetData<String>(
        'widget_title', 'Recordatorios de hoy');
    await HomeWidget.saveWidgetData<int>('widget_count', today.length);
    await HomeWidget.saveWidgetData<String>(
        'widget_items', jsonEncode(items));
    await HomeWidget.saveWidgetData<int>(
        'widget_bg', settings.widgetBackgroundColorValue);
    await HomeWidget.saveWidgetData<int>(
        'widget_fg', settings.widgetTextColorValue);

    try {
      await HomeWidget.updateWidget(
        name: _androidProvider,
        androidName: _androidProvider,
        qualifiedAndroidName: _qualifiedName,
      );
    } catch (_) {
      // El widget solo existe en Android; en otras plataformas se ignora.
    }
  }
}
