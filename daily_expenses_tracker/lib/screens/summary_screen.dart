import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ledger_entry.dart';
import '../providers/ledger_provider.dart';
import '../utils/currency.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<LedgerProvider>(builder: (context, ledger, _) {
    final now = DateTime.now();
    final expenses = ledger.entries.where((entry) => entry.type == EntryType.expense &&
      entry.date.year == now.year && entry.date.month == now.month).toList();
    final totals = <TransactionCategory, double>{};
    for (final entry in expenses) {
      totals.update(entry.category, (value) => value + entry.amount, ifAbsent: () => entry.amount);
    }
    final sortedTotals = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = totals.values.fold<double>(0, (sum, amount) => sum + amount);
    final week = List.generate(7, (index) {
      final date = DateTime(now.year, now.month, now.day - 6 + index);
      return ledger.totalFor(type: EntryType.expense, start: date, end: date.add(const Duration(days: 1)));
    });
    final maxValue = week.fold<double>(0, (max, value) => value > max ? value : max);
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
      Text('Spending overview', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text('${_monthName(now.month)} ${now.year}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('By category', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (total <= 0) const SizedBox(height: 200, child: Center(child: Text('No expenses yet')))
        else SizedBox(height: 220, child: Row(children: [
          Expanded(child: PieChart(PieChartData(
            sectionsSpace: 3, centerSpaceRadius: 42,
            sections: totals.entries.map((entry) => PieChartSectionData(
              value: entry.value, color: entry.key.color, radius: 25, showTitle: false)).toList(),
          ))),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
            children: sortedTotals.take(5).map((entry) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
                Container(width: 9, height: 9, decoration: BoxDecoration(color: entry.key.color, shape: BoxShape.circle)),
                const SizedBox(width: 7), Expanded(child: Text(entry.key.label, overflow: TextOverflow.ellipsis)),
                Text('${(entry.value / total * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w600)),
              ]))).toList())),
        ])),
        if (total > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Total  ${formatPeso(total)}',
          style: const TextStyle(fontWeight: FontWeight.w700))),
      ]))),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Daily spending · last 7 days', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        SizedBox(height: 200, child: BarChart(BarChartData(
          maxY: maxValue <= 0 ? 100 : maxValue * 1.25,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final day = DateTime(now.year, now.month, now.day - 6 + value.toInt());
                return SideTitleWidget(meta: meta, child: Text(const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1],
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)));
              })),
          ),
          barGroups: List.generate(7, (index) => BarChartGroupData(x: index, barRods: [BarChartRodData(
            toY: week[index], width: 15, borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
            color: const Color(0xFF438B63))])),
        ))),
      ]))),
    ]);
  });

  String _monthName(int month) => const ['January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'][month - 1];
}