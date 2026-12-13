import 'package:uuid/uuid.dart';
import 'enums.dart';

const _uuid = Uuid();

/// Adjunto de un recordatorio: una imagen (ruta local) o un enlace (URL).
class Attachment {
  final String id;
  final AttachmentType type;

  /// Ruta local del archivo (imagen) o URL (enlace).
  final String value;

  /// Nombre legible / etiqueta.
  final String label;

  Attachment({
    String? id,
    required this.type,
    required this.value,
    this.label = '',
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.index,
        'value': value,
        'label': label,
      };

  factory Attachment.fromMap(Map<String, dynamic> m) => Attachment(
        id: m['id'] as String?,
        type: AttachmentType.values[(m['type'] ?? 0) as int],
        value: (m['value'] ?? '') as String,
        label: (m['label'] ?? '') as String,
      );

  Attachment copyWith({String? value, String? label}) => Attachment(
        id: id,
        type: type,
        value: value ?? this.value,
        label: label ?? this.label,
      );
}
