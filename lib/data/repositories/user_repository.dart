
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';

class UserRepository {
  final AppDatabase _appDatabase = AppDatabase.instance;

  // Register application owner
  Future<int> registerUser({
    required String name,
    required String activity,
  }) async {
    final Database db = await _appDatabase.database;

    final user = {
      'name': name.trim(),
      'activity': activity.trim(),
      'created_at': DateTime.now().toIso8601String(),
    };

    return await db.insert(
      AppDatabase.usersTable,
      user,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get application owner
  Future<Map<String, dynamic>?> getUser() async {
    final Database db = await _appDatabase.database;

    final result = await db.query(
      AppDatabase.usersTable,
      orderBy: 'id ASC',
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }

  // Check if user is registered
  Future<bool> isUserRegistered() async {
    final user = await getUser();
    return user != null;
  }

  // Update application owner information
  Future<int> updateUser({
    required int id,
    required String name,
    required String activity,
  }) async {
    final Database db = await _appDatabase.database;

    return await db.update(
      AppDatabase.usersTable,
      {
        'name': name.trim(),
        'activity': activity.trim(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
