import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

/// Asistente de bienvenida inicial con solicitud de permisos y login opcional.
class OnboardingScreen extends StatefulWidget {
  final bool forceShow;
  const OnboardingScreen({super.key, this.forceShow = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final en = context.watch<SettingsProvider>().settings.language == AppLanguage.en;

    final pages = <Widget>[
      _intro(context, en),
      _features(context, en),
      _permissions(context, en),
      _account(context, en),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _finish,
                      child: Text(context.tr('skip')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () {
                        if (_page < pages.length - 1) {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        } else {
                          _finish();
                        }
                      },
                      child: Text(_page < pages.length - 1
                          ? context.tr('continue')
                          : context.tr('get_started')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    final sp = context.read<SettingsProvider>();
    if (widget.forceShow) {
      Navigator.pop(context);
    } else {
      await sp.completeOnboarding();
    }
  }

  Widget _intro(BuildContext context, bool en) => _pageLayout(
        icon: Icons.checklist_rtl_rounded,
        title: context.tr('onboarding_title'),
        subtitle: context.tr('onboarding_subtitle'),
      );

  Widget _features(BuildContext context, bool en) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(en ? 'Everything you need' : 'Todo lo que necesitas',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            _feature(Icons.alarm_rounded, en ? 'Alarms that ring' : 'Alarmas que suenan',
                en ? 'Even when closed or after reboot' : 'Aunque la app este cerrada o tras reiniciar'),
            _feature(Icons.repeat_rounded, en ? 'All repetitions' : 'Todas las repeticiones',
                en ? 'Daily, weekly, monthly, custom' : 'Diaria, semanal, mensual, personalizada'),
            _feature(Icons.place_rounded, en ? 'Location reminders' : 'Por ubicacion',
                en ? 'On arrive or leave a place' : 'Al llegar o salir de un lugar'),
            _feature(Icons.list_alt_rounded, en ? 'Lists & folders' : 'Listas y carpetas',
                en ? 'With your own colors and icons' : 'Con tus colores e iconos'),
            _feature(Icons.palette_rounded, en ? 'Total customization' : 'Personalizacion total',
                en ? 'Themes, fonts, widget style' : 'Temas, tipografia, widget'),
          ],
        ),
      );

  Widget _permissions(BuildContext context, bool en) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user_rounded, size: 64, color: Color(0xFF007AFF)),
            const SizedBox(height: 20),
            Text(en ? 'Permissions' : 'Permisos',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(en
                ? 'To ring on time we need notification and exact alarm permissions. Location is optional.'
                : 'Para sonar a tiempo necesitamos permiso de notificaciones y alarmas exactas. La ubicacion es opcional.'),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => NotificationService.instance.requestPermissions(),
              icon: const Icon(Icons.notifications_active_rounded),
              label: Text(en ? 'Allow notifications & alarms' : 'Permitir notificaciones y alarmas'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => LocationService.instance.ensurePermission(),
              icon: const Icon(Icons.place_rounded),
              label: Text(en ? 'Allow location (optional)' : 'Permitir ubicacion (opcional)'),
            ),
          ],
        ),
      );

  Widget _account(BuildContext context, bool en) {
    final auth = context.read<AuthProvider>();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_rounded, size: 64, color: Color(0xFF34C759)),
          const SizedBox(height: 20),
          Text(en ? 'Account is optional' : 'La cuenta es opcional',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(en
              ? 'The app works fully offline. Creating an account is not required.'
              : 'La app funciona totalmente sin conexion. No es necesario crear una cuenta.'),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              await auth.continueWithoutAccount();
              _finish();
            },
            icon: const Icon(Icons.login_rounded),
            label: Text(context.tr('continue_without_account')),
          ),
        ],
      ),
    );
  }

  Widget _pageLayout({
    required IconData icon,
    required String title,
    required String subtitle,
  }) =>
      Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF007AFF).withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 72, color: const Color(0xFF007AFF)),
            ),
            const SizedBox(height: 28),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );

  Widget _feature(IconData icon, String title, String subtitle) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF007AFF).withValues(alpha: 0.14),
              child: Icon(icon, color: const Color(0xFF007AFF)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(subtitle,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
}
