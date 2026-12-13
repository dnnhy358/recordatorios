import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/enums.dart' show RepeatType;
import '../data/models/reminder.dart';
import '../data/models/task_list.dart';

/// Acciones rapidas de la notificacion.
class NotificationActionIds {
  static const complete = 'complete';
  static const snooze5 = 'snooze_5';
  static const snooze60 = 'snooze_60';
}

/// Gestiona las notificaciones/alarmas locales (funcionan con la app cerrada
/// y se reprograman tras reiniciar el dispositivo gracias al BootReceiver).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  void Function(String? payload)? onTap;
  void Function(String actionId, String? payload)? onAction;

  /// Ajustes globales de sonido/vibracion (se combinan con la config por lista).
  bool globalSoundEnabled = true;
  bool globalVibrationEnabled = true;

  final AndroidNotificationDetails _summaryDefaults = const AndroidNotificationDetails(
    'daily_summary',
    'Resumen diario',
    channelDescription: 'Resumen diario de recordatorios',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  Future<void> init({
    required void Function(String? payload) onTap,
    required void Function(String actionId, String? payload) onAction,
  }) async {
    this.onTap = onTap;
    this.onAction = onAction;

    tzdata.initializeTimeZones();
    final localName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localName));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (resp) {
        if (resp.actionId == null) {
          onTap(resp.payload);
        } else {
          onAction(resp.actionId!, resp.payload);
        }
      },
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<bool> requestPermissions() async {
    final android = _android;
    final granted = await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    return granted ?? true;
  }

  /// Crea/actualiza un canal de notificacion por lista (sonido y vibracion
  /// configurables por lista).
  Future<void> ensureListChannel(TaskList list) async {
    final android = _android;
    if (android == null) return;
    final enableSound = globalSoundEnabled && list.soundEnabled;
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        'list_${list.id}',
        list.name,
        description: 'Recordatorios de la lista ${list.name}',
        importance: Importance.max,
        playSound: enableSound,
        enableVibration: list.vibrationEnabled && globalVibrationEnabled,
      ),
    );
  }

  NotificationDetails _detailsFor(TaskList? list) {
    final enableSound = globalSoundEnabled && (list?.soundEnabled ?? true);
    final enableVibration =
        globalVibrationEnabled && (list?.vibrationEnabled ?? true);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        list == null ? 'default' : 'list_${list.id}',
        list?.name ?? 'Recordatorios',
        channelDescription: 'Recordatorios',
        importance: Importance.max,
        priority: Priority.high,
        playSound: enableSound,
        enableVibration: enableVibration,
        styleInformation: const BigTextStyleInformation(''),
        actions: const [
          AndroidNotificationAction(NotificationActionIds.complete, 'Completar',
              showsUserInterface: false),
          AndroidNotificationAction(NotificationActionIds.snooze5, 'Posponer 5 min',
              showsUserInterface: false),
          AndroidNotificationAction(NotificationActionIds.snooze60, 'Posponer 1 h',
              showsUserInterface: false),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        categoryIdentifier: 'reminder',
      ),
    );
  }

  int _baseId(int reminderId) => (reminderId % 100000) * 10;

  /// Programa todas las alarmas de un recordatorio (varias alertas + repeticion).
  Future<void> scheduleReminder(Reminder reminder, {TaskList? list}) async {
    await cancelReminder(reminder.id ?? -1);
    if (reminder.id == null) return;
    if (reminder.isCompleted || reminder.dueDate == null) return;

    final base = _baseId(reminder.id!);
    final alerts = reminder.alerts.isEmpty ? [0] : reminder.alerts;

    // Si es "todos los dias" o "semanal" y no hay fin, programamos de forma
    // recurrente con DateTimeComponents; en otro caso, ventana de ocurrencias.
    final occurrences = _upcomingOccurrences(reminder);

    for (var i = 0; i < occurrences.length && i < 64; i++) {
      final occ = occurrences[i];
      for (var a = 0; a < alerts.length; a++) {
        final fireAt = occ.subtract(Duration(minutes: alerts[a]));
        if (fireAt.isBefore(DateTime.now())) continue;
        final id = base + i * 10 + a;
        await _plugin.zonedSchedule(
          id,
          reminder.title,
          _bodyFor(reminder, alerts[a]),
          tz.TZDateTime.from(fireAt, tz.local),
          _detailsFor(list),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: jsonEncode({'id': reminder.id, 'action': 'open'}),
        );
      }
    }
  }

  String _bodyFor(Reminder r, int minutesBefore) {
    final base = r.notes.isNotEmpty ? r.notes : 'Recordatorio';
    if (minutesBefore <= 0) return base;
    if (minutesBefore < 60) return '$base · en $minutesBefore min';
    final h = minutesBefore ~/ 60;
    return '$base · en $h h';
  }

  /// Calcula las proximas ocurrencias (hasta 64) segun la regla de repeticion.
  List<DateTime> _upcomingOccurrences(Reminder r) {
    final start = r.dueDate!;
    final rule = r.repeatRule;
    if (!rule.isRepeating) return [start];

    final occurrences = <DateTime>[];
    final limit = rule.endDate ?? DateTime.now().add(const Duration(days: 365));
    final now = DateTime.now();

    switch (rule.type) {
      case RepeatType.daily:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = d.add(Duration(days: rule.interval));
        }
        break;
      case RepeatType.everyXDays:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = d.add(Duration(days: rule.interval));
        }
        break;
      case RepeatType.everyXHours:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = d.add(Duration(hours: rule.interval));
        }
        break;
      case RepeatType.weekly:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = d.add(Duration(days: 7 * rule.interval));
        }
        break;
      case RepeatType.customWeekdays:
        var d = DateTime(start.year, start.month, start.day, start.hour, start.minute);
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (rule.weekdays.contains(d.weekday) && d.isAfter(now)) {
            occurrences.add(d);
          }
          d = d.add(const Duration(days: 1));
        }
        break;
      case RepeatType.monthly:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = DateTime(d.year, d.month + rule.interval, d.day, d.hour, d.minute);
        }
        break;
      case RepeatType.yearly:
        var d = start;
        while (occurrences.length < 64 && !d.isAfter(limit)) {
          if (d.isAfter(now)) occurrences.add(d);
          d = DateTime(d.year + rule.interval, d.month, d.day, d.hour, d.minute);
        }
        break;
      case RepeatType.none:
        if (start.isAfter(now)) occurrences.add(start);
        break;
    }
    return occurrences.isEmpty ? [start] : occurrences;
  }

  Future<void> cancelReminder(int reminderId) async {
    final ids = await _plugin.pendingNotificationRequests();
    final base = _baseId(reminderId);
    for (final n in ids) {
      if (n.id >= base && n.id < base + 10 * 64) {
        await _plugin.cancel(n.id);
      }
    }
  }

  /// Muestra una notificacion inmediata (posponer / pruebas).
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    TaskList? list,
  }) async {
    await _plugin.show(id, title, body, _detailsFor(list));
  }

  /// Posponer un recordatorio programando una unica alerta nueva.
  Future<void> snooze(Reminder reminder, int minutes, {TaskList? list}) async {
    await _plugin.zonedSchedule(
      _baseId(reminder.id ?? 0) + 900,
      reminder.title,
      'Pospuesto',
      tz.TZDateTime.from(DateTime.now().add(Duration(minutes: minutes)), tz.local),
      _detailsFor(list),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: jsonEncode({'id': reminder.id, 'action': 'open'}),
    );
  }

  Future<void> scheduleDailySummary({
    required int hour,
    required int minute,
    required String title,
    required String body,
    bool enabled = true,
  }) async {
    const id = 990099;
    await _plugin.cancel(id);
    if (!enabled) return;
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (next.isBefore(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(next, tz.local),
      NotificationDetails(android: _summaryDefaults),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: jsonEncode({'action': 'summary'}),
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();
}
