
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flamingo/data/database/app_database.dart';
import 'package:flamingo/data/repositories/recurring_debt_repository.dart';

void main() {
  late RecurringDebtRepository repository;
  late Database db;
  late int clientId;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    // Create an isolated in-memory database for each test.
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE clients_table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');

          await database.execute('''
            CREATE TABLE debts (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              debt_amount INTEGER NOT NULL CHECK(debt_amount > 0),
              note TEXT,
              debt_date TEXT NOT NULL,
              client_id INTEGER NOT NULL,
              recurring_debt_id INTEGER,
              recurring_period TEXT,
              FOREIGN KEY (client_id)
                REFERENCES clients_table(id)
                ON UPDATE CASCADE
                ON DELETE RESTRICT
            )
          ''');

          await database.execute('''
            CREATE TABLE recurring_debts (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              client_id INTEGER NOT NULL,
              amount INTEGER NOT NULL CHECK(amount > 0),
              note TEXT,
              start_date TEXT NOT NULL,
              next_due_date TEXT NOT NULL,
              due_day INTEGER NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              FOREIGN KEY (client_id)
                REFERENCES clients_table(id)
                ON UPDATE CASCADE
                ON DELETE RESTRICT
            )
          ''');

          await database.execute('''
            CREATE UNIQUE INDEX idx_recurring_debt_period
            ON debts(recurring_debt_id, recurring_period)
          ''');
        },
      ),
    );

    repository = RecurringDebtRepository(database: db);

    clientId = await db.insert(
      AppDatabase.clientsTable,
      {
        'name': 'Test Client',
        'created_at': DateTime.now().toIso8601String(),
      },
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Recurring Debt Tests', () {
    test('Should create three overdue monthly debts', () async {
      final recurringId = await repository.addRecurringDebt(
        clientId: clientId,
        amount: 3000,
        startDate: '2027-01-31',
        note: 'Monthly debt',
      );

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      final debts = await db.query(
        AppDatabase.debtsTable,
        where: 'recurring_debt_id = ?',
        whereArgs: [recurringId],
        orderBy: 'recurring_period ASC',
      );

      expect(debts.length, 3);

      expect(
        debts.map((debt) => debt['recurring_period']).toList(),
        ['2027-01', '2027-02', '2027-03'],
      );

      expect(
        debts.map((debt) => debt['debt_amount']).toList(),
        [3000, 3000, 3000],
      );
    });

    test('Should not create duplicate debts', () async {
      final recurringId = await repository.addRecurringDebt(
        clientId: clientId,
        amount: 3000,
        startDate: '2027-01-31',
      );

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      final debts = await db.query(
        AppDatabase.debtsTable,
        where: 'recurring_debt_id = ?',
        whereArgs: [recurringId],
      );

      expect(debts.length, 3);
    });

    test('Should move next due date to April 30', () async {
      final recurringId = await repository.addRecurringDebt(
        clientId: clientId,
        amount: 3000,
        startDate: '2027-01-31',
      );

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      final recurringDebts = await db.query(
        AppDatabase.recurringDebtsTable,
        where: 'id = ?',
        whereArgs: [recurringId],
      );

      expect(
        DateTime.parse(
          recurringDebts.first['next_due_date'] as String,
        ),
        DateTime(2027, 4, 30),
      );
    });

    test('Paused recurring debt should not generate debts', () async {
      final recurringId = await repository.addRecurringDebt(
        clientId: clientId,
        amount: 3000,
        startDate: '2027-01-31',
      );

      await repository.pauseRecurringDebt(recurringId);

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      final debts = await db.query(
        AppDatabase.debtsTable,
        where: 'recurring_debt_id = ?',
        whereArgs: [recurringId],
      );

      expect(debts.length, 0);
    });

    test('Resumed recurring debt should generate overdue debts', () async {
      final recurringId = await repository.addRecurringDebt(
        clientId: clientId,
        amount: 3000,
        startDate: '2027-01-31',
      );

      await repository.pauseRecurringDebt(recurringId);

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      await repository.resumeRecurringDebt(recurringId);

      await repository.processDueRecurringDebts(
        currentDate: DateTime(2027, 4, 1),
      );

      final debts = await db.query(
        AppDatabase.debtsTable,
        where: 'recurring_debt_id = ?',
        whereArgs: [recurringId],
      );

      expect(debts.length, 3);
    });

    test('Original due day should be preserved after February', () {
      final february = repository.getNextDueDate(
        DateTime(2027, 1, 31),
        31,
      );

      final march = repository.getNextDueDate(
        february,
        31,
      );

      expect(february, DateTime(2027, 2, 28));
      expect(march, DateTime(2027, 3, 31));
    });
  });

  test('Should not create a debt before its due date', () async {
  final recurringId = await repository.addRecurringDebt(
    clientId: clientId,
    amount: 3000,
    startDate: '2027-01-31',
  );

  // Process one day before the due date.
  await repository.processDueRecurringDebts(
    currentDate: DateTime(2027, 1, 30),
  );

  final debts = await db.query(
    AppDatabase.debtsTable,
    where: 'recurring_debt_id = ?',
    whereArgs: [recurringId],
  );

  expect(debts.length, 0);

  // The next due date must remain unchanged.
  final recurringDebts = await db.query(
    AppDatabase.recurringDebtsTable,
    where: 'id = ?',
    whereArgs: [recurringId],
  );

  expect(
    DateTime.parse(
      recurringDebts.first['next_due_date'] as String,
    ),
    DateTime(2027, 1, 31),
  );
});
}
