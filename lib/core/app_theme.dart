import 'package:flutter/material.dart';

import '../data/models/app_settings.dart';
import '../data/models/enums.dart';

/// Construye el ThemeData a partir de las preferencias del usuario.
class AppTheme {
  static const presets = <String, Color>{
    'ios': Color(0xFF007AFF),
    'material': Color(0xFF6750A4),
    'pastel': Color(0xFFFF80AB),
    'midnight': Color(0xFF3F51B5),
    'sunset': Color(0xFFFF6B00),
    'forest': Color(0xFF2E7D32),
  };

  static Color accentOf(AppSettings s, {ColorScheme? dynamic}) {
    if (s.useDynamicColor && dynamic != null) return dynamic.primary;
    if (s.themePresetName != 'ios' && presets.containsKey(s.themePresetName)) {
      return presets[s.themePresetName]!;
    }
    return Color(s.accentColorValue);
  }

  static ThemeData build(
    AppSettings settings,
    Brightness brightness, {
    ColorScheme? dynamic,
  }) {
    final accent = accentOf(settings, dynamic: dynamic);
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    );

    final radius = BorderRadius.circular(settings.cornerRadius);
    final isCompact = settings.density == Density.compact;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: settings.fontFamily == 'Default' ? null : settings.fontFamily,
    );

    CardThemeData cardTheme;
    switch (settings.cardStyle) {
      case CardStyle.outlined:
        cardTheme = CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: scheme.outlineVariant),
          ),
          elevation: 0,
          clipBehavior: Clip.antiAlias,
        );
        break;
      case CardStyle.flat:
        cardTheme = CardThemeData(
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 0,
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          clipBehavior: Clip.antiAlias,
        );
        break;
      case CardStyle.elevated:
        cardTheme = CardThemeData(
          shape: RoundedRectangleBorder(borderRadius: radius),
          elevation: 1.5,
          clipBehavior: Clip.antiAlias,
        );
        break;
    }

    // Superficies tipo cristal: tarjetas translucidas con borde luminoso.
    if (settings.surfaceStyle != SurfaceStyle.solid) {
      final frosted = settings.surfaceStyle == SurfaceStyle.frosted;
      cardTheme = cardTheme.copyWith(
        color: scheme.surface.withValues(alpha: frosted ? 0.55 : 0.72),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.5),
            width: 0.8,
          ),
        ),
      );
    }

    return base.copyWith(
      cardTheme: cardTheme,
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: radius),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: isCompact ? 0 : 6,
        ),
        minVerticalPadding: isCompact ? 4 : 10,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(settings.cornerRadius * 0.7),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? accent : null,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      extensions: [
        AppVisuals(
          cornerRadius: settings.cornerRadius,
          accent: accent,
          surfaceStyle: settings.surfaceStyle,
          blur: settings.surfaceBlur,
        ),
      ],
    );
  }
}

/// Extension de tema para exponer radios/colores personalizados en toda la app.
class AppVisuals extends ThemeExtension<AppVisuals> {
  final double cornerRadius;
  final Color accent;
  final SurfaceStyle surfaceStyle;
  final double blur;

  const AppVisuals({
    required this.cornerRadius,
    required this.accent,
    this.surfaceStyle = SurfaceStyle.frosted,
    this.blur = 18,
  });

  @override
  AppVisuals copyWith({
    double? cornerRadius,
    Color? accent,
    SurfaceStyle? surfaceStyle,
    double? blur,
  }) =>
      AppVisuals(
        cornerRadius: cornerRadius ?? this.cornerRadius,
        accent: accent ?? this.accent,
        surfaceStyle: surfaceStyle ?? this.surfaceStyle,
        blur: blur ?? this.blur,
      );

  @override
  AppVisuals lerp(ThemeExtension<AppVisuals>? other, double t) {
    if (other is! AppVisuals) return this;
    return AppVisuals(
      cornerRadius: cornerRadius + (other.cornerRadius - cornerRadius) * t,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      surfaceStyle: t < 0.5 ? surfaceStyle : other.surfaceStyle,
      blur: blur + (other.blur - blur) * t,
    );
  }
}
