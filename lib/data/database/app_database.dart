
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._internal();

  static final AppDatabase instance = AppDatabase._internal();

  static Database? _database;

  static const String databaseName = 'flamingo.db';
  static const int databaseVersion = 4;

  static const String usersTable = 'users';
  static const String clientsTable = 'clients_table';
  static const String debtsTable = 'debts';
  static const String paymentsTable = 'payments';
  static const String recurringDebtsTable = 'recurring_debts';

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, databaseName);

    return await openDatabase(
      path,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createUsersTable(db);
    await _createClientsTable(db);
    await _createDebtsTable(db);
    await _createPaymentsTable(db);
    await _createRecurringDebtsTable(db);
    await _createIndexes(db);
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $usersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        activity TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createClientsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $clientsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        number TEXT,
        activity TEXT,
        email TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDebtsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $debtsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        debt_amount INTEGER NOT NULL CHECK(debt_amount > 0),
        note TEXT,
        debt_date TEXT NOT NULL,
        client_id INTEGER NOT NULL,
        recurring_debt_id INTEGER,
        recurring_period TEXT,

        FOREIGN KEY (client_id)
        REFERENCES $clientsTable(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
      )
    ''');
  }

  Future<void> _createPaymentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $paymentsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        payment INTEGER NOT NULL CHECK(payment > 0),
        payment_date TEXT NOT NULL,
        client_id INTEGER NOT NULL,
        method_payment TEXT NOT NULL,
        note TEXT,

        FOREIGN KEY (client_id)
        REFERENCES $clientsTable(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
      )
    ''');
  }

  Future<void> _createRecurringDebtsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $recurringDebtsTable (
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
        REFERENCES $clientsTable(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
      )
    ''');
  }

  Future<bool> _hasColumn(
    DatabaseExecutor db,
    String table,
    String column,
  ) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($table)',
    );

    return columns.any(
      (item) => item['name'] == column,
    );
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debts_client
      ON $debtsTable(client_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_payments_client
      ON $paymentsTable(client_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_debts_date
      ON $debtsTable(debt_date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_payments_date
      ON $paymentsTable(payment_date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_recurring_debts_client
      ON $recurringDebtsTable(client_id)
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX IF NOT EXISTS idx_recurring_debt_period
      ON $debtsTable(recurring_debt_id, recurring_period)
    ''');
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createUsersTable(db);
    }

    if (oldVersion < 3) {
      if (!await _hasColumn(
        db,
        debtsTable,
        'recurring_debt_id',
      )) {
        await db.execute('''
          ALTER TABLE $debtsTable
          ADD COLUMN recurring_debt_id INTEGER
        ''');
      }

      if (!await _hasColumn(
        db,
        debtsTable,
        'recurring_period',
      )) {
        await db.execute('''
          ALTER TABLE $debtsTable
          ADD COLUMN recurring_period TEXT
        ''');
      }

      await _createRecurringDebtsTable(db);
    }

    if (oldVersion < 4) {
      await _createRecurringDebtsTable(db);

      if (!await _hasColumn(
        db,
        recurringDebtsTable,
        'due_day',
      )) {
        await db.execute('''
          ALTER TABLE $recurringDebtsTable
          ADD COLUMN due_day INTEGER NOT NULL DEFAULT 1
        ''');
      }

      await db.execute('''
        UPDATE $recurringDebtsTable
        SET due_day = CAST(strftime('%d', start_date) AS INTEGER)
        WHERE due_day = 1
      ''');
    }

    await _createIndexes(db);
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
