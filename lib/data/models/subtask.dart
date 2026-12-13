import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Una subtarea dentro de un recordatorio.
class Subtask {
  final String id;
  final String title;
  bool isDone;

  Subtask({
    String? id,
    required this.title,
    this.isDone = false,
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone ? 1 : 0,
      };

  factory Subtask.fromMap(Map<String, dynamic> m) => Subtask(
        id: m['id'] as String?,
        title: (m['title'] ?? '') as String,
        isDone: (m['isDone'] ?? 0) == 1,
      );

  Subtask copyWith({String? title, bool? isDone}) => Subtask(
        id: id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
      );
}
