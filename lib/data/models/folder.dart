import 'package:flutter/material.dart';

/// Carpeta para agrupar listas.
class Folder {
  final int? id;
  String name;
  int colorValue;
  int iconCode;
  double sortOrder;

  Folder({
    this.id,
    required this.name,
    this.colorValue = 0xFF8E8E93,
    this.iconCode = 0xe2c8, // Icons.folder
    this.sortOrder = 0,
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconCode': iconCode,
        'sortOrder': sortOrder,
      };

  factory Folder.fromMap(Map<String, dynamic> m) => Folder(
        id: m['id'] as int?,
        name: (m['name'] ?? '') as String,
        colorValue: (m['colorValue'] ?? 0xFF8E8E93) as int,
        iconCode: (m['iconCode'] ?? 0xe2c8) as int,
        sortOrder: ((m['sortOrder'] ?? 0) as num).toDouble(),
      );
}
