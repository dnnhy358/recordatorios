import 'package:flutter/material.dart';

/// Una lista con nombre, color e icono propios.
class TaskList {
  final int? id;
  String name;
  int colorValue;
  int iconCode;

  /// Carpeta a la que pertenece (opcional).
  int? folderId;

  bool soundEnabled;
  bool vibrationEnabled;
  double sortOrder;

  TaskList({
    this.id,
    required this.name,
    this.colorValue = 0xFF007AFF,
    this.iconCode = 0xe1bd, // Icons.list_alt
    this.folderId,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.sortOrder = 0,
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconCode': iconCode,
        'folderId': folderId,
        'soundEnabled': soundEnabled ? 1 : 0,
        'vibrationEnabled': vibrationEnabled ? 1 : 0,
        'sortOrder': sortOrder,
      };

  factory TaskList.fromMap(Map<String, dynamic> m) => TaskList(
        id: m['id'] as int?,
        name: (m['name'] ?? '') as String,
        colorValue: (m['colorValue'] ?? 0xFF007AFF) as int,
        iconCode: (m['iconCode'] ?? 0xe1bd) as int,
        folderId: m['folderId'] as int?,
        soundEnabled: (m['soundEnabled'] ?? 1) == 1,
        vibrationEnabled: (m['vibrationEnabled'] ?? 1) == 1,
        sortOrder: ((m['sortOrder'] ?? 0) as num).toDouble(),
      );

  TaskList copyWith({
    int? id,
    String? name,
    int? colorValue,
    int? iconCode,
    int? folderId,
    bool clearFolder = false,
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? sortOrder,
  }) =>
      TaskList(
        id: id ?? this.id,
        name: name ?? this.name,
        colorValue: colorValue ?? this.colorValue,
        iconCode: iconCode ?? this.iconCode,
        folderId: clearFolder ? null : (folderId ?? this.folderId),
        soundEnabled: soundEnabled ?? this.soundEnabled,
        vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
        sortOrder: sortOrder ?? this.sortOrder,
      );
}
