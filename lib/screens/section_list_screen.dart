import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../data/models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';
import 'reminder_edit_screen.dart';

/// Lista de recordatorios de una seccion (Hoy, Programados, Todos, Marcados,
/// Completados) con reordenar, deslizar y mover entre listas.
class SectionListScreen extends StatelessWidget {
  final HomeSection section;
  const SectionListScreen({super.key, required this.section});

  String _title(BuildContext context) => context.tr(section.key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final en = context.watch<SettingsProvider>().settings.language == AppLanguage.en;
    final items = provider.remindersForSection(section);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_title(context)),
        actions: [
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: provider.setSort,
            itemBuilder: (context) => [
              _sortItem(SortOption.manual, en ? 'Manual' : 'Personalizado'),
              _sortItem(SortOption.dueDate, en ? 'Due date' : 'Fecha'),
              _sortItem(SortOption.priority, en ? 'Priority' : 'Prioridad'),
              _sortItem(SortOption.title, en ? 'Title' : 'Titulo'),
              _sortItem(SortOption.created, en ? 'Created' : 'Creado'),
            ],
          ),
        ],
      ),
      body: items.isEmpty
          ? EmptyState(title: context.tr('no_reminders'))
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
              itemCount: items.length,
              onReorder: (o, n) => provider.reorderWithinSection(section, o, n),
              itemBuilder: (context, i) {
                final r = items[i];
                final list = provider.listById(r.listId);
                return _card(context, provider, r, list, i);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => const ReminderEditScreen(),
        )),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  PopupMenuItem<SortOption> _sortItem(SortOption o, String label) =>
      PopupMenuItem(value: o, child: Text(label));

  Widget _card(BuildContext context, ReminderProvider provider, Reminder r,
      dynamic list, int index) {
    return ReorderableDragStartListener(
      key: ValueKey(r.id),
      index: index,
      child: GestureDetector(
        onLongPress: () => _showMoveSheet(context, provider, r),
        child: ReminderCard(
          reminder: r,
          listName: list?.name as String?,
          listColor: list?.color as Color?,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ReminderEditScreen(reminder: r),
          )),
          onComplete: () =>
              provider.completeReminder(r.id!, completed: !r.isCompleted),
          onDelete: () => provider.deleteReminder(r.id!),
          onToggleFlag: () => provider.toggleFlag(r.id!),
        ),
      ),
    );
  }

  void _showMoveSheet(BuildContext context, ReminderProvider provider, Reminder r) {
    final en = context.read<SettingsProvider>().settings.language == AppLanguage.en;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(en ? 'Move to list' : 'Mover a lista',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final l in provider.lists)
              ListTile(
                leading: Icon(l.icon, color: l.color),
                title: Text(l.name),
                trailing: r.listId == l.id ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  provider.moveToList(r.id!, l.id);
                  Navigator.of(ctx).pop();
                },
              ),
            ListTile(
              leading: const Icon(Icons.inbox_rounded),
              title: Text(en ? 'No list' : 'Sin lista'),
              onTap: () {
                provider.moveToList(r.id!, null);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
