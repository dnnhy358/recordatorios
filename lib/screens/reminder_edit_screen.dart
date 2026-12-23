import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/utils.dart';
import '../data/models/attachment.dart';
import '../data/models/enums.dart';
import '../data/models/location_reminder.dart';
import '../data/models/reminder.dart';
import '../data/models/repeat_rule.dart';
import '../data/models/subtask.dart';
import '../data/models/tag.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';
import '../services/location_service.dart';
import '../widgets/glass_date_picker.dart';
import '../widgets/glass_time_picker.dart';

/// Pantalla de creacion/edicion de un recordatorio con todos sus campos.
class ReminderEditScreen extends StatefulWidget {
  final Reminder? reminder;
  const ReminderEditScreen({super.key, this.reminder});

  @override
  State<ReminderEditScreen> createState() => _ReminderEditScreenState();
}

class _ReminderEditScreenState extends State<ReminderEditScreen> {
  late Reminder _r;
  bool get _isNew => widget.reminder == null;

  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _hasDue = false;

  @override
  void initState() {
    super.initState();
    _r = widget.reminder ??
        Reminder(title: '', sortOrder: DateTime.now().millisecondsSinceEpoch.toDouble());
    _titleCtrl.text = _r.title;
    _notesCtrl.text = _r.notes;
    _hasDue = _r.dueDate != null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _en => context.read<SettingsProvider>().settings.language == AppLanguage.en;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(_isNew ? context.tr('new_reminder') : context.tr('edit')),
        actions: [
          IconButton(
            icon: Icon(_r.isFlagged ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                color: _r.isFlagged ? Utils.priorityColor(Priority.high) : null),
            tooltip: _r.isFlagged
                ? (_en ? 'Remove flag' : 'Quitar bandera')
                : context.tr('flag'),
            onPressed: () => setState(() => _r = _r.copyWith(isFlagged: !_r.isFlagged)),
          ),
          if (!_isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: context.tr('delete'),
              onPressed: () => _confirmDelete(provider),
            ),
          IconButton(
            icon: const Icon(Icons.check_rounded),
            tooltip: context.tr('save'),
            onPressed: () => _save(provider),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            controller: _titleCtrl,
            textCapitalization: TextCapitalization.sentences,
            style: Theme.of(context).textTheme.titleLarge,
            decoration: InputDecoration(
              hintText: context.tr('title'),
              prefixIcon: const Icon(Icons.title_rounded),
            ),
            onChanged: (v) => _r = _r.copyWith(title: v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: context.tr('notes'),
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
            onChanged: (v) => _r = _r.copyWith(notes: v),
          ),
          const SizedBox(height: 16),
          _sectionTitle(context.tr('due_date')),
          _dueTile(),
          _timeTile(),
          const Divider(height: 28),
          _sectionTitle(context.tr('priority')),
          _prioritySegmented(),
          const Divider(height: 28),
          _sectionTitle(context.tr('list')),
          _listTile(provider),
          const Divider(height: 28),
          _subtasksSection(),
          const Divider(height: 28),
          _sectionTitle(context.tr('repeat')),
          _repeatTile(),
          const Divider(height: 28),
          _sectionTitle(context.tr('alerts')),
          _alertsSection(),
          const Divider(height: 28),
          _sectionTitle(context.tr('location')),
          _locationTile(),
          const Divider(height: 28),
          _sectionTitle(context.tr('tags')),
          _tagsSection(provider),
          const Divider(height: 28),
          _sectionTitle(context.tr('attachments')),
          _attachmentsSection(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
      );

  // ------------------------------ Fecha --------------------------------

  Widget _dueTile() => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_rounded),
        title: Text(_hasDue
            ? Utils.dueLabel(_r.dueDate, hasTime: _r.hasTime, en: _en)
            : context.tr('due_date')),
        trailing: _hasDue
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () => setState(() {
                  _hasDue = false;
                  _r = _r.copyWith(clearDueDate: true);
                }),
              )
            : null,
        onTap: () async {
          final now = DateTime.now();
          final picked = await showGlassDatePicker(
            context,
            initialDate: _r.dueDate ?? now,
            firstDate: DateTime(now.year - 1),
            lastDate: DateTime(now.year + 5),
          );
          if (picked != null) {
            final prev = _r.dueDate;
            setState(() {
              _hasDue = true;
              _r = _r.copyWith(
                dueDate: DateTime(picked.year, picked.month, picked.day,
                    prev?.hour ?? now.hour, prev?.minute ?? 0),
              );
            });
          }
        },
      );

