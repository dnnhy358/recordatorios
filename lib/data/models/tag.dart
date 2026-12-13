import 'package:flutter/material.dart';

/// Etiqueta reutilizable.
class Tag {
  final int? id;
  String name;
  int colorValue;

  Tag({
    this.id,
    required this.name,
    this.colorValue = 0xFF34C759,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
      };

  factory Tag.fromMap(Map<String, dynamic> m) => Tag(
        id: m['id'] as int?,
        name: (m['name'] ?? '') as String,
        colorValue: (m['colorValue'] ?? 0xFF34C759) as int,
      );
}
