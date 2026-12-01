import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ledger_entry.dart';
import '../providers/ledger_provider.dart';
import '../utils/currency.dart';
import '../widgets/animated_balance_card.dart';
import '../widgets/entry_tile.dart';
import 'transaction_form.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.budgetCardKey});

  final GlobalKey budgetCardKey;

  @override
  Widget build(BuildContext context) => Consumer<LedgerProvider>(builder: (context, ledger, _) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tomorrow = todayStart.add(const Duration(days: 1));
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    final today = ledger.totalFor(type: EntryType.expense, start: todayStart, end: tomorrow);
    final month = ledger.totalFor(type: EntryType.expense, start: monthStart, end: nextMonth);
    final todayIncome = ledger.totalFor(type: EntryType.income, start: todayStart, end: tomorrow);
    final dailyBudget = ledger.budget.daily;
    final recent = ledger.entries.take(5).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 96), children: [
      AnimatedBalanceCard(balance: formatPeso(ledger.totalIncome - ledger.totalExpenses),
        income: formatPeso(ledger.totalIncome), expenses: formatPeso(ledger.totalExpenses), animate: ledger.animationsEnabled),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: _MetricCard(label: "Today's spending", amount: formatPeso(today), icon: Icons.today_rounded,
          tint: const Color(0xFFE78454))),
        const SizedBox(width: 12),
        Expanded(child: _MetricCard(label: 'This month', amount: formatPeso(month), icon: Icons.calendar_month_rounded,
          tint: const Color(0xFF4D8A93))),
      ]),
      if (todayIncome > 0) Padding(padding: const EdgeInsets.only(top: 10),
        child: Text('Income today  ${formatPeso(todayIncome)}', style: TextStyle(color: Theme.of(context).colorScheme.primary))),
      const SizedBox(height: 20),
      _SectionHeading(title: 'Budget progress', trailing: 'Today and this month'),
      const SizedBox(height: 10),
      Card(key: budgetCardKey, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        _BudgetMeter(title: 'Today', spent: today, limit: dailyBudget),
        const Divider(height: 24),
        _BudgetMeter(title: 'This month', spent: month, limit: ledger.budget.monthly),
      ]))),
      const SizedBox(height: 22),
      _SectionHeading(title: 'Recent activity', trailing: '${ledger.entries.length} total'),
      const SizedBox(height: 8),
      if (recent.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
            child: Column(children: [
              Icon(Icons.receipt_long_outlined, size: 34, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 8),
              const Text('No expenses yet'),
              const SizedBox(height: 3),
              Text('Add a transaction to start your ledger.',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ]),
          ),
        )
      else
        Card(child: Column(children: [for (var index = 0; index < recent.length; index++) ...[
          EntryTile(entry: recent[index], onTap: () => showTransactionForm(context, entry: recent[index])),
          if (index < recent.length - 1) const Divider(height: 1, indent: 72),
        ]])),
    ]);
  });
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.amount, required this.icon, required this.tint});
  final String label;
  final String amount;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 19, color: tint), const SizedBox(height: 10),
      Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 4), FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
        child: Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
    ])));
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    Text(trailing, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
  ]);
}

class _BudgetMeter extends StatelessWidget {
  const _BudgetMeter({required this.title, required this.spent, required this.limit});

  final String title;
  final double spent;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final progress = limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 1.0);
    final color = limit > 0 && spent >= limit
        ? const Color(0xFFC65D4D)
        : progress >= .8
            ? const Color(0xFFD49A40)
            : const Color(0xFF438B63);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(limit <= 0 ? 'Not set' : '${formatPeso((limit - spent).clamp(0, double.infinity))} left',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
      const SizedBox(height: 5),
      Text(limit <= 0 ? 'Set a budget to track spending' : '${formatPeso(spent)} of ${formatPeso(limit)}',
        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
        value: progress, minHeight: 7, color: color, backgroundColor: color.withValues(alpha: .14))),
    ]);
  }
}