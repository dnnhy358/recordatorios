import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../data/models/folder.dart';
import '../data/models/task_list.dart';
import '../providers/reminder_provider.dart';

/// Crear/editar una lista o una carpeta (nombre, color, icono).
class ListEditScreen extends StatefulWidget {
  final TaskList? list;
  final Folder? folder;
  final bool isFolder;

  const ListEditScreen({super.key, this.list, this.folder, this.isFolder = false});

  @override
  State<ListEditScreen> createState() => _ListEditScreenState();
}

class _ListEditScreenState extends State<ListEditScreen> {
  final _nameCtrl = TextEditingController();
  late Color _color;
  late int _iconCode;
  int? _folderId;
  bool _sound = true;
  bool _vibration = true;

  bool get _editingFolder => widget.isFolder || widget.folder != null;
  bool get _isNew =>
      (widget.list == null && widget.folder == null);

  static const _colors = [
    Color(0xFF007AFF), Color(0xFFFF9500), Color(0xFF34C759),
    Color(0xFFFF3B30), Color(0xFF5856D6), Color(0xFFFF2D55),
    Color(0xFF00C7BE), Color(0xFF8E8E93), Color(0xFFAF52DE),
  ];

  static const _listIcons = [
    Icons.list_alt_rounded, Icons.work_rounded, Icons.person_rounded,
    Icons.home_rounded, Icons.shopping_cart_rounded, Icons.school_rounded,
    Icons.fitness_center_rounded, Icons.flight_rounded, Icons.cake_rounded,
    Icons.pets_rounded, Icons.menu_book_rounded, Icons.attach_money_rounded,
    Icons.directions_car_rounded, Icons.medical_services_rounded,
    Icons.sports_esports_rounded, Icons.star_rounded,
  ];

  static const _folderIcons = [
    Icons.folder_rounded, Icons.work_rounded, Icons.home_rounded,
    Icons.star_rounded, Icons.favorite_rounded, Icons.school_rounded,
  ];

  @override
  void initState() {
    super.initState();
    final l = widget.list;
    final f = widget.folder;
    if (l != null) {
      _nameCtrl.text = l.name;
      _color = l.color;
      _iconCode = l.iconCode;
      _folderId = l.folderId;
      _sound = l.soundEnabled;
      _vibration = l.vibrationEnabled;
    } else if (f != null) {
      _nameCtrl.text = f.name;
      _color = f.color;
      _iconCode = f.iconCode;
    } else {
      _color = _colors.first;
      _iconCode = (_editingFolder ? _folderIcons : _listIcons).first.codePoint;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final icons = _editingFolder ? _folderIcons : _listIcons;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_isNew
            ? (_editingFolder ? context.tr('new_folder') : context.tr('new_list'))
            : context.tr('edit')),
        actions: [
          if (!_isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () {
                if (widget.list != null) provider.deleteList(widget.list!.id!);
                if (widget.folder != null) provider.deleteFolder(widget.folder!.id!);
                Navigator.pop(context);
              },
            ),
          IconButton(icon: const Icon(Icons.check_rounded), onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 34,
              backgroundColor: _color.withValues(alpha: 0.18),
              child: Icon(IconData(_iconCode, fontFamily: 'MaterialIcons'),
                  color: _color, size: 32),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: context.tr('list_name'),
              prefixIcon: const Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('color'),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final c in _colors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: _color == c
                          ? Border.all(width: 3, color: Colors.black45)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.tr('icon'),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final i in icons)
                GestureDetector(
                  onTap: () => setState(() => _iconCode = i.codePoint),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _iconCode == i.codePoint
                          ? _color.withValues(alpha: 0.2)
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: _iconCode == i.codePoint
                          ? Border.all(color: _color, width: 2)
                          : null,
                    ),
                    child: Icon(i, color: _iconCode == i.codePoint ? _color : null),
                  ),
                ),
            ],
          ),
          if (!_editingFolder) ...[
            const SizedBox(height: 20),
            Text(context.tr('folder'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            DropdownButtonFormField<int?>(
              value: _folderId,
              items: [
                DropdownMenuItem(
                    value: null, child: Text(context.tr('no_folder'))),
                for (final f in provider.folders)
                  DropdownMenuItem(value: f.id, child: Text(f.name)),
              ],
              onChanged: (v) => setState(() => _folderId = v),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: Text(context.tr('sound_notifications')),
              value: _sound,
              onChanged: (v) => setState(() => _sound = v),
            ),
            SwitchListTile(
              title: Text(context.tr('vibration_notifications')),
              value: _vibration,
              onChanged: (v) => setState(() => _vibration = v),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _save() async {
    final provider = context.read<ReminderProvider>();
    final name = _nameCtrl.text.trim().isEmpty ? 'Sin nombre' : _nameCtrl.text.trim();

    if (_editingFolder) {
      await provider.saveFolder(Folder(
        id: widget.folder?.id,
        name: name,
        colorValue: _color.value,
        iconCode: _iconCode,
      ));
    } else {
      await provider.saveList(TaskList(
        id: widget.list?.id,
        name: name,
        colorValue: _color.value,
        iconCode: _iconCode,
        folderId: _folderId,
        soundEnabled: _sound,
        vibrationEnabled: _vibration,
      ));
    }
    if (mounted) Navigator.pop(context);
  }
}
