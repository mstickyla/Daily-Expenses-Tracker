import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/ledger_entry.dart';
import '../providers/ledger_provider.dart';

typedef TransactionSavedCallback = void Function({
  required bool dailyBudgetReached,
  required bool monthlyBudgetReached,
});

Future<void> showTransactionForm(BuildContext context, {LedgerEntry? entry, TransactionSavedCallback? onSaved}) => showModalBottomSheet<void>(
  context: context, isScrollControlled: true, useSafeArea: true,
  backgroundColor: Theme.of(context).colorScheme.surface,
  builder: (_) => _TransactionForm(entry: entry, onSaved: onSaved),
);

class _TransactionForm extends StatefulWidget {
  const _TransactionForm({this.entry, this.onSaved});
  final LedgerEntry? entry;
  final TransactionSavedCallback? onSaved;

  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late EntryType _type;
  late TransactionCategory _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _amountController = TextEditingController(text: entry?.amount.toStringAsFixed(2) ?? '');
    _noteController = TextEditingController(text: entry?.note ?? '');
    _type = entry?.type ?? EntryType.expense;
    _category = entry?.category ?? TransactionCategory.food;
    _date = entry?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategory.forType(_type);
    if (!categories.contains(_category)) _category = categories.first;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(key: _formKey, child: SingleChildScrollView(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 18),
          Text(widget.entry == null ? 'New transaction' : 'Edit transaction',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          SegmentedButton<EntryType>(
            segments: const [
              ButtonSegment(value: EntryType.expense, label: Text('Expense'), icon: Icon(Icons.north_east_rounded)),
              ButtonSegment(value: EntryType.income, label: Text('Income'), icon: Icon(Icons.south_west_rounded)),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() { _type = value.first; _category = TransactionCategory.forType(_type).first; }),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: const InputDecoration(labelText: 'Amount', prefixText: '₱ ', prefixIcon: Icon(Icons.payments_outlined)),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              return amount == null || !amount.isFinite || amount <= 0 ? 'Enter an amount greater than zero' : null;
            },
          ),
          const SizedBox(height: 18),
          Text('Category', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 9),
          Wrap(spacing: 8, runSpacing: 8, children: categories.map((category) => ChoiceChip(
            avatar: Icon(category.icon, size: 17, color: category.color), label: Text(category.label),
            selected: category == _category, onSelected: (_) => setState(() => _category = category),
          )).toList()),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Date'), subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(_date)),
            trailing: const Icon(Icons.chevron_right_rounded), onTap: _pickDate,
          ),
          TextFormField(controller: _noteController, maxLength: 80,
            decoration: const InputDecoration(labelText: 'Note (optional)', prefixIcon: Icon(Icons.notes_rounded))),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: _save, icon: const Icon(Icons.check_rounded),
            label: Text(widget.entry == null ? 'Save transaction' : 'Save changes'),
          )),
        ],
      ))),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(context: context, initialDate: _date,
      firstDate: DateTime(2000), lastDate: DateTime.now().add(const Duration(days: 3650)));
    if (date != null) setState(() => _date = DateTime(date.year, date.month, date.day, _date.hour, _date.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ledger = context.read<LedgerProvider>();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month);
    final dailyLimit = ledger.budget.daily;
    final monthlyLimit = ledger.budget.monthly;
    final dailyBefore = ledger.totalFor(type: EntryType.expense, start: todayStart,
      end: todayStart.add(const Duration(days: 1)));
    final monthlyBefore = ledger.totalFor(type: EntryType.expense, start: monthStart,
      end: DateTime(now.year, now.month + 1));

    await ledger.saveEntry(existing: widget.entry, amount: double.parse(_amountController.text),
      type: _type, category: _category, date: _date, note: _noteController.text);
    final dailyAfter = ledger.totalFor(type: EntryType.expense, start: todayStart,
      end: todayStart.add(const Duration(days: 1)));
    final monthlyAfter = ledger.totalFor(type: EntryType.expense, start: monthStart,
      end: DateTime(now.year, now.month + 1));
    final dailyBudgetReached = _type == EntryType.expense && dailyLimit > 0 && dailyBefore < dailyLimit && dailyAfter >= dailyLimit;
    final monthlyBudgetReached = _type == EntryType.expense && monthlyLimit > 0 && monthlyBefore < monthlyLimit && monthlyAfter >= monthlyLimit;

    if (!mounted) return;
    Navigator.pop(context);
    widget.onSaved?.call(dailyBudgetReached: dailyBudgetReached, monthlyBudgetReached: monthlyBudgetReached);
  }
}