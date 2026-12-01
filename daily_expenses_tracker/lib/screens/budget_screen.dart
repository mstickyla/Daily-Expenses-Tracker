import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/budget_plan.dart';
import '../models/ledger_entry.dart';
import '../providers/ledger_provider.dart';
import '../utils/currency.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late final TextEditingController _daily = TextEditingController();
  late final TextEditingController _monthly = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _daily.dispose();
    _monthly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<LedgerProvider>(builder: (context, ledger, _) {
    if (!_initialized) {
      _daily.text = ledger.budget.daily == 0 ? '' : ledger.budget.daily.toStringAsFixed(2);
      _monthly.text = ledger.budget.monthly == 0 ? '' : ledger.budget.monthly.toStringAsFixed(2);
      _initialized = true;
    }
    final now = DateTime.now();
    final today = ledger.totalFor(type: EntryType.expense, start: DateTime(now.year, now.month, now.day),
      end: DateTime(now.year, now.month, now.day + 1));
    final month = ledger.totalFor(type: EntryType.expense, start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month + 1));
    final daily = ledger.budget.daily;
    final monthly = ledger.budget.monthly;
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
      Text('Budget & savings', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 16),
      _BudgetProgress(title: 'Today', spent: today, limit: daily),
      const SizedBox(height: 12),
      _BudgetProgress(title: 'This month', spent: month, limit: monthly),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Set your limits', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        TextField(controller: _daily, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: const InputDecoration(labelText: 'Daily budget', prefixText: '₱ ', prefixIcon: Icon(Icons.today_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _monthly, keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: const InputDecoration(labelText: 'Monthly budget', prefixText: '₱ ', prefixIcon: Icon(Icons.calendar_month_outlined))),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => _save(ledger),
          icon: const Icon(Icons.save_outlined), label: const Text('Save budgets'))),
      ]))),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.savings_outlined, color: Color(0xFF438B63)), const SizedBox(width: 9),
          Text('Savings balance', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))]),
        const SizedBox(height: 12),
        Text(formatPeso(ledger.totalIncome - ledger.totalExpenses),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700,
            color: ledger.totalIncome >= ledger.totalExpenses ? const Color(0xFF438B63) : Theme.of(context).colorScheme.error)),
        const SizedBox(height: 5),
        Text('Income ${formatPeso(ledger.totalIncome)}  ·  Expenses ${formatPeso(ledger.totalExpenses)}',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]))),
    ]);
  });

  Future<void> _save(LedgerProvider ledger) async {
    final dailyText = _daily.text.trim();
    final monthlyText = _monthly.text.trim();
    final daily = dailyText.isEmpty ? 0.0 : double.tryParse(dailyText);
    final monthly = monthlyText.isEmpty ? 0.0 : double.tryParse(monthlyText);
    if (daily == null || monthly == null || !daily.isFinite || !monthly.isFinite || daily < 0 || monthly < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid non-negative budget amounts')));
      return;
    }
    await ledger.setBudget(BudgetPlan(daily: daily, monthly: monthly));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budgets saved')));
  }
}

class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({required this.title, required this.spent, required this.limit});
  final String title;
  final double spent;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final fraction = limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 1.0);
    final color = spent >= limit && limit > 0 ? const Color(0xFFC65D4D)
      : fraction >= .8 ? const Color(0xFFD49A40) : const Color(0xFF438B63);
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(limit <= 0 ? 'No budget' : '${formatPeso((limit - spent).clamp(0, double.infinity))} left',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
      const SizedBox(height: 9),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Spent ${formatPeso(spent)}'),
        if (limit > 0) Text('of ${formatPeso(limit)}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))]),
      const SizedBox(height: 9),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: fraction,
        minHeight: 8, color: color, backgroundColor: color.withValues(alpha: .14))),
    ])));
  }
}