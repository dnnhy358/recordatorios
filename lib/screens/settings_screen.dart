import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/app_settings.dart';
import '../data/models/enums.dart';
import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../widgets/glass_time_picker.dart';
import 'appearance_screen.dart';
import 'onboarding_screen.dart';

/// Pantalla principal de ajustes.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final s = sp.settings;
    final auth = context.watch<AuthProvider>();
    final en = s.language == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          _group(context, en ? 'Account' : 'Cuenta', [
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: Text(auth.isLoggedIn
                  ? (en ? 'Signed in' : 'Sesion iniciada')
                  : context.tr('continue_without_account')),
              subtitle: Text(en ? 'Login is optional' : 'El inicio de sesion es opcional'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const AccountScreen(),
              )),
            ),
          ]),
          _group(context, context.tr('appearance'), [
            ListTile(
              leading: const Icon(Icons.palette_rounded),
              title: Text(context.tr('appearance')),
              subtitle: Text(_themeSummary(s, en)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const AppearanceScreen(),
              )),
            ),
            ListTile(
              leading: const Icon(Icons.home_rounded),
              title: Text(context.tr('home_sections')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const HomeSectionsScreen(),
              )),
            ),
            ListTile(
              leading: const Icon(Icons.widgets_rounded),
              title: Text(context.tr('widget_style')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const WidgetSettingsScreen(),
              )),
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text(context.tr('language')),
              trailing: SegmentedButton<AppLanguage>(
                segments: const [
                  ButtonSegment(value: AppLanguage.es, label: Text('ES')),
                  ButtonSegment(value: AppLanguage.en, label: Text('EN')),
                ],
                selected: {s.language},
                onSelectionChanged: (v) => sp.setLanguage(v.first),
              ),
            ),
          ]),
          _group(context, context.tr('notifications'), [
            ListTile(
              leading: const Icon(Icons.notifications_rounded),
              title: Text(context.tr('notifications')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const NotificationsSettingsScreen(),
              )),
            ),
          ]),
          _group(context, context.tr('security'), [
            ListTile(
              leading: const Icon(Icons.lock_rounded),
              title: Text(context.tr('app_lock')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const SecurityScreen(),
              )),
            ),
          ]),
          _group(context, en ? 'Organization' : 'Organizacion', [
            SwitchListTile(
              secondary: const Icon(Icons.auto_awesome_rounded),
              title: Text(context.tr('nlp')),
              subtitle: Text(en
                  ? 'Create reminders from natural language'
                  : 'Crea recordatorios con lenguaje natural'),
              value: s.nlpEnabled,
              onChanged: (v) => sp.update(s.copyWith(nlpEnabled: v)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.calendar_view_week_rounded),
              title: Text(en ? 'Week starts on Monday' : 'Semana empieza en lunes'),
              value: s.weekStartMonday,
              onChanged: (v) => sp.update(s.copyWith(weekStartMonday: v)),
            ),
          ]),
          _group(context, context.tr('backup'), [
            ListTile(
              leading: const Icon(Icons.backup_rounded),
              title: Text(context.tr('backup')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const BackupScreen(),
              )),
            ),
          ]),
          _group(context, en ? 'More' : 'Mas', [
            ListTile(
              leading: const Icon(Icons.auto_stories_rounded),
              title: Text(en ? 'Welcome wizard' : 'Asistente de bienvenida'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const OnboardingScreen(forceShow: true),
              )),
            ),
            const ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('Recordatorios v1.0.0'),
              subtitle: Text('Offline · Flutter'),
            ),
          ]),
        ],
      ),
    );
  }

  String _themeSummary(AppSettings s, bool en) {
    switch (s.themeMode) {
      case AppThemeMode.light:
        return en ? 'Light' : 'Claro';
      case AppThemeMode.dark:
        return en ? 'Dark' : 'Oscuro';
      case AppThemeMode.system:
        return en ? 'Automatic' : 'Automatico';
    }
  }

  Widget _group(BuildContext context, String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Text(title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Theme.of(context).hintColor,
                  )),
            ),
            Card(child: Column(children: children)),
          ],
        ),
      );
}

