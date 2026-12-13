import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/utils.dart';
import '../data/models/enums.dart';
import '../data/models/reminder.dart';
import '../providers/settings_provider.dart';

/// Tarjeta de recordatorio con deslizar para completar/eliminar y bandera.
class ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleFlag;
  final String? listName;
  final Color? listColor;
  final bool showDragHandle;
  final Widget? dragHandle;
  final bool compact;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
    this.onComplete,
    this.onDelete,
    this.onToggleFlag,
    this.listName,
    this.listColor,
    this.showDragHandle = false,
    this.dragHandle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final en = context.watch<SettingsProvider>().settings.language ==
        AppLanguage.en;
    final overdue = Utils.isOverdue(reminder);
    final corner = theme.extension<AppVisuals>()?.cornerRadius ?? 18.0;
    final radius = BorderRadius.circular(corner);

    final card = Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, compact ? 10 : 13, 10, compact ? 10 : 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Checkbox(
                completed: reminder.isCompleted,
                color: reminder.priority == Priority.high
                    ? Utils.priorityColor(Priority.high)
                    : (listColor ?? theme.colorScheme.primary),
                onTap: onComplete,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (listColor != null)
                          Container(
                            width: 4,
                            height: 18,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: listColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            reminder.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: reminder.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: reminder.isCompleted
                                  ? theme.disabledColor
                                  : null,
                            ),
                          ),
                        ),
                        if (reminder.isFlagged)
                          Icon(Icons.flag_rounded,
                              size: 16, color: Utils.priorityColor(Priority.high)),
                      ],
                    ),
                    if (reminder.notes.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        reminder.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.hintColor),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (reminder.dueDate != null)
                          _Meta(
                            icon: Icons.schedule_rounded,
                            text: Utils.dueLabel(reminder.dueDate,
                                hasTime: reminder.hasTime, en: en),
                            color: overdue ? Utils.priorityColor(Priority.high) : null,
                          ),
                        if (reminder.location != null)
                          _Meta(
                            icon: Icons.place_rounded,
                            text: reminder.location!.placeName,
                          ),
                        if (reminder.repeatRule.isRepeating)
                          _Meta(
                            icon: Icons.repeat_rounded,
                            text: Utils.repeatLabel(reminder.repeatRule, en: en),
                          ),
                        if (reminder.subtasks.isNotEmpty)
                          _Meta(
                            icon: Icons.checklist_rounded,
                            text:
                                '${reminder.subtaskDoneCount}/${reminder.subtasks.length}',
                          ),
                        if (listName != null)
                          _Meta(
                            icon: Icons.list_alt_rounded,
                            text: listName!,
                            color: listColor,
                          ),
                      ],
                    ),
                    if (reminder.subtasks.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: reminder.subtaskProgress,
                          minHeight: 4,
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showDragHandle)
                dragHandle ??
                    Padding(
                      padding: const EdgeInsets.only(left: 4, top: 2),
                      child: Icon(Icons.drag_indicator_rounded,
                          color: theme.hintColor),
                    ),
            ],
          ),
        ),
      ),
    );

    return Slidable(
      key: ValueKey(reminder.id),
      groupTag: 'reminders',
      startActionPane: onComplete == null
          ? null
          : ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.26,
              children: [
                SlidableAction(
                  onPressed: (_) => onComplete!(),
                  backgroundColor: const Color(0xFF34C759),
                  foregroundColor: Colors.white,
                  icon: reminder.isCompleted
                      ? Icons.undo_rounded
                      : Icons.check_rounded,
                  label: en ? 'Done' : 'Hecho',
                ),
              ],
            ),
      endActionPane: (onDelete == null && onToggleFlag == null)
          ? null
          : ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.44,
              children: [
                if (onToggleFlag != null)
                  SlidableAction(
                    onPressed: (_) => onToggleFlag!(),
                    backgroundColor: const Color(0xFFFF9500),
                    foregroundColor: Colors.white,
                    icon: Icons.flag_rounded,
                    label: en ? 'Flag' : 'Bandera',
                  ),
                if (onDelete != null)
                  SlidableAction(
                    onPressed: (_) => onDelete!(),
                    backgroundColor: const Color(0xFFFF3B30),
                    foregroundColor: Colors.white,
                    icon: Icons.delete_rounded,
                    label: en ? 'Delete' : 'Borrar',
                  ),
              ],
            ),
      child: card,
    );
  }
}

class _Checkbox extends StatelessWidget {
  final bool completed;
  final Color color;
  final VoidCallback? onTap;
  const _Checkbox({required this.completed, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completed ? color : Colors.transparent,
          border: Border.all(
            color: completed ? color : Theme.of(context).hintColor,
            width: 1.6,
          ),
        ),
        child: completed
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : null,
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const _Meta({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).hintColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: c),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 12, color: c)),
      ],
    );
  }
}
