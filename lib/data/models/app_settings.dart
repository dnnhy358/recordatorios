import 'dart:convert';
import 'enums.dart';

/// Todas las preferencias de personalizacion y comportamiento de la app.
/// Se persisten como JSON en SharedPreferences.
class AppSettings {
  AppThemeMode themeMode;
  int accentColorValue;
  bool useDynamicColor;
  String themePresetName;

  BackgroundType backgroundType;
  int backgroundColorValue;
  List<int> gradientColors;
  String? backgroundImagePath;

  String fontFamily;
  double fontScale;
  double cornerRadius;
  Density density;
  CardStyle cardStyle;

  /// Estilo de la barra de navegacion (pildora flotante o clasica).
  NavBarStyle navBarStyle;

  /// Estilo de las superficies (frosted glass, desenfoque o solido).
  SurfaceStyle surfaceStyle;

  /// Intensidad del desenfoque de las superficies (px).
  double surfaceBlur;

  /// Luces de fondo (resplandor rosa/violeta tras las superficies).
  bool ambientGlow;

  /// Orden de las secciones de inicio (claves de HomeSection).
  List<String> homeSectionOrder;

  /// Visibilidad de cada seccion (clave -> visible).
  Map<String, bool> homeSectionVisibility;

  /// Estilo del widget: 'light' | 'dark' | 'system' | 'accent'.
  String widgetStyle;
  int widgetBackgroundColorValue;
  int widgetTextColorValue;

  AppLanguage language;

  bool lockEnabled;
  LockType lockType;

  bool globalSoundEnabled;
  bool globalVibrationEnabled;

  bool dailySummaryEnabled;
  int dailySummaryHour;
  int dailySummaryMinute;

  bool notificationsEnabled;
  bool exactAlarmsEnabled;

  bool onboardingCompleted;

  /// Procesar lenguaje natural al crear recordatorios.
  bool nlpEnabled;

  /// Semana empieza en lunes.
  bool weekStartMonday;

