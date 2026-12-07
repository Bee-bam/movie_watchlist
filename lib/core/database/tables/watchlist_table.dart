class WatchlistTable {
  static const String tableName = 'watchlist';

  static const String createTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      media_id INTEGER NOT NULL,
      media_type TEXT NOT NULL,
      title TEXT NOT NULL,
      poster_path TEXT,
      rating REAL,
      year TEXT,
      is_watched INTEGER NOT NULL DEFAULT 0,

      FOREIGN KEY (user_id)
      REFERENCES users(id)
      ON DELETE CASCADE
    )
  ''';
}
