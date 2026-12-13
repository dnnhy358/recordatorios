import 'package:flutter/material.dart';

import '../core/utils.dart';
import '../data/database/app_database.dart';
import '../data/models/enums.dart';
import '../data/models/folder.dart';
import '../data/models/reminder.dart';
import '../data/models/tag.dart';
import '../data/models/task_list.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';
import '../services/widget_service.dart';
import 'settings_provider.dart';

/// Opciones de ordenado de los recordatorios.
enum SortOption { manual, dueDate, priority, title, created }

/// Provider central: CRUD de recordatorios, listas, carpetas y etiquetas,
/// clasificacion por secciones, busqueda, filtros y orden.
class ReminderProvider extends ChangeNotifier {
  final _db = AppDatabase.instance;

  List<Reminder> _reminders = [];
  List<TaskList> _lists = [];
  List<Folder> _folders = [];
  List<Tag> _tags = [];

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  List<TaskList> get lists => List.unmodifiable(_lists);
  List<Folder> get folders => List.unmodifiable(_folders);
  List<Tag> get tags => List.unmodifiable(_tags);

  bool _loading = true;
  bool get loading => _loading;

  // Filtros activos
  SortOption sortOption = SortOption.manual;
  Set<Priority> priorityFilter = {};
  Set<int> tagFilter = {};
  int? listFilter;
  DateTime? dateFilterFrom;
  DateTime? dateFilterTo;
  String query = '';

  SettingsProvider? _settingsRef;

