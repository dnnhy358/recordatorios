import 'package:flutter/material.dart';

import '../../data/models/enums.dart';

/// Localizacion manual espanol/ingles (sin dependencias de generacion).
class AppLocalizations {
  final AppLanguage language;
  AppLocalizations(this.language);

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(AppLanguage.es);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const supportedLocales = [Locale('es'), Locale('en')];

  String tr(String key) {
    final table = language == AppLanguage.es ? _es : _en;
    return table[key] ?? _es[key] ?? key;
  }

  static const Map<String, String> _es = {
    // Generales
    'app_name': 'Recordatorios',
    'cancel': 'Cancelar', 'save': 'Guardar', 'delete': 'Eliminar',
    'edit': 'Editar', 'done': 'Listo', 'add': 'Anadir', 'close': 'Cerrar',
    'ok': 'Aceptar', 'search': 'Buscar', 'settings': 'Ajustes',
    'back': 'Atras', 'continue': 'Continuar', 'skip': 'Omitir',
    'today': 'Hoy', 'scheduled': 'Programados', 'all': 'Todos',
    'flagged': 'Marcados', 'completed': 'Completados', 'lists': 'Listas',
    'statistics': 'Estadisticas', 'calendar': 'Calendario',
    // Inicio
    'good_morning': 'Buenos dias', 'good_afternoon': 'Buenas tardes',
    'good_evening': 'Buenas noches',
    'no_reminders': 'Sin recordatorios', 'quick_add_hint': 'Anade un recordatorio...',
    'new_reminder': 'Nuevo recordatorio',
    // Editor
    'title': 'Titulo', 'notes': 'Notas', 'due_date': 'Fecha',
    'time': 'Hora', 'priority': 'Prioridad', 'priority_low': 'Baja',
    'priority_medium': 'Media', 'priority_high': 'Alta',
    'tags': 'Etiquetas', 'subtasks': 'Subtareas', 'attachments': 'Adjuntos',
    'repeat': 'Repeticion', 'location': 'Ubicacion', 'alerts': 'Alertas',
    'flag': 'Marcar con bandera', 'add_subtask': 'Anadir subtarea',
    'add_image': 'Imagen', 'add_link': 'Enlace', 'link_url': 'URL del enlace',
    'repeat_none': 'No repetir', 'repeat_daily': 'Diariamente',
    'repeat_weekly': 'Semanalmente', 'repeat_monthly': 'Mensualmente',
    'repeat_yearly': 'Anualmente', 'repeat_custom': 'Dias personalizados',
    'repeat_every_hours': 'Cada X horas', 'repeat_every_days': 'Cada X dias',
    'alerts_advance': 'Avisar antes', 'at_time': 'A la hora',
    'minutes_before': 'min antes', 'add_alert': 'Anadir alerta',
    'place': 'Lugar', 'on_arrive': 'Al llegar', 'on_leave': 'Al salir',
    'pick_location': 'Elegir ubicacion', 'list': 'Lista',
    // Notificaciones / posponer
    'complete': 'Completar', 'snooze': 'Posponer',
    'snooze_5': '5 minutos', 'snooze_60': '1 hora', 'snooze_tomorrow': 'Manana',
    'snooze_custom': 'Personalizado',
    // Ajustes
    'appearance': 'Apariencia', 'theme': 'Tema', 'theme_light': 'Claro',
    'theme_dark': 'Oscuro', 'theme_system': 'Automatico',
    'accent_color': 'Color de acento', 'dynamic_color': 'Colores del sistema',
    'theme_presets': 'Temas predefinidos', 'background': 'Fondo',
    'background_color': 'Color', 'background_gradient': 'Degradado',
    'background_image': 'Imagen', 'typography': 'Tipografia',
    'font_size': 'Tamano de letra', 'corner_radius': 'Radio de esquinas',
    'density': 'Densidad', 'density_compact': 'Compacta',
    'density_comfortable': 'Comoda', 'card_style': 'Estilo de tarjetas',
    'card_elevated': 'Elevadas', 'card_outlined': 'Contorno',
    'card_flat': 'Planas', 'language': 'Idioma',
    'navigation': 'Navegacion', 'nav_pill': 'Pildora flotante',
    'nav_classic': 'Clasica', 'surfaces': 'Superficies',
    'surface_frosted': 'Cristal esmerilado', 'surface_blur': 'Desenfoque',
    'surface_solid': 'Solido', 'surface_intensity': 'Intensidad del desenfoque',
    'ambient_glow': 'Luces de fondo',
    'notifications': 'Notificaciones', 'notification_permission': 'Permiso de notificaciones',
    'exact_alarms': 'Alarmas exactas', 'daily_summary': 'Resumen diario',
    'sound': 'Sonido', 'vibration': 'Vibracion', 'security': 'Seguridad',
    'app_lock': 'Bloqueo de la app', 'biometric': 'Huella / rostro',
    'pin': 'PIN', 'set_pin': 'Establecer PIN', 'account': 'Cuenta',
    'login': 'Iniciar sesion', 'logout': 'Cerrar sesion',
    'register': 'Crear cuenta', 'email': 'Correo', 'password': 'Contrasena',
    'continue_without_account': 'Continuar sin cuenta',
    'home_sections': 'Secciones de inicio', 'widget_style': 'Estilo del widget',
    'backup': 'Copia de seguridad', 'export': 'Exportar',
    'import': 'Importar', 'nlp': 'Lenguaje natural',
    'onboarding_title': 'Bienvenido a Recordatorios',
    'onboarding_subtitle': 'Organiza tu vida con alarmas, listas y recordatorios por ubicacion.',
    'get_started': 'Comenzar', 'unlock': 'Desbloquear',
    'enter_pin': 'Introduce tu PIN', 'wrong_pin': 'PIN incorrecto',
    'productive_stats': 'Estadisticas de productividad',
    'completed_today': 'Completados hoy', 'pending_tasks': 'Pendientes',
    'overdue': 'Atrasados', 'completion_rate': 'Tasa de finalizacion',
    'streak': 'Racha de dias', 'by_priority': 'Por prioridad',
    'last_7_days': 'Ultimos 7 dias',
    // Listas / carpetas
    'my_lists': 'Mis listas', 'new_list': 'Nueva lista',
    'new_folder': 'Nueva carpeta', 'list_name': 'Nombre', 'color': 'Color',
    'icon': 'Icono', 'folder': 'Carpeta', 'no_folder': 'Sin carpeta',
    'no_results': 'Sin resultados',
    'sound_notifications': 'Sonido en notificaciones',
    'vibration_notifications': 'Vibracion en notificaciones',
    'no_reminders_today': 'Sin recordatorios para hoy',
    'swipe_or_tap_add': 'Desliza o pulsa + para crear uno.',
  };

