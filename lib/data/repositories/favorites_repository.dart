import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class FavoritesRepository {
  Future<List<String>> getFavorites() async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'favorites',
      columns: ['tool_id'],
      orderBy: 'created_at DESC',
    );

    return result
        .map((row) => row['tool_id'] as String)
        .toList();
  }

  Future<bool> isFavorite(String toolId) async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'favorites',
      where: 'tool_id = ?',
      whereArgs: [toolId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<void> addFavorite(String toolId) async {
    final db = await AppDatabase.database;

    await db.insert(
      'favorites',
      {
        'tool_id': toolId,
        'created_at':
            DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(String toolId) async {
    final db = await AppDatabase.database;

    await db.delete(
      'favorites',
      where: 'tool_id = ?',
      whereArgs: [toolId],
    );
  }

  Future<void> toggleFavorite(String toolId) async {
    if (await isFavorite(toolId)) {
      await removeFavorite(toolId);
    } else {
      await addFavorite(toolId);
    }
  }
}