import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services/alarm_service.dart';
import 'services/notification_service.dart';

/// Clave global para navegar desde las notificaciones.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await NotificationService.instance.init(
    onTap: _handleNotificationTap,
    onAction: _handleNotificationAction,
  );
  await AlarmService.instance.init();

  runApp(const RecordatoriosApp());
}

Future<void> _handleNotificationTap(String? payload) async {
  if (payload == null) return;
  try {
    final map = jsonDecode(payload) as Map<String, dynamic>;
    if (map['action'] == 'summary') return;
    final id = (map['id'] as num?)?.toInt();
    if (id == null) return;
    AppRouter.openReminder(id);
  } catch (_) {}
}

Future<void> _handleNotificationAction(String actionId, String? payload) async {
  final ctx = navigatorKey.currentContext;
  if (ctx == null) return;
  try {
    final map = payload == null ? <String, dynamic>{} : jsonDecode(payload) as Map<String, dynamic>;
    final id = (map['id'] as num?)?.toInt();
    if (id == null) return;
    switch (actionId) {
      case 'complete':
        AppRouter.completeReminder(id);
        break;
      case 'snooze_5':
        AppRouter.snoozeReminder(id, 5);
        break;
      case 'snooze_60':
        AppRouter.snoozeReminder(id, 60);
        break;
    }
  } catch (_) {}
}

/// Puente entre el subsistema de notificaciones y los providers.
/// Los metodos se enlazan en [RecordatoriosApp].
class AppRouter {
  static void Function(int id)? _open;
  static void Function(int id)? _complete;
  static void Function(int id, int minutes)? _snooze;

  static void bind({
    required void Function(int id) open,
    required void Function(int id) complete,
    required void Function(int id, int minutes) snooze,
  }) {
    _open = open;
    _complete = complete;
    _snooze = snooze;
  }

  static void openReminder(int id) => _open?.call(id);
  static void completeReminder(int id) => _complete?.call(id);
  static void snoozeReminder(int id, int minutes) => _snooze?.call(id, minutes);
}
