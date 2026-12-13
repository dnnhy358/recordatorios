import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../core/localization/app_localizations.dart';
import '../core/utils.dart';
import '../data/models/enums.dart';
import '../data/models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';
import 'reminder_edit_screen.dart';

/// Vista de calendario con los recordatorios por dia.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final en = settings.language == AppLanguage.en;
    final dayReminders = provider.forDay(_selected);

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: TableCalendar<Reminder>(
            locale: settings.language.name,
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focused,
            startingDayOfWeek:
                settings.weekStartMonday ? StartingDayOfWeek.monday : StartingDayOfWeek.sunday,
            selectedDayPredicate: (d) => isSameDay(d, _selected),
            eventLoader: (day) => provider
                .reminders
                .where((r) =>
                    r.dueDate != null && isSameDay(r.dueDate, day))
                .toList(),
            onDaySelected: (sel, foc) =>
                setState(() { _selected = sel; _focused = foc; }),
            onPageChanged: (foc) => _focused = foc,
            calendarStyle: const CalendarStyle(
              markersMaxCount: 4,
              cellMargin: EdgeInsets.all(5),
            ),
            headerStyle: const HeaderStyle(formatButtonVisible: false),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                Utils.dueLabel(_selected, hasTime: false, en: en),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text('${dayReminders.length}',
                  style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
        Expanded(
          child: dayReminders.isEmpty
              ? EmptyState(
                  icon: Icons.event_available_rounded,
                  title: context.tr('no_reminders'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                  itemCount: dayReminders.length,
                  itemBuilder: (context, i) {
                    final r = dayReminders[i];
                    final list = provider.listById(r.listId);
                    return ReminderCard(
                      reminder: r,
                      listName: list?.name,
                      listColor: list?.color,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ReminderEditScreen(reminder: r),
                      )),
                      onComplete: () => provider.completeReminder(r.id!,
                          completed: !r.isCompleted),
                      onDelete: () => provider.deleteReminder(r.id!),
                      onToggleFlag: () => provider.toggleFlag(r.id!),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
