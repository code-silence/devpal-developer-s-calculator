import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/snippet_model.dart';

class SnippetDatabase {
  static final SnippetDatabase instance = SnippetDatabase._internal();

  static Database? _database;

  SnippetDatabase._internal();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();

    final path = join(
      databasesPath,
      'dev_pal_snippets.db',
    );

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE snippets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            code TEXT NOT NULL,
            language TEXT NOT NULL,
            tags TEXT NOT NULL DEFAULT '',
            is_favorite INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertSnippet(SnippetModel snippet) async {
    final db = await database;

    return db.insert(
      'snippets',
      snippet.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SnippetModel>> getSnippets() async {
    final db = await database;

    final maps = await db.query(
      'snippets',
      orderBy: 'updated_at DESC',
    );

    return maps
        .map(SnippetModel.fromMap)
        .toList();
  }

  Future<SnippetModel?> getSnippet(int id) async {
    final db = await database;

    final maps = await db.query(
      'snippets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }

    return SnippetModel.fromMap(maps.first);
  }

  Future<int> updateSnippet(SnippetModel snippet) async {
    if (snippet.id == null) {
      throw ArgumentError(
        'Cannot update a snippet without an id.',
      );
    }

    final db = await database;

    return db.update(
      'snippets',
      snippet.toMap(),
      where: 'id = ?',
      whereArgs: [snippet.id],
    );
  }

  Future<int> deleteSnippet(int id) async {
    final db = await database;

    return db.delete(
      'snippets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleFavorite(
    int id,
    bool isFavorite,
  ) async {
    final db = await database;

    return db.update(
      'snippets',
      {
        'is_favorite': isFavorite ? 1 : 0,
        'updated_at':
            DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;

    await db.close();

    _database = null;
  }
}