// ============================ Cuenta (login opcional) ============================

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _register = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final en = context.watch<SettingsProvider>().settings.language == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('account'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (auth.isLoggedIn)
            Column(
              children: [
                const Icon(Icons.verified_user_rounded, size: 56, color: Color(0xFF34C759)),
                const SizedBox(height: 16),
                Text(en ? 'You are signed in' : 'Has iniciado sesion',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(context.tr('logout')),
                ),
              ],
            )
          else ...[
            Text(en
                ? 'Login is optional. You can keep using the app offline.'
                : 'El inicio de sesion es opcional. Puedes usar la app sin conexion.'),
            const SizedBox(height: 20),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: context.tr('email'),
                prefixIcon: const Icon(Icons.mail_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pass,
              obscureText: true,
              decoration: InputDecoration(
                labelText: context.tr('password'),
                prefixIcon: const Icon(Icons.lock_rounded),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Color(0xFFFF3B30))),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final err = _register
                    ? await auth.register(_email.text, _pass.text)
                    : await auth.login(_email.text, _pass.text);
                setState(() => _error = err);
              },
              child: Text(_register ? context.tr('register') : context.tr('login')),
            ),
            TextButton(
              onPressed: () => setState(() => _register = !_register),
              child: Text(_register
                  ? (en ? 'I already have an account' : 'Ya tengo cuenta')
                  : (en ? 'Create an account' : 'Crear una cuenta')),
            ),
            OutlinedButton(
              onPressed: () => auth.continueWithoutAccount(),
              child: Text(context.tr('continue_without_account')),
            ),
          ],
        ],
      ),
    );
  }
}

