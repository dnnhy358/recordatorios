import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/foundation.dart';

import '../core/utils.dart';
import '../data/database/app_database.dart';
import '../data/models/app_settings.dart';
import 'notification_service.dart';

/// Punto de entrada de las tareas en segundo plano (se ejecutan en un isolate
/// separado). Debe ser una funcion de nivel superior.
@pragma('vm:entry-point')
Future<void> reminderResyncCallback() async {
  try {
    final reminders = await AppDatabase.instance.getAllReminders();
    final lists = await AppDatabase.instance.getLists();
    for (final r in reminders.where((e) => !e.isCompleted)) {
      final list = lists.firstOrNullWhere((l) => l.id == r.listId);
      await NotificationService.instance.scheduleReminder(r, list: list);
    }
  } catch (_) {}
}

/// Punto de entrada para la comprobacion periodica de geocercas.
@pragma('vm:entry-point')
Future<void> locationCheckCallback() async {
  // La comprobacion real de geocercas se realiza mediante geolocator en
  // primer plano; este callback sirve como red de seguridad periodica.
  await reminderResyncCallback();
}

/// Servicio de alarmas exactas: reprograma recordatorios periodicamente y
/// tras reiniciar el dispositivo, ademas de las geocercas.
class AlarmService {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  static const int _resyncId = 4201;
  static const int _locationId = 4202;

  Future<void> init() async {
    await AndroidAlarmManager.initialize();
  }

  /// Programa una resincronizacion periodica (cada 6 horas) de las alarmas.
  Future<void> schedulePeriodicResync({bool enabled = true}) async {
    await AndroidAlarmManager.cancel(_resyncId);
    if (!enabled) return;
    await AndroidAlarmManager.periodic(
      const Duration(hours: 6),
      _resyncId,
      reminderResyncCallback,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  /// Comprobacion periodica de ubicacion (cada 30 min).
  Future<void> scheduleLocationChecks({bool enabled = true}) async {
    await AndroidAlarmManager.cancel(_locationId);
    if (!enabled) return;
    await AndroidAlarmManager.periodic(
      const Duration(minutes: 30),
      _locationId,
      locationCheckCallback,
      exact: false,
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  Future<void> applySettings(AppSettings settings) async {
    await schedulePeriodicResync(enabled: settings.exactAlarmsEnabled);
    await scheduleLocationChecks();
    if (kDebugMode) {
      // En depuracion dejamos constancia de la programacion.
      debugPrint('AlarmService: resync=${settings.exactAlarmsEnabled}');
    }
  }
}
