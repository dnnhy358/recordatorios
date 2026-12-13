import 'dart:convert';
import 'attachment.dart';
import 'enums.dart';
import 'location_reminder.dart';
import 'repeat_rule.dart';
import 'subtask.dart';

/// Modelo principal: un recordatorio.
class Reminder {
  final int? id;
  String title;
  String notes;

  /// Fecha y hora de vencimiento (puede ser null si no tiene fecha).
  DateTime? dueDate;

  /// Indica si el recordatorio incluye una hora concreta.
  bool hasTime;

  Priority priority;
  bool isFlagged;
  bool isCompleted;
  DateTime? completedAt;

  /// Lista a la que pertenece (null = lista por defecto).
  int? listId;

  List<Subtask> subtasks;
  List<Attachment> attachments;

  /// Alertas anticipadas: minutos ANTES del vencimiento (0 = a la hora exacta).
  /// Se admiten varias por recordatorio.
  List<int> alerts;

  RepeatRule repeatRule;
  LocationReminder? location;

  /// Etiquetas asociadas (ids).
  List<int> tagIds;

  /// Orden personalizado (menor = mas arriba).
  double sortOrder;

  final DateTime createdAt;
  DateTime updatedAt;

  Reminder({
    this.id,
    required this.title,
    this.notes = '',
    this.dueDate,
    this.hasTime = true,
    this.priority = Priority.medium,
    this.isFlagged = false,
    this.isCompleted = false,
    this.completedAt,
    this.listId,
    List<Subtask>? subtasks,
    List<Attachment>? attachments,
    List<int>? alerts,
    this.repeatRule = const RepeatRule(),
    this.location,
    List<int>? tagIds,
    this.sortOrder = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : subtasks = subtasks ?? [],
        attachments = attachments ?? [],
        alerts = alerts ?? [0],
        tagIds = tagIds ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get subtaskDoneCount => subtasks.where((s) => s.isDone).length;

  double get subtaskProgress =>
      subtasks.isEmpty ? 0 : subtaskDoneCount / subtasks.length;

  bool get hasAttachments => attachments.isNotEmpty;

  /// Reconstruye los ids tras insertar (para subtareas nuevas no aplica).
  Reminder copyWith({
    int? id,
    String? title,
    String? notes,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? hasTime,
    Priority? priority,
    bool? isFlagged,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? listId,
    bool clearListId = false,
    List<Subtask>? subtasks,
    List<Attachment>? attachments,
    List<int>? alerts,
    RepeatRule? repeatRule,
    LocationReminder? location,
    bool clearLocation = false,
    List<int>? tagIds,
    double? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Reminder(
        id: id ?? this.id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        hasTime: hasTime ?? this.hasTime,
        priority: priority ?? this.priority,
        isFlagged: isFlagged ?? this.isFlagged,
        isCompleted: isCompleted ?? this.isCompleted,
        completedAt:
            clearCompletedAt ? null : (completedAt ?? this.completedAt),
        listId: clearListId ? null : (listId ?? this.listId),
        subtasks: subtasks ?? this.subtasks,
        attachments: attachments ?? this.attachments,
        alerts: alerts ?? this.alerts,
        repeatRule: repeatRule ?? this.repeatRule,
        location: clearLocation ? null : (location ?? this.location),
        tagIds: tagIds ?? this.tagIds,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'notes': notes,
        'dueDate': dueDate?.millisecondsSinceEpoch,
        'hasTime': hasTime ? 1 : 0,
        'priority': priority.index,
        'isFlagged': isFlagged ? 1 : 0,
        'isCompleted': isCompleted ? 1 : 0,
        'completedAt': completedAt?.millisecondsSinceEpoch,
        'listId': listId,
        'subtasks': jsonEncode(subtasks.map((e) => e.toMap()).toList()),
        'attachments':
            jsonEncode(attachments.map((e) => e.toMap()).toList()),
        'alerts': jsonEncode(alerts),
        'repeatRule': jsonEncode(repeatRule.toMap()),
        'location': location == null ? null : jsonEncode(location!.toMap()),
        'tagIds': jsonEncode(tagIds),
        'sortOrder': sortOrder,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  factory Reminder.fromMap(Map<String, dynamic> m) {
    List<T> decodeList<T>(dynamic raw, T Function(Map<String, dynamic>) f) {
      if (raw == null || raw == '') return <T>[];
      final list = jsonDecode(raw as String) as List;
      return list
          .map((e) => f(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    List<int> decodeInts(dynamic raw) {
      if (raw == null || raw == '') return [0];
      return (jsonDecode(raw as String) as List)
          .map((e) => (e as num).toInt())
          .toList();
    }

    return Reminder(
      id: m['id'] as int?,
      title: (m['title'] ?? '') as String,
      notes: (m['notes'] ?? '') as String,
      dueDate: m['dueDate'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(m['dueDate'] as int),
      hasTime: (m['hasTime'] ?? 1) == 1,
      priority: PriorityX.fromValue(m['priority'] as int?),
      isFlagged: (m['isFlagged'] ?? 0) == 1,
      isCompleted: (m['isCompleted'] ?? 0) == 1,
      completedAt: m['completedAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(m['completedAt'] as int),
      listId: m['listId'] as int?,
      subtasks: decodeList(m['subtasks'], Subtask.fromMap),
      attachments: decodeList(m['attachments'], Attachment.fromMap),
      alerts: decodeInts(m['alerts']),
      repeatRule: RepeatRule.fromMap(m['repeatRule'] == null
          ? null
          : Map<String, dynamic>.from(
              jsonDecode(m['repeatRule'] as String) as Map)),
      location: m['location'] == null
          ? null
          : LocationReminder.fromMap(Map<String, dynamic>.from(
              jsonDecode(m['location'] as String) as Map)),
      tagIds: (m['tagIds'] == null || m['tagIds'] == '')
          ? <int>[]
          : (jsonDecode(m['tagIds'] as String) as List)
              .map((e) => (e as num).toInt())
              .toList(),
      sortOrder: ((m['sortOrder'] ?? 0) as num).toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          (m['createdAt'] ?? DateTime.now().millisecondsSinceEpoch) as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
          (m['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch) as int),
    );
  }
}