  static const Map<String, String> _en = {
    'app_name': 'Reminders',
    'cancel': 'Cancel', 'save': 'Save', 'delete': 'Delete',
    'edit': 'Edit', 'done': 'Done', 'add': 'Add', 'close': 'Close',
    'ok': 'OK', 'search': 'Search', 'settings': 'Settings',
    'back': 'Back', 'continue': 'Continue', 'skip': 'Skip',
    'today': 'Today', 'scheduled': 'Scheduled', 'all': 'All',
    'flagged': 'Flagged', 'completed': 'Completed', 'lists': 'Lists',
    'statistics': 'Statistics', 'calendar': 'Calendar',
    'good_morning': 'Good morning', 'good_afternoon': 'Good afternoon',
    'good_evening': 'Good evening',
    'no_reminders': 'No reminders', 'quick_add_hint': 'Add a reminder...',
    'new_reminder': 'New reminder',
    'title': 'Title', 'notes': 'Notes', 'due_date': 'Date',
    'time': 'Time', 'priority': 'Priority', 'priority_low': 'Low',
    'priority_medium': 'Medium', 'priority_high': 'High',
    'tags': 'Tags', 'subtasks': 'Subtasks', 'attachments': 'Attachments',
    'repeat': 'Repeat', 'location': 'Location', 'alerts': 'Alerts',
    'flag': 'Flag', 'add_subtask': 'Add subtask',
    'add_image': 'Image', 'add_link': 'Link', 'link_url': 'Link URL',
    'repeat_none': 'Never', 'repeat_daily': 'Daily',
    'repeat_weekly': 'Weekly', 'repeat_monthly': 'Monthly',
    'repeat_yearly': 'Yearly', 'repeat_custom': 'Custom days',
    'repeat_every_hours': 'Every X hours', 'repeat_every_days': 'Every X days',
    'alerts_advance': 'Remind before', 'at_time': 'At time',
    'minutes_before': 'min before', 'add_alert': 'Add alert',
    'place': 'Place', 'on_arrive': 'On arrive', 'on_leave': 'On leave',
    'pick_location': 'Pick location', 'list': 'List',
    'complete': 'Complete', 'snooze': 'Snooze',
    'snooze_5': '5 minutes', 'snooze_60': '1 hour', 'snooze_tomorrow': 'Tomorrow',
    'snooze_custom': 'Custom',
    'appearance': 'Appearance', 'theme': 'Theme', 'theme_light': 'Light',
    'theme_dark': 'Dark', 'theme_system': 'Automatic',
    'accent_color': 'Accent color', 'dynamic_color': 'System colors',
    'theme_presets': 'Theme presets', 'background': 'Background',
    'background_color': 'Color', 'background_gradient': 'Gradient',
    'background_image': 'Image', 'typography': 'Typography',
    'font_size': 'Font size', 'corner_radius': 'Corner radius',
    'density': 'Density', 'density_compact': 'Compact',
    'density_comfortable': 'Comfortable', 'card_style': 'Card style',
    'card_elevated': 'Elevated', 'card_outlined': 'Outlined',
    'card_flat': 'Flat', 'language': 'Language',
    'navigation': 'Navigation', 'nav_pill': 'Floating pill',
    'nav_classic': 'Classic', 'surfaces': 'Surfaces',
    'surface_frosted': 'Frosted glass', 'surface_blur': 'Blur',
    'surface_solid': 'Solid', 'surface_intensity': 'Blur intensity',
    'ambient_glow': 'Ambient glow',
    'notifications': 'Notifications', 'notification_permission': 'Notification permission',
    'exact_alarms': 'Exact alarms', 'daily_summary': 'Daily summary',
    'sound': 'Sound', 'vibration': 'Vibration', 'security': 'Security',
    'app_lock': 'App lock', 'biometric': 'Fingerprint / face',
    'pin': 'PIN', 'set_pin': 'Set PIN', 'account': 'Account',
    'login': 'Log in', 'logout': 'Log out',
    'register': 'Sign up', 'email': 'Email', 'password': 'Password',
    'continue_without_account': 'Continue without account',
    'home_sections': 'Home sections', 'widget_style': 'Widget style',
    'backup': 'Backup', 'export': 'Export',
    'import': 'Import', 'nlp': 'Natural language',
    'onboarding_title': 'Welcome to Reminders',
    'onboarding_subtitle': 'Organize your life with alarms, lists and location reminders.',
    'get_started': 'Get started', 'unlock': 'Unlock',
    'enter_pin': 'Enter your PIN', 'wrong_pin': 'Wrong PIN',
    'productive_stats': 'Productivity statistics',
    'completed_today': 'Completed today', 'pending_tasks': 'Pending',
    'overdue': 'Overdue', 'completion_rate': 'Completion rate',
    'streak': 'Day streak', 'by_priority': 'By priority',
    'last_7_days': 'Last 7 days',
    // Lists / folders
    'my_lists': 'My Lists', 'new_list': 'New list',
    'new_folder': 'New folder', 'list_name': 'Name', 'color': 'Color',
    'icon': 'Icon', 'folder': 'Folder', 'no_folder': 'No folder',
    'no_results': 'No results',
    'sound_notifications': 'Sound in notifications',
    'vibration_notifications': 'Vibration in notifications',
    'no_reminders_today': 'No reminders for today',
    'swipe_or_tap_add': 'Swipe or tap + to create one.',
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['es', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale.languageCode == 'en' ? AppLanguage.en : AppLanguage.es);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Acceso rapido: `context.tr('key')`.
extension LocalizationX on BuildContext {
  String tr(String key) => AppLocalizations.of(this).tr(key);
}
