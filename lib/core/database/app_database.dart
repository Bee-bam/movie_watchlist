import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'tables/user_table.dart';
import 'tables/watchlist_table.dart';
import 'tables/session_table.dart';

class AppDatabase {
  static const String databaseName = 'movie_watchlist.db';
  static const int databaseVersion = 4;

  static Database? _database;

  static Future<Database> open() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    final dbPath = join(await getDatabasesPath(), databaseName);

    _database = await openDatabase(
      dbPath,
      version: databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(UserTable.createTable);
        await db.execute(WatchlistTable.createTable);
        await db.execute(SessionTable.createTable);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(SessionTable.createTable);
        }
        if (oldVersion < 3) {
          await db.execute(WatchlistTable.createTable);
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE watchlist ADD COLUMN rating REAL',
          );
          await db.execute(
            'ALTER TABLE watchlist ADD COLUMN year TEXT',
          );
        }
      },
    );

    final tables = await _database!.rawQuery('''
      SELECT name FROM sqlite_master WHERE type = 'table'
    ''');
    debugPrint('DATABASE TABLES: $tables');

    return _database!;
  }
}
