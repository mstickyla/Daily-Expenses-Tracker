import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/budget_plan.dart';
import '../models/ledger_entry.dart';

class LocalStore {
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get _db async {
    final database = _database;
    if (database != null) return database;
    final opening = _opening ??= _openDatabase();
    try {
      final opened = await opening;
      _database = opened;
      return opened;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      path.join(databasePath, 'daily_expenses_tracker.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            amount REAL NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<LedgerEntry>> getEntries() async {
    final rows = await (await _db).query('transactions', orderBy: 'date DESC');
    return rows.map(LedgerEntry.fromMap).toList();
  }

  Future<void> saveEntry(LedgerEntry entry) async {
    await (await _db).insert(
      'transactions',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEntry(String id) async {
    await (await _db).delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<BudgetPlan> getBudget() async {
    final rows = await (await _db).query('settings', where: 'key LIKE ?', whereArgs: ['budget_%']);
    final values = {for (final row in rows) row['key'] as String: double.tryParse(row['value']! as String) ?? 0};
    return BudgetPlan(daily: values['budget_daily'] ?? 0, monthly: values['budget_monthly'] ?? 0);
  }

  Future<void> saveBudget(BudgetPlan budget) async {
    final db = await _db;
    final batch = db.batch();
    batch.insert('settings', {'key': 'budget_daily', 'value': '${budget.daily}'}, conflictAlgorithm: ConflictAlgorithm.replace);
    batch.insert('settings', {'key': 'budget_monthly', 'value': '${budget.monthly}'}, conflictAlgorithm: ConflictAlgorithm.replace);
    await batch.commit(noResult: true);
  }

  Future<bool> getAnimationsEnabled() async {
    final rows = await (await _db).query('settings', where: 'key = ?', whereArgs: ['animations_enabled']);
    if (rows.isEmpty) return true;
    return rows.first['value'] == 'true';
  }

  Future<void> saveAnimationsEnabled(bool enabled) async {
    await (await _db).insert(
      'settings',
      {'key': 'animations_enabled', 'value': '$enabled'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}