  Widget _timeTile() => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.schedule_rounded),
        title: Text(_r.hasTime && _r.dueDate != null
            ? DateFormat.Hm().format(_r.dueDate!)
            : context.tr('time')),
        trailing: Switch(
          value: _r.hasTime,
          onChanged: !_hasDue
              ? null
              : (v) => setState(() => _r = _r.copyWith(hasTime: v)),
        ),
        onTap: !_hasDue
            ? null
            : () async {
                final picked = await showGlassTimePicker(
                  context,
                  initialTime: TimeOfDay.fromDateTime(_r.dueDate ?? DateTime.now()),
                );
                if (picked != null) {
                  final base = _r.dueDate ?? DateTime.now();
                  setState(() {
                    _r = _r.copyWith(
                      dueDate: DateTime(base.year, base.month, base.day,
                          picked.hour, picked.minute),
                      hasTime: true,
                    );
                  });
                }
              },
      );

  // ---------------------------- Prioridad ------------------------------

  Widget _prioritySegmented() => SegmentedButton<Priority>(
        segments: [
          ButtonSegment(
              value: Priority.low,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              label: Text(context.tr('priority_low'))),
          ButtonSegment(
              value: Priority.medium,
              icon: const Icon(Icons.drag_handle_rounded),
              label: Text(context.tr('priority_medium'))),
          ButtonSegment(
              value: Priority.high,
              icon: const Icon(Icons.keyboard_arrow_up_rounded),
              label: Text(context.tr('priority_high'))),
        ],
        selected: {_r.priority},
        onSelectionChanged: (s) => setState(() => _r = _r.copyWith(priority: s.first)),
      );

  // ------------------------------ Lista --------------------------------

  Widget _listTile(ReminderProvider provider) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.list_alt_rounded),
        title: Text(provider.listById(_r.listId)?.name ?? context.tr('lists')),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _pickList(provider),
      );

  void _pickList(ReminderProvider provider) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.inbox_rounded),
                title: Text(_en ? 'No list' : 'Sin lista'),
                onTap: () {
                  setState(() => _r = _r.copyWith(clearListId: true));
                  Navigator.pop(ctx);
                },
              ),
              for (final l in provider.lists)
                ListTile(
                  leading: Icon(l.icon, color: l.color),
                  title: Text(l.name),
                  onTap: () {
                    setState(() => _r = _r.copyWith(listId: l.id));
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------- Subtareas ------------------------------

  Widget _subtasksSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _sectionTitle(context.tr('subtasks')),
            const Spacer(),
            TextButton.icon(
              onPressed: _addSubtask,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(context.tr('add_subtask')),
            ),
          ],
        ),
        for (var i = 0; i < _r.subtasks.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Checkbox(
                  value: _r.subtasks[i].isDone,
                  onChanged: (v) => setState(() =>
                      _r.subtasks[i] = _r.subtasks[i].copyWith(isDone: v ?? false)),
                ),
                Expanded(
                  child: Text(
                    _r.subtasks[i].title,
                    style: _r.subtasks[i].isDone
                        ? TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: theme.disabledColor)
                        : null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _r.subtasks.removeAt(i)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _addSubtask() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('add_subtask')),
        content: TextField(controller: ctrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(context.tr('add'))),
        ],
      ),
    );
    if (text != null && text.trim().isNotEmpty) {
      setState(() => _r.subtasks.add(Subtask(title: text.trim())));
    }
  }

  // ---------------------------- Repeticion -----------------------------

  Widget _repeatTile() => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.repeat_rounded),
        title: Text(Utils.repeatLabel(_r.repeatRule, en: _en)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: _pickRepeat,
      );

  Future<void> _pickRepeat() async {
    final result = await showModalBottomSheet<RepeatRule>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _RepeatSheet(initial: _r.repeatRule, en: _en),
    );
    if (result != null) setState(() => _r = _r.copyWith(repeatRule: result));
  }

  // ------------------------------ Alertas ------------------------------

  Widget _alertsSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in _r.alerts)
          Chip(
            label: Text(a == 0 ? context.tr('at_time') : '$a ${context.tr('minutes_before')}'),
            onDeleted: () => setState(() => _r.alerts.remove(a)),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 18),
          label: Text(context.tr('add_alert')),
          onPressed: _addAlert,
        ),
      ],
    );
  }

  Future<void> _addAlert() async {
    const options = [0, 5, 10, 15, 30, 60, 120, 1440];
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in options)
              ListTile(
                title: Text(o == 0
                    ? context.tr('at_time')
                    : o < 60
                        ? '$o min'
                        : o < 1440
                            ? '${o ~/ 60} h'
                            : '1 ${_en ? 'day' : 'dia'}'),
                onTap: () => Navigator.pop(ctx, o),
              ),
          ],
        ),
      ),
    );
    if (picked != null && !_r.alerts.contains(picked)) {
      setState(() => _r.alerts.add(picked));
    }
  }

  // ----------------------------- Ubicacion -----------------------------

  Widget _locationTile() => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.place_rounded),
        title: Text(_r.location?.placeName ?? context.tr('pick_location')),
        subtitle: _r.location == null
            ? null
            : Text(_r.location!.trigger == LocationTrigger.arrive
                ? context.tr('on_arrive')
                : context.tr('on_leave')),
        trailing: _r.location != null
            ? IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () => setState(() => _r = _r.copyWith(clearLocation: true)),
              )
            : const Icon(Icons.chevron_right_rounded),
        onTap: _pickLocation,
      );

  Future<void> _pickLocation() async {
    final result = await showModalBottomSheet<LocationReminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _LocationSheet(en: _en, initial: _r.location),
    );
    if (result != null) setState(() => _r = _r.copyWith(location: result));
  }

  // ---------------------------- Etiquetas ------------------------------

  Widget _tagsSection(ReminderProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in provider.tags)
          FilterChip(
            label: Text(tag.name),
            selected: _r.tagIds.contains(tag.id),
            selectedColor: tag.color.withValues(alpha: 0.3),
            onSelected: (sel) => setState(() {
              if (sel) {
                _r.tagIds.add(tag.id!);
              } else {
                _r.tagIds.remove(tag.id);
              }
            }),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 18),
          label: Text(_en ? 'Tag' : 'Etiqueta'),
          onPressed: () => _createTag(provider),
        ),
      ],
    );
  }

  Future<void> _createTag(ReminderProvider provider) async {
    final ctrl = TextEditingController();
    var color = const Color(0xFF5856D6);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_en ? 'New tag' : 'Nueva etiqueta'),
        content: StatefulBuilder(
          builder: (ctx, setD) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: ctrl, autofocus: true),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in _tagColors)
                    GestureDetector(
                      onTap: () => setD(() => color = c),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: color == c
                              ? Border.all(width: 2.5, color: Colors.black54)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(context.tr('add'))),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      final tag = await provider.saveTag(Tag(name: name.trim(), colorValue: color.value));
      setState(() => _r.tagIds.add(tag.id!));
    }
  }

  static const _tagColors = [
    Color(0xFF5856D6), Color(0xFFFF3B30), Color(0xFF34C759),
    Color(0xFFFF9500), Color(0xFF007AFF), Color(0xFFFF2D55),
  ];

  // ---------------------------- Adjuntos -------------------------------

  Widget _attachmentsSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in _r.attachments)
          InputChip(
            avatar: Icon(a.type == AttachmentType.image
                ? Icons.image_rounded
                : Icons.link_rounded),
            label: Text(a.label.isEmpty ? a.value.split('/').last : a.label),
            onDeleted: () => setState(() => _r.attachments.remove(a)),
          ),
        ActionChip(
          avatar: const Icon(Icons.image_rounded, size: 18),
          label: Text(context.tr('add_image')),
          onPressed: _addImage,
        ),
        ActionChip(
          avatar: const Icon(Icons.link_rounded, size: 18),
          label: Text(context.tr('add_link')),
          onPressed: _addLink,
        ),
      ],
    );
  }

  Future<void> _addImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      setState(() => _r.attachments.add(Attachment(
            type: AttachmentType.image,
            value: file.path,
            label: file.name,
          )));
    }
  }

  Future<void> _addLink() async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('add_link')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(hintText: context.tr('link_url')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(context.tr('add'))),
        ],
      ),
    );
    if (url != null && url.trim().isNotEmpty) {
      var u = url.trim();
      if (!u.startsWith('http')) u = 'https://$u';
      setState(() => _r.attachments
          .add(Attachment(type: AttachmentType.link, value: u, label: u)));
    }
  }

  // ------------------------------ Guardar ------------------------------

  Future<void> _save(ReminderProvider provider) async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('title'))),
      );
      return;
    }
    _r = _r.copyWith(
      title: _titleCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      updatedAt: DateTime.now(),
    );
    await provider.saveReminder(_r);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(ReminderProvider provider) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('delete')),
        content: Text(_en ? 'Delete this reminder?' : '¿Eliminar este recordatorio?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.tr('delete'))),
        ],
      ),
    );
    if (ok == true) {
      await provider.deleteReminder(_r.id!);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

// ============================ Hoja de repeticion ============================

class _RepeatSheet extends StatefulWidget {
  final RepeatRule initial;
  final bool en;
  const _RepeatSheet({required this.initial, required this.en});

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late RepeatType _type = widget.initial.type;
  late int _interval = widget.initial.interval;
  late List<int> _weekdays = List.of(widget.initial.weekdays);
  late DateTime? _endDate = widget.initial.endDate;

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(en ? 'Repeat' : 'Repeticion',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            for (final t in RepeatType.values)
              RadioListTile<RepeatType>(
                value: t,
                groupValue: _type,
                onChanged: (v) => setState(() => _type = v!),
                title: Text(_label(t, en)),
              ),
            if (_type == RepeatType.customWeekdays)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (var d = 1; d <= 7; d++)
                      FilterChip(
                        label: Text(DateFormat.E(en ? 'en' : 'es')
                            .format(DateTime(2024, 1, d))),
                        selected: _weekdays.contains(d),
                        onSelected: (s) => setState(() =>
                            s ? _weekdays.add(d) : _weekdays.remove(d)),
                      ),
                  ],
                ),
              ),
            if (_type == RepeatType.everyXHours || _type == RepeatType.everyXDays)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(en ? 'Every' : 'Cada'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Slider(
                        value: _interval.toDouble(),
                        min: 1,
                        max: 30,
                        divisions: 29,
                        label: '$_interval',
                        onChanged: (v) => setState(() => _interval = v.round()),
                      ),
                    ),
                    Text('$_interval ${_type == RepeatType.everyXHours ? 'h' : (en ? 'd' : 'd')}'),
                  ],
                ),
              ),
            ListTile(
              leading: const Icon(Icons.event_busy_rounded),
              title: Text(en ? 'End date' : 'Fecha de fin'),
              subtitle: Text(_endDate == null
                  ? (en ? 'No end' : 'Sin fin')
                  : DateFormat.yMd(en ? 'en' : 'es').format(_endDate!)),
              trailing: _endDate == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () => setState(() => _endDate = null),
                    ),
              onTap: () async {
                final picked = await showGlassDatePicker(
                  context,
                  initialDate: _endDate ?? DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _endDate = picked);
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    RepeatRule(
                      type: _type,
                      interval: _interval,
                      weekdays: _weekdays,
                      endDate: _endDate,
                    ),
                  ),
                  child: Text(Localizations.of<AppLocalizations>(context, AppLocalizations)?.tr('save') ?? 'Guardar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _label(RepeatType t, bool en) {
    switch (t) {
      case RepeatType.none:
        return en ? 'Never' : 'No repetir';
      case RepeatType.daily:
        return en ? 'Daily' : 'Diariamente';
      case RepeatType.weekly:
        return en ? 'Weekly' : 'Semanalmente';
      case RepeatType.monthly:
        return en ? 'Monthly' : 'Mensualmente';
      case RepeatType.yearly:
        return en ? 'Yearly' : 'Anualmente';
      case RepeatType.customWeekdays:
        return en ? 'Custom days' : 'Dias personalizados';
      case RepeatType.everyXHours:
        return en ? 'Every X hours' : 'Cada X horas';
      case RepeatType.everyXDays:
        return en ? 'Every X days' : 'Cada X dias';
    }
  }
}

