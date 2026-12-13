import 'enums.dart';

/// Regla de repeticion de un recordatorio.
class RepeatRule {
  final RepeatType type;

  /// Intervalo para everyXHours / everyXDays. Por defecto 1.
  final int interval;

  /// Dias de la semana personalizados (1 = lunes ... 7 = domingo).
  final List<int> weekdays;

  /// Fin de la repeticion (opcional).
  final DateTime? endDate;

  const RepeatRule({
    this.type = RepeatType.none,
    this.interval = 1,
    this.weekdays = const [],
    this.endDate,
  });

  bool get isRepeating => type != RepeatType.none;

  Map<String, dynamic> toMap() => {
        'type': type.index,
        'interval': interval,
        'weekdays': weekdays,
        'endDate': endDate?.millisecondsSinceEpoch,
      };

  factory RepeatRule.fromMap(Map<String, dynamic>? m) {
    if (m == null) return const RepeatRule();
    return RepeatRule(
      type: RepeatTypeX.fromValue(m['type'] as int?),
      interval: (m['interval'] ?? 1) as int,
      weekdays: ((m['weekdays'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      endDate: m['endDate'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(m['endDate'] as int),
    );
  }

  RepeatRule copyWith({
    RepeatType? type,
    int? interval,
    List<int>? weekdays,
    DateTime? endDate,
    bool clearEnd = false,
  }) =>
      RepeatRule(
        type: type ?? this.type,
        interval: interval ?? this.interval,
        weekdays: weekdays ?? this.weekdays,
        endDate: clearEnd ? null : (endDate ?? this.endDate),
      );
}
