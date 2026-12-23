import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Item de la barra de navegacion.
class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Barra de navegacion tipo "Liquid Glass UI Tab navigation": una pildora
/// flotante de cristal con desenfoque, borde luminoso e indicador animado.
class LiquidGlassNavBar extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const LiquidGlassNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.extension<AppVisuals>()?.accent ?? theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    // Brillo vibrante rosa/violeta alrededor de la pildora.
    final glow = Color.lerp(accent, const Color(0xFFFF4FD8), 0.5)!;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.16),
            blurRadius: 28,
            offset: const Offset(0, 14),
            spreadRadius: -12,
          ),
          BoxShadow(
            color: glow.withValues(alpha: 0.42),
            blurRadius: 32,
            spreadRadius: -6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        Colors.white.withValues(alpha: 0.16),
                        Colors.white.withValues(alpha: 0.04),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.6),
                        Colors.white.withValues(alpha: 0.28),
                      ],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.65),
                width: 1,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final n = items.length;
                final cell = c.maxWidth / n;
                const pad = 7.0;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutBack,
                      left: cell * index + pad,
                      top: 7,
                      bottom: 7,
                      width: cell - pad * 2,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          color: accent.withValues(alpha: isDark ? 0.30 : 0.18),
                          border: Border.all(
                            color:
                                Colors.white.withValues(alpha: isDark ? 0.28 : 0.75),
                            width: 0.9,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.4),
                              blurRadius: 18,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: Row(
                        children: [
                          for (var i = 0; i < n; i++)
                            Expanded(child: _item(context, i, accent)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int i, Color accent) {
    final selected = i == index;
    final item = items[i];
    final color = selected ? accent : Theme.of(context).hintColor;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => onTap(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: selected ? 1.1 : 1.0,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            child: Icon(
              selected ? item.activeIcon : item.icon,
              color: color,
              size: 22,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: selected
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      ),
    );
  }
}
