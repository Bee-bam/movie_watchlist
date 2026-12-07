class SessionTable {
  static const String tableName = 'sessions';

  static const String createTable =
      '''
    CREATE TABLE $tableName (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      user_id INTEGER NOT NULL UNIQUE,
      FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
    )
  ''';
}
