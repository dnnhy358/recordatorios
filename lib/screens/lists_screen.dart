import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/enums.dart';
import '../data/models/folder.dart';
import '../data/models/task_list.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import 'list_edit_screen.dart';
import 'reminder_edit_screen.dart';

/// Pantalla de listas y carpetas con nombre, color e icono propios.
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final en = context.watch<SettingsProvider>().settings.language == AppLanguage.en;

    final folders = provider.folders;
    final rootLists =
        provider.lists.where((l) => l.folderId == null).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
        children: [
          for (final folder in folders) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
              child: Row(
                children: [
                  Icon(folder.icon, color: folder.color, size: 20),
                  const SizedBox(width: 8),
                  Text(folder.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ListEditScreen(folder: folder)),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    onPressed: () => provider.deleteFolder(folder.id!),
                  ),
                ],
              ),
            ),
            for (final l in provider.lists.where((l) => l.folderId == folder.id))
              _listTile(context, provider, l),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
            child: Text(en ? 'Lists' : 'Listas',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          for (final l in rootLists) _listTile(context, provider, l),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ListEditScreen()),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(en ? 'New list' : 'Nueva lista'),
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
                  label: Text(en ? 'New folder' : 'Nueva carpeta'),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ReminderEditScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _listTile(BuildContext context, ReminderProvider provider, TaskList l) {
    final count = provider.countForList(l.id!);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: l.color.withValues(alpha: 0.18),
          child: Icon(l.icon, color: l.color, size: 20),
        ),
        title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$count'),
        trailing: IconButton(
          icon: const Icon(Icons.edit_rounded, size: 18),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ListEditScreen(list: l)),
          ),
        ),
      ),
    );
  }
}