  /// Se llama una vez desde `main` para permitir leer ajustes globales.
  void attachSettings(SettingsProvider sp) => _settingsRef = sp;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    await _db.database;
    _reminders = await _db.getAllReminders();
    _lists = await _db.getLists();
    _folders = await _db.getFolders();
    _tags = await _db.getTags();
    _loading = false;
    notifyListeners();
    await _rescheduleAll();
    _syncLocation();
  }

  // --------------------------- Clasificacion ---------------------------

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  List<Reminder> get todayReminders {
    final out = _reminders
        .where((r) =>
            !r.isCompleted &&
            r.dueDate != null &&
            (r.dueDate!.isBefore(DateTime.now()) || _isToday(r.dueDate!)))
        .toList();
    return _sorted(out);
  }

  List<Reminder> get scheduledReminders {
    final out = _reminders
        .where((r) => !r.isCompleted && r.dueDate != null && !_isToday(r.dueDate!))
        .toList();
    return _sorted(out);
  }

  List<Reminder> get allPending =>
      _sorted(_reminders.where((r) => !r.isCompleted).toList());

  List<Reminder> get flaggedReminders =>
      _sorted(_reminders.where((r) => r.isFlagged && !r.isCompleted).toList());

  List<Reminder> get completedReminders {
    final out = _reminders.where((r) => r.isCompleted).toList()
      ..sort((a, b) => (b.completedAt ?? b.updatedAt)
          .compareTo(a.completedAt ?? a.updatedAt));
    return out;
  }

  int countOf(HomeSection section) {
    switch (section) {
      case HomeSection.today:
        return todayReminders.length;
      case HomeSection.scheduled:
        return scheduledReminders.length;
      case HomeSection.all:
        return allPending.length;
      case HomeSection.flagged:
        return flaggedReminders.length;
      case HomeSection.completed:
        return completedReminders.length;
    }
  }

  List<Reminder> remindersForSection(HomeSection section) {
    switch (section) {
      case HomeSection.today:
        return todayReminders;
      case HomeSection.scheduled:
        return scheduledReminders;
      case HomeSection.all:
        return allPending;
      case HomeSection.flagged:
        return flaggedReminders;
      case HomeSection.completed:
        return completedReminders;
    }
  }

  List<Reminder> remindersForList(int listId) =>
      _sorted(_reminders.where((r) => r.listId == listId).toList());

  int countForList(int listId) =>
      _reminders.where((r) => r.listId == listId && !r.isCompleted).length;

  List<Reminder> forDay(DateTime day) =>
      _sorted(_reminders.where((r) => r.dueDate != null && _sameDay(r.dueDate!, day)).toList());

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Busqueda + filtros (prioridad, etiqueta, fecha, lista).
  List<Reminder> searchAndFilter() {
    Iterable<Reminder> base = _reminders;
    if (query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      base = base.where((r) =>
          r.title.toLowerCase().contains(q) ||
          r.notes.toLowerCase().contains(q) ||
          r.subtasks.any((s) => s.title.toLowerCase().contains(q)));
    }
    if (priorityFilter.isNotEmpty) {
      base = base.where((r) => priorityFilter.contains(r.priority));
    }
    if (tagFilter.isNotEmpty) {
      base = base.where((r) => r.tagIds.any(tagFilter.contains));
    }
    if (listFilter != null) {
      base = base.where((r) => r.listId == listFilter);
    }
    if (dateFilterFrom != null) {
      base = base.where((r) =>
          r.dueDate != null && !r.dueDate!.isBefore(dateFilterFrom!));
    }
    if (dateFilterTo != null) {
      base = base.where((r) => r.dueDate != null && !r.dueDate!.isAfter(dateFilterTo!));
    }
    return _sorted(base.toList());
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setSort(SortOption s) {
    sortOption = s;
    notifyListeners();
  }

  void clearFilters() {
    priorityFilter = {};
    tagFilter = {};
    listFilter = null;
    dateFilterFrom = null;
    dateFilterTo = null;
    notifyListeners();
  }

  List<Reminder> _sorted(List<Reminder> input) {
    switch (sortOption) {
      case SortOption.manual:
        input.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        break;
      case SortOption.dueDate:
        input.sort((a, b) {
          final ad = a.dueDate ?? DateTime(2100);
          final bd = b.dueDate ?? DateTime(2100);
          return ad.compareTo(bd);
        });
        break;
      case SortOption.priority:
        input.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case SortOption.title:
        input.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case SortOption.created:
        input.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return input;
  }

  // ------------------------------ CRUD ---------------------------------

  Future<Reminder> saveReminder(Reminder reminder) async {
    Reminder saved;
    if (reminder.id == null) {
      final id = await _db.insertReminder(reminder);
      saved = reminder.copyWith(id: id);
      _reminders.add(saved);
    } else {
      final updated = reminder.copyWith(updatedAt: DateTime.now());
      await _db.updateReminder(updated);
      final idx = _reminders.indexWhere((r) => r.id == reminder.id);
      if (idx >= 0) {
        _reminders[idx] = updated;
      } else {
        _reminders.add(updated);
      }
      saved = updated;
    }
    notifyListeners();
    await _schedule(saved);
    await _refreshWidget();
    return saved;
  }

  Future<void> deleteReminder(int id) async {
    await _db.deleteReminder(id);
    _reminders.removeWhere((r) => r.id == id);
    await NotificationService.instance.cancelReminder(id);
    notifyListeners();
    await _refreshWidget();
  }

  Future<void> completeReminder(int id, {bool completed = true}) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    final r = _reminders[idx].copyWith(
      isCompleted: completed,
      completedAt: completed ? DateTime.now() : null,
      clearCompletedAt: !completed,
    );
    _reminders[idx] = r;
    await _db.updateReminder(r);
    if (completed) {
      await NotificationService.instance.cancelReminder(id);
    } else {
      await _schedule(r);
    }
    notifyListeners();
    await _refreshWidget();
  }

  Future<void> toggleFlag(int id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    final r = _reminders[idx].copyWith(isFlagged: !_reminders[idx].isFlagged);
    _reminders[idx] = r;
    await _db.updateReminder(r);
    notifyListeners();
  }

  Future<void> moveToList(int id, int? listId) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx < 0) return;
    final r = _reminders[idx].copyWith(
      listId: listId,
      clearListId: listId == null,
    );
    _reminders[idx] = r;
    await _db.updateReminder(r);
    await _schedule(r);
    notifyListeners();
    await _refreshWidget();
  }

  /// Reordena (mantener pulsado y arrastrar).
  Future<void> reorderWithinSection(HomeSection section, int oldIndex, int newIndex) async {
    final list = remindersForSection(section);
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    for (var i = 0; i < list.length; i++) {
      final id = list[i].id;
      final idx = _reminders.indexWhere((r) => r.id == id);
      if (idx >= 0) {
        _reminders[idx] = _reminders[idx].copyWith(sortOrder: i.toDouble());
      }
    }
    sortOption = SortOption.manual;
    notifyListeners();
    await _db.updateReminderOrders(list);
  }

  // --------------------------- Sub-entidades ---------------------------

  Future<void> saveList(TaskList list) async {
    if (list.id == null) {
      final id = await _db.insertList(list);
      _lists.add(list.copyWith(id: id));
    } else {
      await _db.updateList(list);
      final idx = _lists.indexWhere((l) => l.id == list.id);
      if (idx >= 0) _lists[idx] = list;
    }
    _lists.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    notifyListeners();
    final saved = _lists.firstWhere((l) => l.name == list.name || l.id == list.id);
    await NotificationService.instance.ensureListChannel(saved);
  }

  Future<void> deleteList(int id) async {
    await _db.deleteList(id);
    _lists.removeWhere((l) => l.id == id);
    for (var i = 0; i < _reminders.length; i++) {
      if (_reminders[i].listId == id) {
        _reminders[i] = _reminders[i].copyWith(clearListId: true);
        await _db.updateReminder(_reminders[i]);
      }
    }
    notifyListeners();
  }

  Future<void> saveFolder(Folder folder) async {
    if (folder.id == null) {
      final id = await _db.insertFolder(folder);
      _folders.add(Folder(
        id: id,
        name: folder.name,
        colorValue: folder.colorValue,
        iconCode: folder.iconCode,
        sortOrder: folder.sortOrder,
      ));
    } else {
      await _db.updateFolder(folder);
      final idx = _folders.indexWhere((f) => f.id == folder.id);
      if (idx >= 0) _folders[idx] = folder;
    }
    _folders.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    notifyListeners();
  }

  Future<void> deleteFolder(int id) async {
    await _db.deleteFolder(id);
    _folders.removeWhere((f) => f.id == id);
    for (var i = 0; i < _lists.length; i++) {
      if (_lists[i].folderId == id) {
        _lists[i] = _lists[i].copyWith(clearFolder: true);
        await _db.updateList(_lists[i]);
      }
    }
    notifyListeners();
  }

  Future<Tag> saveTag(Tag tag) async {
    if (tag.id == null) {
      final id = await _db.insertTag(tag);
      final saved = Tag(id: id, name: tag.name, colorValue: tag.colorValue);
      _tags.add(saved);
      _tags.sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
      return saved;
    } else {
      await _db.updateTag(tag);
      final idx = _tags.indexWhere((t) => t.id == tag.id);
      if (idx >= 0) _tags[idx] = tag;
      notifyListeners();
      return tag;
    }
  }

  Future<void> deleteTag(int id) async {
    await _db.deleteTag(id);
    _tags.removeWhere((t) => t.id == id);
    for (var i = 0; i < _reminders.length; i++) {
      if (_reminders[i].tagIds.contains(id)) {
        _reminders[i] = _reminders[i]
            .copyWith(tagIds: _reminders[i].tagIds.where((t) => t != id).toList());
        await _db.updateReminder(_reminders[i]);
      }
    }
    notifyListeners();
  }

  TaskList? listById(int? id) =>
      id == null ? null : _lists.firstOrNullWhere((l) => l.id == id);

  Tag? tagById(int id) => _tags.firstOrNullWhere((t) => t.id == id);

  ProductivityStats get stats => StatsService.instance.compute(_reminders);

  // ------------------------------ Internos -----------------------------

  Future<void> _schedule(Reminder r) async {
    final list = listById(r.listId);
    await NotificationService.instance.scheduleReminder(r, list: list);
  }

  Future<void> _rescheduleAll() async {
    for (final l in _lists) {
      await NotificationService.instance.ensureListChannel(l);
    }
    for (final r in _reminders.where((e) => !e.isCompleted)) {
      await _schedule(r);
    }
  }

  Future<void> rescheduleAll() => _rescheduleAll();

  void _syncLocation() {
    LocationService.instance.startMonitoring(_reminders, _lists);
  }

  Future<void> _refreshWidget() async {
    final sp = _settingsRef;
    if (sp == null) return;
    await WidgetService.instance
        .update(reminders: _reminders, settings: sp.settings);
  }

  /// Vuelve a leer de la base de datos (usado por backup/restauracion).
  Future<void> reload() async {
    _reminders = await _db.getAllReminders();
    _lists = await _db.getLists();
    _folders = await _db.getFolders();
    _tags = await _db.getTags();
    notifyListeners();
    await _rescheduleAll();
    _syncLocation();
  }

  /// Notifica a los suscriptores (usado por el widget).
  void refresh() {
    notifyListeners();
  }
}
