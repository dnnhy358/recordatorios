import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/settings_provider.dart';
import 'glass_surface.dart';

/// Selector de fecha con la estetica de la app (superficie glass + acento).
Future<DateTime?> showGlassDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = DateTime.now();
  return showGeneralDialog<DateTime>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'date-picker',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, anim, sec) => _GlassDatePickerDialog(
      initialDate: initialDate ?? now,
      firstDate: firstDate ?? DateTime(now.year - 5),
      lastDate: lastDate ?? DateTime(now.year + 5),
    ),
    transitionBuilder: (ctx, anim, sec, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

class _GlassDatePickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  const _GlassDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_GlassDatePickerDialog> createState() => _GlassDatePickerDialogState();
}

class _GlassDatePickerDialogState extends State<_GlassDatePickerDialog> {
  late DateTime _visible;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = _clamp(widget.initialDate);
    _visible = DateTime(_selected.year, _selected.month);
  }

  DateTime _clamp(DateTime d) {
    if (d.isBefore(widget.firstDate)) return widget.firstDate;
    if (d.isAfter(widget.lastDate)) return widget.lastDate;
    return d;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visible = DateTime(_visible.year, _visible.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.extension<AppVisuals>()?.accent ?? theme.colorScheme.primary;
    final weekMonday =
        context.select((SettingsProvider p) => p.settings.weekStartMonday);
    final locale =
        context.select((SettingsProvider p) => p.settings.language).name;

    final firstOfMonth = DateTime(_visible.year, _visible.month, 1);
    final daysInMonth = DateTime(_visible.year, _visible.month + 1, 0).day;
    final offset =
        weekMonday ? firstOfMonth.weekday - 1 : firstOfMonth.weekday % 7;
    final cells = offset + daysInMonth;
    final rows = (cells / 7).ceil();
    final now = DateTime.now();

    final weekdayLabels = _weekdayLabels(weekMonday, locale);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          // Material transparente para que los textos del dialogo hereden
          // el estilo del tema (sin el rojo de error de Flutter).
          child: Material(
            type: MaterialType.transparency,
            child: GlassSurface(
              radius: 28,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM(locale).format(_visible),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (final w in weekdayLabels)
                      Expanded(
                        child: Center(
                          child: Text(w,
                              style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.hintColor)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                for (var r = 0; r < rows; r++)
                  Row(
                    children: [
                      for (var c = 0; c < 7; c++)
                        Expanded(child: _cell(r * 7 + c, offset, daysInMonth,
                            accent, now, firstOfMonth)),
                    ],
                  ),
                const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(MaterialLocalizations.of(context)
                            .cancelButtonLabel),
                      ),
                      const SizedBox(width: 4),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(_selected),
                        child: Text(
                            MaterialLocalizations.of(context).okButtonLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(int index, int offset, int daysInMonth, Color accent,
      DateTime now, DateTime firstOfMonth) {
    final day = index - offset + 1;
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 40);
    final date = DateTime(firstOfMonth.year, firstOfMonth.month, day);
    final disabled =
        date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate);
    final isSelected = date.year == _selected.year &&
        date.month == _selected.month &&
        date.day == _selected.day;
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    final theme = Theme.of(context);
    final dayColor = disabled
        ? theme.disabledColor
        : isSelected
            ? Colors.white
            : theme.colorScheme.onSurface;

    return GestureDetector(
      onTap: disabled ? null : () => setState(() => _selected = date),
      child: SizedBox(
        height: 40,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isSelected ? accent : Colors.transparent,
              shape: BoxShape.circle,
              border: isToday && !isSelected
                  ? Border.all(color: accent, width: 1.2)
                  : null,
            ),
            child: Center(
              child: Text(
                '$day',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: dayColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<String> _weekdayLabels(bool mondayFirst, String locale) {
    final base = DateTime(2024, 1, 1); // lunes
    final fmt = DateFormat.E(locale);
    final list = <String>[];
    for (var i = 0; i < 7; i++) {
      final d = base.add(Duration(days: mondayFirst ? i : i + 6));
      list.add(fmt.format(d).substring(0, 1).toUpperCase());
    }
    return list;
  }
}
