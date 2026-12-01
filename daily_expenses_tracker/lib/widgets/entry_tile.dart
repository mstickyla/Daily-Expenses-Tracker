import 'package:flutter/material.dart';

import '../models/ledger_entry.dart';
import '../utils/currency.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, this.onTap});
  final LedgerEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = entry.type == EntryType.income;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      leading: Container(width: 44, height: 44,
        decoration: BoxDecoration(color: entry.category.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
        child: Icon(entry.category.icon, color: entry.category.color, size: 21)),
      title: Text(entry.category.label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(entry.note.isEmpty ? TimeOfDay.fromDateTime(entry.date).format(context) : entry.note,
        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onSurfaceVariant)),
      trailing: Text('${isIncome ? '+' : '-'}${formatPeso(entry.amount)}',
        style: TextStyle(fontWeight: FontWeight.w700, color: isIncome ? const Color(0xFF37845C) : scheme.onSurface)),
    );
  }
}