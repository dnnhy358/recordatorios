/// Enumeraciones y utilidades compartidas por los modelos.

/// Prioridad de un recordatorio.
enum Priority { low, medium, high }

extension PriorityX on Priority {
  int get value => index;
  static Priority fromValue(int? v) =>
      Priority.values[(v ?? 1).clamp(0, Priority.values.length - 1)];
}

/// Tipo de repeticion de un recordatorio.
enum RepeatType {
  none,
  daily,
  weekly,
  monthly,
  yearly,
  customWeekdays,
  everyXHours,
  everyXDays,
}

extension RepeatTypeX on RepeatType {
  int get value => index;
  static RepeatType fromValue(int? v) =>
      RepeatType.values[(v ?? 0).clamp(0, RepeatType.values.length - 1)];
}

/// Modo de tema.
enum AppThemeMode { light, dark, system }

extension AppThemeModeX on AppThemeMode {
  int get value => index;
  static AppThemeMode fromValue(int? v) =>
      AppThemeMode.values[(v ?? 2).clamp(0, AppThemeMode.values.length - 1)];
}

/// Densidad de la interfaz.
enum Density { comfortable, compact }

/// Estilo de las tarjetas.
enum CardStyle { elevated, outlined, flat }

/// Tipo de fondo del tema.
enum BackgroundType { color, gradient, image }

/// Estilo de la barra de navegacion inferior.
enum NavBarStyle { pill, classic }

extension NavBarStyleX on NavBarStyle {
  int get value => index;
  static NavBarStyle fromValue(int? v) =>
      NavBarStyle.values[(v ?? 0).clamp(0, NavBarStyle.values.length - 1)];
}

/// Estilo de las superficies (tarjetas, barras, hojas y dialogos).
enum SurfaceStyle { frosted, blur, solid }

extension SurfaceStyleX on SurfaceStyle {
  int get value => index;
  static SurfaceStyle fromValue(int? v) =>
      SurfaceStyle.values[(v ?? 0).clamp(0, SurfaceStyle.values.length - 1)];
}

/// Tipo de adjunto.
enum AttachmentType { image, link }

/// Disparador de una geocerca.
enum LocationTrigger { arrive, leave }

/// Tipo de bloqueo de la app.
enum LockType { none, biometric, pin }

/// Secciones de la pantalla de inicio.
enum HomeSection { today, scheduled, all, flagged, completed }

extension HomeSectionX on HomeSection {
  String get key => name;
  static HomeSection fromKey(String k) =>
      HomeSection.values.firstWhere((e) => e.name == k, orElse: () => HomeSection.today);
}

/// Idioma de la app.
enum AppLanguage { es, en }

extension AppLanguageX on AppLanguage {
  int get value => index;
  static AppLanguage fromValue(int? v) =>
      AppLanguage.values[(v ?? 0).clamp(0, AppLanguage.values.length - 1)];
  String get code => this == AppLanguage.es ? 'es' : 'en';
}

/// Opciones predefinidas de posposicion (en minutos). null = manana / personalizado.
class SnoozeOption {
  static const int fiveMin = 5;
  static const int oneHour = 60;
  static const int tomorrow = -1; // marca especial
  static const int custom = -2; // marca especial
}