  AppSettings({
    this.themeMode = AppThemeMode.system,
    this.accentColorValue = 0xFF007AFF,
    this.useDynamicColor = false,
    this.themePresetName = 'ios',
    this.backgroundType = BackgroundType.color,
    this.backgroundColorValue = 0x00000000,
    this.gradientColors = const [0xFF6A11CB, 0xFF2575FC],
    this.backgroundImagePath,
    this.fontFamily = 'Default',
    this.fontScale = 1.0,
    this.cornerRadius = 18,
    this.density = Density.comfortable,
    this.cardStyle = CardStyle.elevated,
    this.navBarStyle = NavBarStyle.pill,
    this.surfaceStyle = SurfaceStyle.frosted,
    this.surfaceBlur = 18,
    this.ambientGlow = true,
    List<String>? homeSectionOrder,
    Map<String, bool>? homeSectionVisibility,
    this.widgetStyle = 'system',
    this.widgetBackgroundColorValue = 0xFFF2F2F7,
    this.widgetTextColorValue = 0xFF1C1C1E,
    this.language = AppLanguage.es,
    this.lockEnabled = false,
    this.lockType = LockType.none,
    this.globalSoundEnabled = true,
    this.globalVibrationEnabled = true,
    this.dailySummaryEnabled = false,
    this.dailySummaryHour = 8,
    this.dailySummaryMinute = 0,
    this.notificationsEnabled = true,
    this.exactAlarmsEnabled = true,
    this.onboardingCompleted = false,
    this.nlpEnabled = true,
    this.weekStartMonday = true,
  })  : homeSectionOrder = homeSectionOrder ??
            HomeSection.values.map((e) => e.key).toList(),
        homeSectionVisibility = homeSectionVisibility ??
            {for (final s in HomeSection.values) s.key: true};

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.index,
        'accentColorValue': accentColorValue,
        'useDynamicColor': useDynamicColor,
        'themePresetName': themePresetName,
        'backgroundType': backgroundType.index,
        'backgroundColorValue': backgroundColorValue,
        'gradientColors': gradientColors,
        'backgroundImagePath': backgroundImagePath,
        'fontFamily': fontFamily,
        'fontScale': fontScale,
        'cornerRadius': cornerRadius,
        'density': density.index,
        'cardStyle': cardStyle.index,
        'navBarStyle': navBarStyle.index,
        'surfaceStyle': surfaceStyle.index,
        'surfaceBlur': surfaceBlur,
        'ambientGlow': ambientGlow,
        'homeSectionOrder': homeSectionOrder,
        'homeSectionVisibility': homeSectionVisibility,
        'widgetStyle': widgetStyle,
        'widgetBackgroundColorValue': widgetBackgroundColorValue,
        'widgetTextColorValue': widgetTextColorValue,
        'language': language.index,
        'lockEnabled': lockEnabled,
        'lockType': lockType.index,
        'globalSoundEnabled': globalSoundEnabled,
        'globalVibrationEnabled': globalVibrationEnabled,
        'dailySummaryEnabled': dailySummaryEnabled,
        'dailySummaryHour': dailySummaryHour,
        'dailySummaryMinute': dailySummaryMinute,
        'notificationsEnabled': notificationsEnabled,
        'exactAlarmsEnabled': exactAlarmsEnabled,
        'onboardingCompleted': onboardingCompleted,
        'nlpEnabled': nlpEnabled,
        'weekStartMonday': weekStartMonday,
      };

  String encode() => jsonEncode(toJson());

  factory AppSettings.fromJson(Map<String, dynamic> m) => AppSettings(
        themeMode: AppThemeModeX.fromValue(m['themeMode'] as int?),
        accentColorValue: (m['accentColorValue'] ?? 0xFF007AFF) as int,
        useDynamicColor: (m['useDynamicColor'] ?? false) as bool,
        themePresetName: (m['themePresetName'] ?? 'ios') as String,
        backgroundType: BackgroundType
            .values[(m['backgroundType'] ?? 0).clamp(0, 2) as int],
        backgroundColorValue: (m['backgroundColorValue'] ?? 0x00000000) as int,
        gradientColors: ((m['gradientColors'] as List?) ?? const [0xFF6A11CB, 0xFF2575FC])
            .map((e) => (e as num).toInt())
            .toList(),
        backgroundImagePath: m['backgroundImagePath'] as String?,
        fontFamily: (m['fontFamily'] ?? 'Default') as String,
        fontScale: ((m['fontScale'] ?? 1.0) as num).toDouble(),
        cornerRadius: ((m['cornerRadius'] ?? 18) as num).toDouble(),
        density: Density.values[(m['density'] ?? 0).clamp(0, 1) as int],
        cardStyle: CardStyle.values[(m['cardStyle'] ?? 0).clamp(0, 2) as int],
        navBarStyle: NavBarStyleX.fromValue(m['navBarStyle'] as int?),
        surfaceStyle: SurfaceStyleX.fromValue(m['surfaceStyle'] as int?),
        surfaceBlur: ((m['surfaceBlur'] ?? 18) as num).toDouble(),
        ambientGlow: (m['ambientGlow'] ?? true) as bool,
        homeSectionOrder: ((m['homeSectionOrder'] as List?) ??
                HomeSection.values.map((e) => e.key).toList())
            .map((e) => e.toString())
            .toList(),
        homeSectionVisibility: ((m['homeSectionVisibility'] as Map?) ??
                {for (final s in HomeSection.values) s.key: true})
            .map((k, v) => MapEntry(k.toString(), v as bool)),
        widgetStyle: (m['widgetStyle'] ?? 'system') as String,
        widgetBackgroundColorValue:
            (m['widgetBackgroundColorValue'] ?? 0xFFF2F2F7) as int,
        widgetTextColorValue: (m['widgetTextColorValue'] ?? 0xFF1C1C1E) as int,
        language: AppLanguageX.fromValue(m['language'] as int?),
        lockEnabled: (m['lockEnabled'] ?? false) as bool,
        lockType: LockType.values[(m['lockType'] ?? 0).clamp(0, 2) as int],
        globalSoundEnabled: (m['globalSoundEnabled'] ?? true) as bool,
        globalVibrationEnabled: (m['globalVibrationEnabled'] ?? true) as bool,
        dailySummaryEnabled: (m['dailySummaryEnabled'] ?? false) as bool,
        dailySummaryHour: (m['dailySummaryHour'] ?? 8) as int,
        dailySummaryMinute: (m['dailySummaryMinute'] ?? 0) as int,
        notificationsEnabled: (m['notificationsEnabled'] ?? true) as bool,
        exactAlarmsEnabled: (m['exactAlarmsEnabled'] ?? true) as bool,
        onboardingCompleted: (m['onboardingCompleted'] ?? false) as bool,
        nlpEnabled: (m['nlpEnabled'] ?? true) as bool,
        weekStartMonday: (m['weekStartMonday'] ?? true) as bool,
      );

  factory AppSettings.decode(String raw) =>
      AppSettings.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));

  AppSettings copyWith({
    AppThemeMode? themeMode,
    int? accentColorValue,
    bool? useDynamicColor,
    String? themePresetName,
    BackgroundType? backgroundType,
    int? backgroundColorValue,
    List<int>? gradientColors,
    String? backgroundImagePath,
    bool clearBackgroundImage = false,
    String? fontFamily,
    double? fontScale,
    double? cornerRadius,
    Density? density,
    CardStyle? cardStyle,
    NavBarStyle? navBarStyle,
    SurfaceStyle? surfaceStyle,
    double? surfaceBlur,
    bool? ambientGlow,
    List<String>? homeSectionOrder,
    Map<String, bool>? homeSectionVisibility,
    String? widgetStyle,
    int? widgetBackgroundColorValue,
    int? widgetTextColorValue,
    AppLanguage? language,
    bool? lockEnabled,
    LockType? lockType,
    bool? globalSoundEnabled,
    bool? globalVibrationEnabled,
    bool? dailySummaryEnabled,
    int? dailySummaryHour,
    int? dailySummaryMinute,
    bool? notificationsEnabled,
    bool? exactAlarmsEnabled,
    bool? onboardingCompleted,
    bool? nlpEnabled,
    bool? weekStartMonday,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        accentColorValue: accentColorValue ?? this.accentColorValue,
        useDynamicColor: useDynamicColor ?? this.useDynamicColor,
        themePresetName: themePresetName ?? this.themePresetName,
        backgroundType: backgroundType ?? this.backgroundType,
        backgroundColorValue:
            backgroundColorValue ?? this.backgroundColorValue,
        gradientColors: gradientColors ?? this.gradientColors,
        backgroundImagePath:
            clearBackgroundImage ? null : (backgroundImagePath ?? this.backgroundImagePath),
        fontFamily: fontFamily ?? this.fontFamily,
        fontScale: fontScale ?? this.fontScale,
        cornerRadius: cornerRadius ?? this.cornerRadius,
        density: density ?? this.density,
        cardStyle: cardStyle ?? this.cardStyle,
        navBarStyle: navBarStyle ?? this.navBarStyle,
        surfaceStyle: surfaceStyle ?? this.surfaceStyle,
        surfaceBlur: surfaceBlur ?? this.surfaceBlur,
        ambientGlow: ambientGlow ?? this.ambientGlow,
        homeSectionOrder: homeSectionOrder ?? this.homeSectionOrder,
        homeSectionVisibility:
            homeSectionVisibility ?? this.homeSectionVisibility,
        widgetStyle: widgetStyle ?? this.widgetStyle,
        widgetBackgroundColorValue:
            widgetBackgroundColorValue ?? this.widgetBackgroundColorValue,
        widgetTextColorValue:
            widgetTextColorValue ?? this.widgetTextColorValue,
        language: language ?? this.language,
        lockEnabled: lockEnabled ?? this.lockEnabled,
        lockType: lockType ?? this.lockType,
        globalSoundEnabled: globalSoundEnabled ?? this.globalSoundEnabled,
        globalVibrationEnabled:
            globalVibrationEnabled ?? this.globalVibrationEnabled,
        dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
        dailySummaryHour: dailySummaryHour ?? this.dailySummaryHour,
        dailySummaryMinute: dailySummaryMinute ?? this.dailySummaryMinute,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        exactAlarmsEnabled: exactAlarmsEnabled ?? this.exactAlarmsEnabled,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        nlpEnabled: nlpEnabled ?? this.nlpEnabled,
        weekStartMonday: weekStartMonday ?? this.weekStartMonday,
      );
}
