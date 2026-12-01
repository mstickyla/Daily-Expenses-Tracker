import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:daily_expenses_tracker/main.dart';
import 'package:daily_expenses_tracker/models/budget_plan.dart';
import 'package:daily_expenses_tracker/models/ledger_entry.dart';
import 'package:daily_expenses_tracker/providers/ledger_provider.dart';
import 'package:daily_expenses_tracker/services/local_store.dart';
import 'package:daily_expenses_tracker/utils/currency.dart';
import 'package:daily_expenses_tracker/widgets/abstract_particle_background.dart';

class _MemoryStore extends LocalStore {
  final List<LedgerEntry> entries = [];
  BudgetPlan budget = const BudgetPlan();
  bool animationsEnabled = false;

  @override
  Future<List<LedgerEntry>> getEntries() async => List.of(entries);

  @override
  Future<BudgetPlan> getBudget() async => budget;

  @override
  Future<bool> getAnimationsEnabled() async => animationsEnabled;

  @override
  Future<void> saveEntry(LedgerEntry entry) async {
    entries.removeWhere((value) => value.id == entry.id);
    entries.add(entry);
  }

  @override
  Future<void> deleteEntry(String id) async => entries.removeWhere((entry) => entry.id == id);

  @override
  Future<void> saveBudget(BudgetPlan value) async => budget = value;

  @override
  Future<void> saveAnimationsEnabled(bool value) async => animationsEnabled = value;
}

void main() {
  test('currency uses Philippine peso and two decimal places', () {
    expect(formatPeso(1250.5), '₱1,250.50');
  });

  testWidgets('dashboard records and displays an expense', (tester) async {
    final store = _MemoryStore()
      ..budget = const BudgetPlan(daily: 100, monthly: 500)
      ..animationsEnabled = true;
    final ledger = LedgerProvider(store);
    await ledger.load();
    await tester.pumpWidget(ChangeNotifierProvider.value(value: ledger, child: const DailyExpensesApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.byTooltip('Add transaction'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(find.byType(TextFormField).first, '1250.50');
    await tester.ensureVisible(find.text('Save transaction'));
    await tester.tap(find.text('Save transaction'));
    await tester.pump();

    expect(find.byKey(const ValueKey('particle-burst-overlay-action')), findsOneWidget);
    expect(find.byKey(const ValueKey('particle-burst-overlay-budgetAlert')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byKey(const ValueKey('particle-burst-overlay-action')), findsNothing);
    expect(find.byKey(const ValueKey('particle-burst-overlay-budgetAlert')), findsNothing);
    expect(ledger.entries, hasLength(1));
    expect(ledger.entries.single.amount, 1250.5);
    expect(find.text('-₱1,250.50'), findsAtLeastNWidgets(1));
  });

  testWidgets('settings toggle controls the particle background', (tester) async {
    final store = _MemoryStore()..animationsEnabled = true;
    final ledger = LedgerProvider(store);
    await ledger.load();
    await tester.pumpWidget(ChangeNotifierProvider.value(value: ledger, child: const DailyExpensesApp()));
    await tester.pump();

    expect(find.byType(AbstractParticleBackground), findsOneWidget);
    await tester.tap(find.byTooltip('Animation settings'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Glowing particles'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(ledger.animationsEnabled, isFalse);
    expect(find.byType(AbstractParticleBackground), findsNothing);
  });
}
