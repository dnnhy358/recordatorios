import '../data/models/enums.dart';

/// Resultado del analisis de lenguaje natural.
class NlpResult {
  final String title;
  final DateTime? dueDate;
  final bool hasTime;
  final Priority priority;

  NlpResult({
    required this.title,
    this.dueDate,
    this.hasTime = false,
    this.priority = Priority.medium,
  });
}

/// Analizador de lenguaje natural 100% en el dispositivo (sin red).
/// Reconoce fechas relativas, horas y prioridad en espanol e ingles.
class NlpService {
  NlpService._();
  static final NlpService instance = NlpService._();

  static final _weekdays = {
    'lunes': DateTime.monday, 'martes': DateTime.tuesday,
    'miercoles': DateTime.wednesday, 'miércoles': DateTime.wednesday,
    'jueves': DateTime.thursday, 'viernes': DateTime.friday,
    'sabado': DateTime.saturday, 'sábado': DateTime.saturday,
    'domingo': DateTime.sunday,
    'monday': DateTime.monday, 'tuesday': DateTime.tuesday,
    'wednesday': DateTime.wednesday, 'thursday': DateTime.thursday,
    'friday': DateTime.friday, 'saturday': DateTime.saturday,
    'sunday': DateTime.sunday,
  };

  NlpResult parse(String input) {
    final original = input.trim();
    var text = ' $original ';
    final now = DateTime.now();

    DateTime? date;
    bool hasTime = false;

    // --- Fechas relativas ---
    final lower = text.toLowerCase();
    if (RegExp(r'\bpasado ma[nñ]ana\b').hasMatch(lower)) {
      date = DateTime(now.year, now.month, now.day).add(const Duration(days: 2));
      text = _remove(text, RegExp(r'\bpasado ma[nñ]ana\b'));
    } else if (RegExp(r'\b(ma[nñ]ana|tomorrow)\b').hasMatch(lower)) {
      date = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
      text = _remove(text, RegExp(r'\b(ma[nñ]ana|tomorrow)\b'));
    } else if (RegExp(r'\b(hoy|today)\b').hasMatch(lower)) {
      date = DateTime(now.year, now.month, now.day);
      text = _remove(text, RegExp(r'\b(hoy|today)\b'));
    }

    // --- Dia de la semana ---
    if (date == null) {
      for (final entry in _weekdays.entries) {
        final re = RegExp('\\b(el |next |proximo |próximo )?${entry.key}\\b');
        if (re.hasMatch(lower)) {
          final target = entry.value;
          var diff = (target - now.weekday) % 7;
          if (diff <= 0) diff += 7;
          date = DateTime(now.year, now.month, now.day).add(Duration(days: diff));
          text = _remove(text, re);
          break;
        }
      }
    }

    // --- Hora: "a las 5", "5 pm", "17:30", "at 5pm" ---
    final timeRe = RegExp(
      r'\b(?:a las|at|las)?\s*(\d{1,2})(?::(\d{2}))?\s*(am|pm|a\.?m\.?|p\.?m\.?)?\b',
      caseSensitive: false,
    );
    final tm = timeRe.firstMatch(lower);
    if (tm != null) {
      final marker = tm.group(3);
      final candidate = tm.group(0) ?? '';
      final looksLikeTime = marker != null ||
          candidate.contains(':') ||
          RegExp(r'a las|at |las \d').hasMatch(candidate);
      if (looksLikeTime) {
        var hour = int.parse(tm.group(1)!);
        final minute = tm.group(2) != null ? int.parse(tm.group(2)!) : 0;
        if (marker != null && marker.startsWith('p') && hour < 12) hour += 12;
        if (marker != null && marker.startsWith('a') && hour == 12) hour = 0;
        if (hour <= 23) {
          final base = date ?? DateTime(now.year, now.month, now.day);
          date = DateTime(base.year, base.month, base.day, hour, minute);
          hasTime = true;
          text = _remove(text, RegExp(RegExp.escape(candidate.trim())));
        }
      }
    }

    // Si no se indico fecha pero hay hora, asumimos hoy/mañana segun la hora.
    if (date != null && !hasTime && _isOnlyDate(date)) {
      // sin hora -> todo el dia
    }
    if (hasTime && date != null && date.isBefore(now)) {
      date = date.add(const Duration(days: 1));
    }

    // --- Prioridad ---
    var priority = Priority.medium;
    if (RegExp(r'\b(urgente|important|importante|prioridad alta|alta)\b')
        .hasMatch(lower)) {
      priority = Priority.high;
      text = _remove(text, RegExp(r'\b(urgente|important|importante|prioridad alta)\b'));
    } else if (RegExp(r'\b(prioridad baja|baja)\b').hasMatch(lower)) {
      priority = Priority.low;
      text = _remove(text, RegExp(r'\b(prioridad baja|baja)\b'));
    }

    final title = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return NlpResult(
      title: title.isEmpty ? original : title,
      dueDate: date,
      hasTime: hasTime,
      priority: priority,
    );
  }

  bool _isOnlyDate(DateTime d) => d.hour == 0 && d.minute == 0 && d.second == 0;

  String _remove(String text, RegExp re) =>
      text.replaceFirst(re, ' ').replaceAll(RegExp(r'\s+'), ' ');
}
