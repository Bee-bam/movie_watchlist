import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/watchlist_item.dart';

class WatchlistRepository {
  Future<Database> get _db async {
    return AppDatabase.open();
  }

  Future<void> addToWatchlist({
    required int userId,
    required int mediaId,
    required String mediaType,
    required String title,
    String? posterPath,
    double? rating,
    String? year,
  }) async {
    final db = await _db;

    await db.insert('watchlist', {
      'user_id': userId,
      'media_id': mediaId,
      'media_type': mediaType,
      'title': title,
      'poster_path': posterPath,
      'rating' : rating,
      'year' : year,
      'is_watched': 0,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<WatchlistItem>> getWatchlist(int userId) async {
    final db = await _db;

    final result = await db.query(
      'watchlist',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result.map((map) => WatchlistItem.fromMap(map)).toList();
  }

  Future<void> removeFromWatchlist(int id) async {
    final db = await _db;

    await db.delete('watchlist', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleWatched({required int id, required bool isWatched}) async {
    final db = await _db;

    await db.update(
      'watchlist',
      {'is_watched': isWatched ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> isInWatchlist({
    required int userId,
    required int mediaId,
    required String mediaType,
  }) async {
    final db = await _db;

    final result = await db.query(
      'watchlist',
      columns: ['id'],
      where: '''
        user_id = ?
        AND media_id = ?
        AND media_type = ?
      ''',
      whereArgs: [userId, mediaId, mediaType],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
