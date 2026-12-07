import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/app_user.dart';
import 'password_hasher.dart';

import 'package:flutter/foundation.dart';

class AuthLocalRepository {
  final PasswordHasher _passwordHasher;

  AuthLocalRepository({PasswordHasher? passwordHasher})
    : _passwordHasher = passwordHasher ?? PasswordHasher();

  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final db = await AppDatabase.open();

    final cleanUsername = username.trim();
    final cleanEmail = email.trim().toLowerCase();

    final existingUser = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (existingUser.isNotEmpty) {
      throw Exception('Email already exists');
    }

    final passwordHash = _passwordHasher.hashPassword(password);

    debugPrint('REGISTER HASH LENGTH: ${passwordHash.length}');
    debugPrint('REGISTER HASH EMPTY: ${passwordHash.isEmpty}');

    try {
      final userId = await db.insert('users', {
        'username': cleanUsername,
        'email': cleanEmail,
        'password': passwordHash,
      }, conflictAlgorithm: ConflictAlgorithm.abort);

      return AppUser(id: userId, username: cleanUsername, email: cleanEmail);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw Exception('Email already exists');
      }
      rethrow;
    }
  }

  Future<AppUser> login(String email, String password) async {
    final db = await AppDatabase.open();

    final cleanEmail = email.trim().toLowerCase();

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (result.isEmpty) {
      throw Exception('Invalid email or password');
    }

    final userData = result.first;
    final storedHash = userData['password'] as String?;

    if (storedHash == null || storedHash.isEmpty) {
      throw Exception('Invalid email or password');
    }

    final isValid = _passwordHasher.verifyPassword(password, storedHash);

    if (!isValid) {
      throw Exception('Invalid email or password');
    }

    final user = AppUser.fromMap(userData);

    await saveSession(user.id);

    return user;
  }

  Future<void> saveSession(int userId) async {
    final db = await AppDatabase.open();

    await db.insert('sessions', {
      'id': 1,
      'user_id': userId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<AppUser?> getCurrentUser() async {
    final db = await AppDatabase.open();

    final result = await db.rawQuery('''
      SELECT users.*
      FROM users
      INNER JOIN sessions
        ON users.id = sessions.user_id
      WHERE sessions.id = 1
      LIMIT 1
    ''');

    if (result.isEmpty) {
      return null;
    }

    return AppUser.fromMap(result.first);
  }

  Future<void> clearSession() async {
    final db = await AppDatabase.open();

    await db.delete('sessions');
  }
}
