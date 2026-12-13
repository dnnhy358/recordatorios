import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/folder.dart';
import '../models/reminder.dart';
import '../models/tag.dart';
import '../models/task_list.dart';

/// Acceso a la base de datos SQLite local (100% offline).
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'recordatorios.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        iconCode INTEGER NOT NULL,
        sortOrder REAL NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        iconCode INTEGER NOT NULL,
        folderId INTEGER,
        soundEnabled INTEGER NOT NULL DEFAULT 1,
        vibrationEnabled INTEGER NOT NULL DEFAULT 1,
        sortOrder REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (folderId) REFERENCES folders (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        colorValue INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        dueDate INTEGER,
        hasTime INTEGER NOT NULL DEFAULT 1,
        priority INTEGER NOT NULL DEFAULT 1,
        isFlagged INTEGER NOT NULL DEFAULT 0,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        completedAt INTEGER,
        listId INTEGER,
        subtasks TEXT NOT NULL DEFAULT '[]',
        attachments TEXT NOT NULL DEFAULT '[]',
        alerts TEXT NOT NULL DEFAULT '[0]',
        repeatRule TEXT NOT NULL DEFAULT '{}',
        location TEXT,
        tagIds TEXT NOT NULL DEFAULT '[]',
        sortOrder REAL NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL,
        FOREIGN KEY (listId) REFERENCES lists (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_reminders_due ON reminders (dueDate)');
    await db.execute(
        'CREATE INDEX idx_reminders_completed ON reminders (isCompleted)');

    // Datos iniciales: una lista por defecto y etiquetas de ejemplo.
    await db.insert('lists', {
      'name': 'Recordatorios',
      'colorValue': 0xFF007AFF,
      'iconCode': 0xe1bd,
      'soundEnabled': 1,
      'vibrationEnabled': 1,
      'sortOrder': 0,
    });
    await db.insert('lists', {
      'name': 'Trabajo',
      'colorValue': 0xFFFF9500,
      'iconCode': 0xe0af, // work
      'soundEnabled': 1,
      'vibrationEnabled': 1,
      'sortOrder': 1,
    });
    await db.insert('lists', {
      'name': 'Personal',
      'colorValue': 0xFF34C759,
      'iconCode': 0xe491, // person
      'soundEnabled': 1,
      'vibrationEnabled': 1,
      'sortOrder': 2,
    });
    await db.insert('tags', {'name': 'Urgente', 'colorValue': 0xFFFF3B30});
    await db.insert('tags', {'name': 'Casa', 'colorValue': 0xFF5856D6});
  }

  // ----------------------------- REMINDERS -----------------------------

  Future<List<Reminder>> getAllReminders() async {
    final db = await database;
    final rows = await db.query('reminders', orderBy: 'sortOrder ASC, dueDate ASC');
    return rows.map((e) => Reminder.fromMap(e)).toList();
  }

  Future<int> insertReminder(Reminder r) async {
    final db = await database;
    final map = r.toMap()..remove('id');
    return db.insert('reminders', map);
  }

  Future<void> updateReminder(Reminder r) async {
    if (r.id == null) return;
    final db = await database;
    final map = r.toMap()..remove('id');
    await db.update('reminders', map, where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteReminder(int id) async {
    final db = await database;
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateReminderOrders(List<Reminder> ordered) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < ordered.length; i++) {
      if (ordered[i].id == null) continue;
      batch.update('reminders', {'sortOrder': i.toDouble()},
          where: 'id = ?', whereArgs: [ordered[i].id]);
    }
    await batch.commit(noResult: true);
  }

  // ------------------------------ LISTS --------------------------------

  Future<List<TaskList>> getLists() async {
    final db = await database;
    final rows = await db.query('lists', orderBy: 'sortOrder ASC, id ASC');
    return rows.map((e) => TaskList.fromMap(e)).toList();
  }

  Future<int> insertList(TaskList l) async {
    final db = await database;
    return db.insert('lists', l.toMap()..remove('id'));
  }

  Future<void> updateList(TaskList l) async {
    if (l.id == null) return;
    final db = await database;
    await db.update('lists', l.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [l.id]);
  }

  Future<void> deleteList(int id) async {
    final db = await database;
    await db.delete('lists', where: 'id = ?', whereArgs: [id]);
  }

  // ----------------------------- FOLDERS -------------------------------

  Future<List<Folder>> getFolders() async {
    final db = await database;
    final rows = await db.query('folders', orderBy: 'sortOrder ASC, id ASC');
    return rows.map((e) => Folder.fromMap(e)).toList();
  }

  Future<int> insertFolder(Folder f) async {
    final db = await database;
    return db.insert('folders', f.toMap()..remove('id'));
  }

  Future<void> updateFolder(Folder f) async {
    if (f.id == null) return;
    final db = await database;
    await db.update('folders', f.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [f.id]);
  }

  Future<void> deleteFolder(int id) async {
    final db = await database;
    await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------ TAGS ---------------------------------

  Future<List<Tag>> getTags() async {
    final db = await database;
    final rows = await db.query('tags', orderBy: 'name ASC');
    return rows.map((e) => Tag.fromMap(e)).toList();
  }

  Future<int> insertTag(Tag t) async {
    final db = await database;
    return db.insert('tags', t.toMap()..remove('id'));
  }

  Future<void> updateTag(Tag t) async {
    if (t.id == null) return;
    final db = await database;
    await db.update('tags', t.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> deleteTag(int id) async {
    final db = await database;
    await db.delete('tags', where: 'id = ?', whereArgs: [id]);
  }

  // --------------------------- BACKUP / WIPE ---------------------------

  Future<void> wipeAll() async {
    final db = await database;
    await db.delete('reminders');
    await db.delete('lists');
    await db.delete('folders');
    await db.delete('tags');
  }

  Future<void> restoreRaw({
    required List<Map<String, dynamic>> reminders,
    required List<Map<String, dynamic>> lists,
    required List<Map<String, dynamic>> folders,
    required List<Map<String, dynamic>> tags,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('reminders');
      await txn.delete('lists');
      await txn.delete('folders');
      await txn.delete('tags');
      for (final f in folders) {
        await txn.insert('folders', f);
      }
      for (final l in lists) {
        await txn.insert('lists', l);
      }
      for (final t in tags) {
        await txn.insert('tags', t);
      }
      for (final r in reminders) {
        await txn.insert('reminders', r);
      }
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
