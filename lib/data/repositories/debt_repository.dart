
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class DebtRepository {
  final AppDatabase _appDatabase = AppDatabase.instance;

  static const String table = AppDatabase.debtsTable;

  Future<int> addDebt(Map<String, Object?> data) async {
    final db = await _appDatabase.database;

    return await db.insert(
      table,
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, Object?>>> getAllDebts() async {
    final db = await _appDatabase.database;

    return await db.query(
      table,
      orderBy: 'debt_date DESC, id DESC',
    );
  }

  Future<List<Map<String, Object?>>> getDebtsByClient(
    int clientId,
  ) async {
    final db = await _appDatabase.database;

    return await db.query(
      table,
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'debt_date DESC, id DESC',
    );
  }

  Future<int> updateDebt(
    int id,
    Map<String, Object?> data,
  ) async {
    final db = await _appDatabase.database;

    return await db.update(
      table,
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteDebt(int id) async {
    final db = await _appDatabase.database;

    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getTotalDebts() async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(debt_amount), 0) AS total FROM $table',
    );

    return (result.first['total'] as int?) ?? 0;
  }

  Future<int> getClientTotalDebts(int clientId) async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(debt_amount), 0) AS total
      FROM $table
      WHERE client_id = ?
      ''',
      [clientId],
    );

    return (result.first['total'] as int?) ?? 0;
  }
}
