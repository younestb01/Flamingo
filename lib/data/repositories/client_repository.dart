
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';

class ClientRepository {
  Future<int> addClient({
    required String name,
    String? number,
    String? activity,
    String? email,
  }) async {
    final Database db = await AppDatabase.instance.database;

    return await db.insert(
      AppDatabase.clientsTable,
      {
        'name': name.trim(),
        'number': _emptyToNull(number),
        'activity': _emptyToNull(activity),
        'email': _emptyToNull(email),
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  String? _emptyToNull(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value.trim();
  }
}
