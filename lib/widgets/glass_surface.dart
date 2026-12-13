import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/models/enums.dart';

/// Superficie configurable de la app. Segun el ajuste del usuario se dibuja
/// como cristal esmerilado (frosted), desenfoque puro (blur) o solida.
/// Es la pieza base de la estetica glassmorphism: bordes redondeados,
/// profundidad flotante y borde luminoso.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tint;
  final double? blur;
  final double? alpha;
  final bool bordered;
  final bool shadow;
  final Color? glowColor;
  final VoidCallback? onTap;

  const GlassSurface({
    super.key,
    required this.child,
    this.radius,
    this.padding,
    this.margin,
    this.tint,
    this.blur,
    this.alpha,
    this.bordered = true,
    this.shadow = true,
    this.glowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = theme.extension<AppVisuals>() ??
        const AppVisuals(cornerRadius: 18, accent: Color(0xFF6750A4));
    final style = visuals.surfaceStyle;
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final r = radius ?? visuals.cornerRadius;
    final b = blur ?? visuals.blur;
    final base = tint ?? scheme.surface;

    BoxDecoration decoration;

    switch (style) {
      case SurfaceStyle.solid:
        decoration = BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(r),
          border: null,
        );
        break;
      case SurfaceStyle.blur:
        decoration = BoxDecoration(
          color: base.withValues(alpha: alpha ?? (isDark ? 0.5 : 0.62)),
          borderRadius: BorderRadius.circular(r),
          border: null,
        );
        break;
      case SurfaceStyle.frosted:
        final fill = base.withValues(alpha: alpha ?? (isDark ? 0.36 : 0.5));
        final highlight = Color.lerp(fill, Colors.white, isDark ? 0.06 : 0.14)!;
        decoration = BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [highlight, fill],
          ),
          borderRadius: BorderRadius.circular(r),
          border: bordered
              ? Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.55),
                  width: 0.8,
                )
              : null,
        );
        break;
    }

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(r),
          onTap: onTap,
          child: content,
        ),
      );
    }

    Widget surface = DecoratedBox(decoration: decoration, child: content);

    if (style != SurfaceStyle.solid) {
      surface = ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: b, sigmaY: b),
          child: surface,
        ),
      );
    }

    final shadows = <BoxShadow>[
      if (shadow)
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
          blurRadius: 26,
          offset: const Offset(0, 12),
          spreadRadius: -10,
        ),
      if (glowColor != null)
        BoxShadow(
          color: glowColor!.withValues(alpha: 0.5),
          blurRadius: 26,
          spreadRadius: -4,
        ),
    ];

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          boxShadow: shadows,
        ),
        child: surface,
      ),
    );
  }
}
