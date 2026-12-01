import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ledger_entry.dart';
import '../providers/ledger_provider.dart';
import '../widgets/entry_tile.dart';
import 'transaction_form.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  EntryType? _type;
  TransactionCategory? _category;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) => Consumer<LedgerProvider>(builder: (context, ledger, _) {
    final nextMonth = DateTime(_month.year, _month.month + 1);
    final entries = ledger.entries.where((entry) => entry.date.year == _month.year && entry.date.month == _month.month &&
      (_type == null || entry.type == _type) && (_category == null || entry.category == _category)).toList();
    final groups = <DateTime, List<LedgerEntry>>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      groups.putIfAbsent(day, () => []).add(entry);
    }
    final categories = _type == null ? TransactionCategory.values : TransactionCategory.forType(_type!);
    return ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 24), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(tooltip: 'Previous month', onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
          icon: const Icon(Icons.chevron_left_rounded)),
        Text('${_monthName(_month.month)} ${_month.year}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        IconButton(tooltip: 'Next month', onPressed: nextMonth.isAfter(DateTime.now()) ? null :
          () => setState(() => _month = nextMonth), icon: const Icon(Icons.chevron_right_rounded)),
      ]),
      const SizedBox(height: 8),
      SegmentedButton<EntryType?>(
        segments: const [
          ButtonSegment(value: null, label: Text('All')),
          ButtonSegment(value: EntryType.expense, label: Text('Expense')),
          ButtonSegment(value: EntryType.income, label: Text('Income')),
        ],
        selected: {_type},
        onSelectionChanged: (selection) => setState(() { _type = selection.first; _category = null; }),
        showSelectedIcon: false,
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<TransactionCategory?>(
        initialValue: _category,
        decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.filter_list_rounded)),
        items: [const DropdownMenuItem(value: null, child: Text('All categories')),
          ...categories.toSet().map((category) => DropdownMenuItem(value: category, child: Text(category.label)))],
        onChanged: (value) => setState(() => _category = value),
      ),
      const SizedBox(height: 14),
      if (entries.isEmpty)
        const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: Center(child: Text('No transactions for this month')))
      else
        for (final day in groups.keys.toList()..sort((a, b) => b.compareTo(a))) ...[
          Padding(padding: const EdgeInsets.fromLTRB(4, 14, 4, 7), child: Text(
            _dayLabel(day), style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700))),
          Card(child: Column(children: [for (var index = 0; index < groups[day]!.length; index++) ...[
            Dismissible(
              key: ValueKey(groups[day]![index].id), direction: DismissDirection.endToStart,
              background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(18)),
                child: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.onErrorContainer)),
              onDismissed: (_) => _delete(context, ledger, groups[day]![index]),
              child: EntryTile(entry: groups[day]![index], onTap: () => showTransactionForm(context, entry: groups[day]![index])),
            ),
            if (index < groups[day]!.length - 1) const Divider(height: 1, indent: 72),
          ]])),
        ],
    ]);
  });

  Future<void> _delete(BuildContext context, LedgerProvider ledger, LedgerEntry entry) async {
    await ledger.deleteEntry(entry);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${entry.category.label} deleted'),
      action: SnackBarAction(label: 'Undo', onPressed: () => ledger.restoreEntry(entry))));
  }

  String _monthName(int month) => const ['January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'][month - 1];

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (day.year == now.year && day.month == now.month && day.day == now.day) return 'Today';
    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    if (day.year == yesterday.year && day.month == yesterday.month && day.day == yesterday.day) return 'Yesterday';
    return '${_monthName(day.month)} ${day.day}, ${day.year}';
  }
}