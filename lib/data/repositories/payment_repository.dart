
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';

class PaymentRepository {
  final AppDatabase _appDatabase = AppDatabase.instance;

  static const String table = AppDatabase.paymentsTable;

  Future<int> addPayment(Map<String, Object?> data) async {
    final db = await _appDatabase.database;

    return await db.insert(
      table,
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, Object?>>> getAllPayments() async {
    final db = await _appDatabase.database;

    return await db.query(
      table,
      orderBy: 'payment_date DESC, id DESC',
    );
  }

  Future<List<Map<String, Object?>>> getPaymentsByClient(
    int clientId,
  ) async {
    final db = await _appDatabase.database;

    return await db.query(
      table,
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'payment_date DESC, id DESC',
    );
  }

  Future<int> updatePayment(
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

  Future<int> deletePayment(int id) async {
    final db = await _appDatabase.database;

    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getTotalPayments() async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(payment), 0) AS total FROM $table',
    );

    return (result.first['total'] as int?) ?? 0;
  }

  Future<int> getClientTotalPayments(int clientId) async {
    final db = await _appDatabase.database;

    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(payment), 0) AS total
      FROM $table
      WHERE client_id = ?
      ''',
      [clientId],
    );

    return (result.first['total'] as int?) ?? 0;
  }
}