// =============================== Notificaciones ===============================

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});
  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final s = sp.settings;
    final en = s.language == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('notifications'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: Text(context.tr('notifications')),
                  value: s.notificationsEnabled,
                  onChanged: (v) => sp.update(s.copyWith(notificationsEnabled: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: Text(context.tr('sound')),
                  value: s.globalSoundEnabled,
                  onChanged: (v) => sp.update(s.copyWith(globalSoundEnabled: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: Text(context.tr('vibration')),
                  value: s.globalVibrationEnabled,
                  onChanged: (v) => sp.update(s.copyWith(globalVibrationEnabled: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.alarm_rounded),
                  title: Text(context.tr('exact_alarms')),
                  value: s.exactAlarmsEnabled,
                  onChanged: (v) => sp.update(s.copyWith(exactAlarmsEnabled: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.summarize_rounded),
                  title: Text(context.tr('daily_summary')),
                  subtitle: Text(
                      '${s.dailySummaryHour.toString().padLeft(2, '0')}:${s.dailySummaryMinute.toString().padLeft(2, '0')}'),
                  value: s.dailySummaryEnabled,
                  onChanged: (v) => sp.update(s.copyWith(dailySummaryEnabled: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text(en ? 'Summary time' : 'Hora del resumen'),
                  trailing: Text(
                      '${s.dailySummaryHour.toString().padLeft(2, '0')}:${s.dailySummaryMinute.toString().padLeft(2, '0')}'),
                  onTap: () async {
                    final picked = await showGlassTimePicker(
                      context,
                      initialTime: TimeOfDay(
                          hour: s.dailySummaryHour, minute: s.dailySummaryMinute),
                    );
                    if (picked != null) {
                      sp.update(s.copyWith(
                          dailySummaryHour: picked.hour,
                          dailySummaryMinute: picked.minute));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.check_circle_outline_rounded),
                  title: Text(context.tr('notification_permission')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await NotificationService.instance.requestPermissions();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Permisos solicitados')),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings_applications_rounded),
                  title: Text(en ? 'Open system settings' : 'Abrir ajustes del sistema'),
                  onTap: () => openAppSettings(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================= Seguridad =================================

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});
  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final s = sp.settings;
    final en = s.language == AppLanguage.en;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('security'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.lock_rounded),
                  title: Text(context.tr('app_lock')),
                  value: s.lockEnabled,
                  onChanged: (v) => sp.setLock(
                    enabled: v,
                    type: v
                        ? (auth.biometricAvailable ? LockType.biometric : LockType.pin)
                        : LockType.none,
                  ),
                ),
                if (s.lockEnabled) ...[
                  RadioListTile<LockType>(
                    value: LockType.biometric,
                    groupValue: s.lockType,
                    title: Text(context.tr('biometric')),
                    subtitle: Text(auth.biometricAvailable
                        ? (en ? 'Available' : 'Disponible')
                        : (en ? 'Not available' : 'No disponible')),
                    onChanged: auth.biometricAvailable
                        ? (v) => sp.setLock(enabled: true, type: v!)
                        : null,
                  ),
                  RadioListTile<LockType>(
                    value: LockType.pin,
                    groupValue: s.lockType,
                    title: Text(context.tr('pin')),
                    onChanged: (v) => sp.setLock(enabled: true, type: v!),
                  ),
                  ListTile(
                    leading: const Icon(Icons.password_rounded),
                    title: Text(context.tr('set_pin')),
                    subtitle: Text(auth.hasPin
                        ? (en ? 'PIN configured' : 'PIN configurado')
                        : (en ? 'No PIN' : 'Sin PIN')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _setPin(context, auth, en),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setPin(BuildContext context, AuthProvider auth, bool en) async {
    final ctrl = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('set_pin')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(context.tr('save'))),
        ],
      ),
    );
    if (pin != null && pin.length >= 4) await auth.setPin(pin);
  }
}

// ============================== Secciones de inicio ==============================

class HomeSectionsScreen extends StatelessWidget {
  const HomeSectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final s = sp.settings;
    final en = s.language == AppLanguage.en;
    final sections = s.homeSectionOrder.map(HomeSectionX.fromKey).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('home_sections'))),
      body: ReorderableListView(
        padding: const EdgeInsets.all(12),
        onReorder: (o, n) {
          if (n > o) n -= 1;
          final list = List<HomeSection>.from(sections);
          final moved = list.removeAt(o);
          list.insert(n, moved);
          sp.update(s.copyWith(homeSectionOrder: list.map((e) => e.key).toList()));
        },
        children: [
          for (var i = 0; i < sections.length; i++)
            Card(
              key: ValueKey(sections[i].key),
              child: SwitchListTile(
                title: Text(context.tr(sections[i].key)),
                value: s.homeSectionVisibility[sections[i].key] ?? true,
                onChanged: (v) {
                  final map = Map<String, bool>.from(s.homeSectionVisibility);
                  map[sections[i].key] = v;
                  sp.update(s.copyWith(homeSectionVisibility: map));
                },
                secondary: const Icon(Icons.drag_indicator_rounded),
              ),
            ),
        ],
      ),
    );
  }
}

// ================================ Estilo del widget ================================

class WidgetSettingsScreen extends StatelessWidget {
  const WidgetSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SettingsProvider>();
    final s = sp.settings;
    final en = s.language == AppLanguage.en;
    const styles = ['system', 'light', 'dark', 'accent'];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('widget_style'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Column(
              children: [
                for (final style in styles)
                  RadioListTile<String>(
                    value: style,
                    groupValue: s.widgetStyle,
                    title: Text(_label(style, en)),
                    onChanged: (v) => sp.update(s.copyWith(widgetStyle: v)),
                  ),
              ],
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.refresh_rounded),
              title: Text(en ? 'Refresh widget now' : 'Actualizar widget ahora'),
              onTap: () {
                context.read<ReminderProvider>().reload();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Widget actualizado')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _label(String style, bool en) {
    switch (style) {
      case 'light':
        return en ? 'Light' : 'Claro';
      case 'dark':
        return en ? 'Dark' : 'Oscuro';
      case 'accent':
        return en ? 'Accent color' : 'Color de acento';
      default:
        return en ? 'Follow system' : 'Segun el sistema';
    }
  }
}

// ================================== Copia de seguridad ==================================

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});
  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ReminderProvider>();
    final en = context.read<SettingsProvider>().settings.language == AppLanguage.en;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(context.tr('backup'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (_busy) const LinearProgressIndicator(),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file_rounded),
                  title: Text(context.tr('export')),
                  subtitle: Text(en
                      ? 'Save a JSON backup and share it'
                      : 'Guarda una copia JSON y compartela'),
                  onTap: () async {
                    setState(() => _busy = true);
                    try {
                      await BackupService.instance.exportAndShare();
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: Text(context.tr('import')),
                  subtitle: Text(en
                      ? 'Restore from a JSON backup (replaces data)'
                      : 'Restaura desde un archivo JSON (reemplaza los datos)'),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(context.tr('import')),
                        content: Text(en
                            ? 'This will replace all current data. Continue?'
                            : 'Esto reemplazara todos los datos actuales. ¿Continuar?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(context.tr('cancel'))),
                          FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(context.tr('import'))),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    setState(() => _busy = true);
                    final done = await BackupService.instance.importFromPicker();
                    await provider.reload();
                    if (mounted) {
                      setState(() => _busy = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(done ? 'Importado' : 'Cancelado')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
