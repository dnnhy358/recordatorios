import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/enums.dart';
import '../providers/settings_provider.dart';

/// Aplica el fondo elegido (color, degradado o imagen) a toda la app.
class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  const BackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget background;

    switch (settings.backgroundType) {
      case BackgroundType.gradient:
        background = DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: settings.gradientColors.map(Color.new).toList(),
            ),
          ),
          child: Container(
            color: isDark
                ? Colors.black.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.15),
          ),
        );
        break;
      case BackgroundType.image:
        final path = settings.backgroundImagePath;
        if (path != null && File(path).existsSync()) {
          background = DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: FileImage(File(path)),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.25),
            ),
          );
        } else {
          background = ColoredBox(color: theme.colorScheme.surface);
        }
        break;
      case BackgroundType.color:
        final c = Color(settings.backgroundColorValue);
        background = ColoredBox(
          color: settings.backgroundColorValue == 0 || c.a == 0
              ? theme.colorScheme.surface
              : c,
        );
        break;
    }

    return Stack(
      children: [
        Positioned.fill(child: background),
        Positioned.fill(child: child),
      ],
    );
  }
}
