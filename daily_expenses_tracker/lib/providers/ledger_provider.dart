import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/budget_plan.dart';
import '../models/ledger_entry.dart';
import '../services/local_store.dart';

class LedgerProvider extends ChangeNotifier {
  LedgerProvider(this._store);

  final LocalStore _store;
  final List<LedgerEntry> _entries = [];
  BudgetPlan _budget = const BudgetPlan();
  bool _animationsEnabled = true;
  bool _ready = false;

  List<LedgerEntry> get entries => List.unmodifiable(_entries);
  BudgetPlan get budget => _budget;
  bool get animationsEnabled => _animationsEnabled;
  bool get ready => _ready;

  Future<void> load() async {
    final results = await Future.wait<Object>([
      _store.getEntries(),
      _store.getBudget(),
      _store.getAnimationsEnabled(),
    ]);
    _entries
      ..clear()
      ..addAll(results[0] as List<LedgerEntry>);
    _budget = results[1] as BudgetPlan;
    _animationsEnabled = results[2] as bool;
    _ready = true;
    notifyListeners();
  }

  Future<void> saveEntry({LedgerEntry? existing, required double amount, required EntryType type,
    required TransactionCategory category, required DateTime date, required String note}) async {
    final entry = LedgerEntry(
      id: existing?.id ?? const Uuid().v4(),
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note.trim(),
    );
    await _store.saveEntry(entry);
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      _entries.add(entry);
    } else {
      _entries[index] = entry;
    }
    _sortEntries();
    notifyListeners();
  }

  Future<void> deleteEntry(LedgerEntry entry) async {
    await _store.deleteEntry(entry.id);
    _entries.removeWhere((item) => item.id == entry.id);
    notifyListeners();
  }

  Future<void> restoreEntry(LedgerEntry entry) async {
    await _store.saveEntry(entry);
    _entries.add(entry);
    _sortEntries();
    notifyListeners();
  }

  Future<void> setBudget(BudgetPlan budget) async {
    _budget = budget;
    await _store.saveBudget(budget);
    notifyListeners();
  }

  Future<void> setAnimationsEnabled(bool enabled) async {
    _animationsEnabled = enabled;
    await _store.saveAnimationsEnabled(enabled);
    notifyListeners();
  }

  double totalFor({required EntryType type, required DateTime start, required DateTime end}) =>
      _entries.where((entry) => entry.type == type && !entry.date.isBefore(start) && entry.date.isBefore(end))
          .fold(0, (total, entry) => total + entry.amount);

  double get totalIncome => _entries.where((entry) => entry.type == EntryType.income)
      .fold(0, (total, entry) => total + entry.amount);

  double get totalExpenses => _entries.where((entry) => entry.type == EntryType.expense)
      .fold(0, (total, entry) => total + entry.amount);

  void _sortEntries() => _entries.sort((a, b) => b.date.compareTo(a.date));
}