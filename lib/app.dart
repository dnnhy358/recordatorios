import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/localization/app_localizations.dart';
import 'core/utils.dart';
import 'data/models/enums.dart';
import 'data/models/reminder.dart';
import 'main.dart';
import 'providers/auth_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/reminder_edit_screen.dart';
import 'widgets/background_wrapper.dart';

class RecordatoriosApp extends StatelessWidget {
  const RecordatoriosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProxyProvider<SettingsProvider, ReminderProvider>(
          create: (_) => ReminderProvider(),
          update: (_, settings, reminder) {
            reminder!.attachSettings(settings);
            return reminder;
          },
        ),
      ],
      child: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();
  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  bool _bootstrapped = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bootstrapped) return;
    _bootstrapped = true;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final settings = context.read<SettingsProvider>();
    final auth = context.read<AuthProvider>();
    final reminders = context.read<ReminderProvider>();

    // Espera a que los ajustes se carguen y luego carga los recordatorios.
    while (!settings.loaded) {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    await reminders.load();

    if (settings.settings.lockEnabled &&
        settings.settings.lockType != LockType.none) {
      auth.lock();
    }

    // Enlaza las notificaciones con los providers.
    AppRouter.bind(
      open: (id) => _openReminder(id),
      complete: (id) => reminders.completeReminder(id),
      snooze: (id, minutes) => _snooze(id, minutes),
    );
  }

  void _openReminder(int id) {
    final reminders = context.read<ReminderProvider>();
    final reminder = reminders.reminders.firstOrNullWhere((e) => e.id == id);
    final nav = navigatorKey.currentState;
    if (reminder != null && nav != null) {
      nav.push(MaterialPageRoute(
        builder: (_) => ReminderEditScreen(reminder: reminder),
      ));
    }
  }

  Future<void> _snooze(int id, int minutes) async {
    final reminders = context.read<ReminderProvider>();
    final Reminder? r = reminders.reminders.firstOrNullWhere((e) => e.id == id);
    if (r == null) return;
    await reminders.saveReminder(
      r.copyWith(dueDate: DateTime.now().add(Duration(minutes: minutes))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;

    final locale = settings.language == AppLanguage.en
        ? const Locale('en')
        : const Locale('es');

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final light = AppTheme.build(settings, Brightness.light,
            dynamic: lightDynamic);
        final dark =
            AppTheme.build(settings, Brightness.dark, dynamic: darkDynamic);

        ThemeMode mode;
        switch (settings.themeMode) {
          case AppThemeMode.light:
            mode = ThemeMode.light;
            break;
          case AppThemeMode.dark:
            mode = ThemeMode.dark;
            break;
          case AppThemeMode.system:
            mode = ThemeMode.system;
            break;
        }

        return MaterialApp(
          title: 'Recordatorios',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          theme: light,
          darkTheme: dark,
          themeMode: mode,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: BackgroundWrapper(child: child ?? const SizedBox.shrink()),
            );
          },
          home: const _RootGate(),
        );
      },
    );
  }
}

/// Decide la primera pantalla: onboarding, bloqueo o inicio.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();

    if (!settingsProvider.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!settingsProvider.settings.onboardingCompleted) {
      return const OnboardingScreen();
    }
    if (auth.isLocked) {
      return const LockScreen();
    }
    return const HomeScreen();
  }
}
