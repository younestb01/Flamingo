
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';

class RecurringDebtRepository {
  // Optional database for isolated tests.
  final Database? _databaseOverride;

  RecurringDebtRepository({Database? database})
      : _databaseOverride = database;

  static const String table = AppDatabase.recurringDebtsTable;

  // Get the database.
  Future<Database> get _db async {
    return _databaseOverride ?? await AppDatabase.instance.database;
  }

  // Calculate the next due date using the original due day.
  DateTime getNextDueDate(DateTime currentDate, int dueDay) {
    final nextMonth = DateTime(
      currentDate.year,
      currentDate.month + 1,
      1,
    );

    final lastDayOfNextMonth = DateTime(
      nextMonth.year,
      nextMonth.month + 1,
      0,
    ).day;

    final day = dueDay > lastDayOfNextMonth
        ? lastDayOfNextMonth
        : dueDay;

    return DateTime(
      nextMonth.year,
      nextMonth.month,
      day,
    );
  }

  // Create a recurring debt.
  Future<int> addRecurringDebt({
    required int clientId,
    required int amount,
    required String startDate,
    String? note,
  }) async {
    final db = await _db;

    final date = DateTime.parse(startDate);

    final normalizedDate = DateTime(
      date.year,
      date.month,
      date.day,
    );

    return await db.insert(
      table,
      {
        'client_id': clientId,
        'amount': amount,
        'note': note,
        'start_date': normalizedDate.toIso8601String(),
        'next_due_date': normalizedDate.toIso8601String(),
        'due_day': normalizedDate.day,
        'is_active': 1,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get recurring debts for a client.
  Future<List<Map<String, dynamic>>> getClientRecurringDebts(
    int clientId,
  ) async {
    final db = await _db;

    return await db.query(
      table,
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'created_at DESC',
    );
  }

  // Update recurring debt amount and note.
  Future<int> updateRecurringDebt({
    required int id,
    required int amount,
    String? note,
  }) async {
    final db = await _db;

    return await db.update(
      table,
      {
        'amount': amount,
        'note': note,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Pause recurring debt.
  Future<int> pauseRecurringDebt(int id) async {
    final db = await _db;

    return await db.update(
      table,
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Resume recurring debt.
  Future<int> resumeRecurringDebt(int id) async {
    final db = await _db;

    return await db.update(
      table,
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete recurring debt definition.
  Future<int> deleteRecurringDebt(int id) async {
    final db = await _db;

    return await db.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Process all due recurring debts.
  // This method is NOT called automatically yet.
  Future<void> processDueRecurringDebts({
    DateTime? currentDate,
  }) async {
    final db = await _db;

    final today = currentDate ?? DateTime.now();

    await db.transaction((txn) async {
      final recurringDebts = await txn.query(
        table,
        where: 'is_active = ?',
        whereArgs: [1],
      );

      for (final recurringDebt in recurringDebts) {
        final id = recurringDebt['id'] as int;
        final clientId = recurringDebt['client_id'] as int;
        final amount = recurringDebt['amount'] as int;
        final dueDay = recurringDebt['due_day'] as int;

        final note = recurringDebt['note']?.toString();

        DateTime dueDate = DateTime.parse(
          recurringDebt['next_due_date'] as String,
        );

        while (!dueDate.isAfter(today)) {
          final period =
              '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}';

          final exists = await txn.query(
            AppDatabase.debtsTable,
            columns: ['id'],
            where: '''
              recurring_debt_id = ?
              AND recurring_period = ?
            ''',
            whereArgs: [id, period],
            limit: 1,
          );

          if (exists.isEmpty) {
            await txn.insert(
              AppDatabase.debtsTable,
              {
                'debt_amount': amount,
                'note': note ?? 'Monthly recurring debt',
                'debt_date': dueDate.toIso8601String(),
                'client_id': clientId,
                'recurring_debt_id': id,
                'recurring_period': period,
              },
            );
          }

          dueDate = getNextDueDate(dueDate, dueDay);
        }

        await txn.update(
          table,
          {
            'next_due_date': dueDate.toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    });
  }
}