// ============================== Hoja de ubicacion ==============================

class _LocationSheet extends StatefulWidget {
  final bool en;
  final LocationReminder? initial;
  const _LocationSheet({required this.en, this.initial});

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  final _searchCtrl = TextEditingController();
  List<PlaceResult> _results = [];
  bool _loading = false;
  double _radius = 200;
  LocationTrigger _trigger = LocationTrigger.arrive;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _radius = widget.initial!.radius;
      _trigger = widget.initial!.trigger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            ListTile(
              title: Text(en ? 'Location reminder' : 'Recordatorio por ubicacion',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: en ? 'Search a place' : 'Buscar un lugar',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.my_location_rounded),
                    onPressed: _useCurrent,
                  ),
                ),
                onSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<LocationTrigger>(
              segments: [
                ButtonSegment(
                    value: LocationTrigger.arrive,
                    icon: const Icon(Icons.login_rounded),
                    label: Text(en ? 'Arrive' : 'Llegar')),
                ButtonSegment(
                    value: LocationTrigger.leave,
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(en ? 'Leave' : 'Salir')),
              ],
              selected: {_trigger},
              onSelectionChanged: (s) => setState(() => _trigger = s.first),
            ),
            Row(
              children: [
                const SizedBox(width: 16),
                Text('${_radius.round()} m'),
                Expanded(
                  child: Slider(
                    value: _radius,
                    min: 100,
                    max: 2000,
                    divisions: 19,
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                ),
              ],
            ),
            if (_loading) const LinearProgressIndicator(),
            Expanded(
              child: ListView(
                children: [
                  for (final r in _results)
                    ListTile(
                      leading: const Icon(Icons.place_rounded),
                      title: Text(r.name),
                      onTap: () => Navigator.pop(
                        context,
                        LocationReminder(
                          placeName: r.name,
                          latitude: r.latitude,
                          longitude: r.longitude,
                          radius: _radius,
                          trigger: _trigger,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _search() async {
    if (_searchCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final res = await LocationService.instance.searchPlaces(_searchCtrl.text.trim());
    setState(() {
      _results = res;
      _loading = false;
    });
  }

  Future<void> _useCurrent() async {
    setState(() => _loading = true);
    final pos = await LocationService.instance.currentPosition();
    if (pos == null) {
      setState(() => _loading = false);
      return;
    }
    final name = await LocationService.instance
        .describeLocation(pos.latitude, pos.longitude);
    setState(() => _loading = false);
    if (mounted) {
      Navigator.pop(
        context,
        LocationReminder(
          placeName: name,
          latitude: pos.latitude,
          longitude: pos.longitude,
          radius: _radius,
          trigger: _trigger,
        ),
      );
    }
  }
}
