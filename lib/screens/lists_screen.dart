import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../data/models/folder.dart';
import '../data/models/task_list.dart';
import '../providers/reminder_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';
import 'list_edit_screen.dart';
import 'reminder_edit_screen.dart';
import 'section_list_screen.dart';

/// Pantalla de listas y carpetas al estilo Apple Reminders: fila de listas
/// inteligentes, seccion "My Lists" con iconos de color y contador.
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  static const _smart = [
    HomeSection.today,
    HomeSection.scheduled,
    HomeSection.all,
    HomeSection.flagged,
  ];

  static const _smartMeta = <HomeSection, (IconData, Color)>{
    HomeSection.today: (Icons.today_rounded, Color(0xFF007AFF)),
    HomeSection.scheduled: (Icons.event_rounded, Color(0xFFFF3B30)),
    HomeSection.all: (Icons.inbox_rounded, Color(0xFF8E8E93)),
    HomeSection.flagged: (Icons.flag_rounded, Color(0xFFFF9500)),
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final folders = provider.folders;
    final rootLists = provider.lists.where((l) => l.folderId == null).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
        children: [
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _smart.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final s = _smart[i];
                final m = _smartMeta[s]!;
                return SizedBox(
                  width: 150,
                  child: CategoryCard(
                    icon: m.$1,
                    color: m.$2,
                    label: context.tr(s.key),
                    count: provider.countOf(s),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SectionListScreen(section: s),
                    )),
                  ),
                );
              },
            ),
          ),
          for (final folder in folders) ...[
            _folderHeader(context, provider, folder),
            for (final l in provider.lists.where((l) => l.folderId == folder.id))
              _listTile(context, provider, l),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 20, 8, 6),
            child: Text(
              context.tr('my_lists'),
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final l in rootLists) _listTile(context, provider, l),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ListEditScreen()),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.tr('new_list')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const ListEditScreen(isFolder: true)),
                  ),
                  icon: const Icon(Icons.create_new_folder_rounded),
                  label: Text(context.tr('new_folder')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _folderHeader(
      BuildContext context, ReminderProvider provider, Folder folder) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 4, 4),
      child: Row(
        children: [
          Icon(folder.icon, color: folder.color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(folder.name,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 18),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ListEditScreen(folder: folder)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            onPressed: () => provider.deleteFolder(folder.id!),
          ),
        ],
      ),
    );
  }

  Widget _listTile(BuildContext context, ReminderProvider provider, TaskList l) {
    final count = provider.countForList(l.id!);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: l.color,
          child: Icon(l.icon, color: Colors.white, size: 18),
        ),
        title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count',
                style: TextStyle(color: Theme.of(context).hintColor)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded,
                color: Theme.of(context).hintColor, size: 20),
          ],
        ),
        onTap: () => _showListSheet(context, provider, l),
      ),
    );
  }

  void _showListSheet(
      BuildContext context, ReminderProvider provider, TaskList l) {
    final items = provider.remindersForList(l.id!);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (ctx, controller) => Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: l.color,
                child: Icon(l.icon, color: Colors.white, size: 18),
              ),
              title: Text(l.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${items.length}'),
              trailing: IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ListEditScreen(list: l)));
                },
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(title: context.tr('no_reminders'))
                  : ListView.builder(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final r = items[i];
                        return ReminderCard(
                          reminder: r,
                          listName: l.name,
                          listColor: l.color,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ReminderEditScreen(reminder: r),
                            ));
                          },
                          onComplete: () => provider.completeReminder(r.id!,
                              completed: !r.isCompleted),
                          onDelete: () => provider.deleteReminder(r.id!),
                          onToggleFlag: () => provider.toggleFlag(r.id!),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
