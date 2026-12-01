import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/ledger_provider.dart';
import '../widgets/abstract_particle_background.dart';
import '../widgets/action_particle_overlay.dart';
import 'budget_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'summary_screen.dart';
import 'transaction_form.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final GlobalKey _addButtonKey = GlobalKey();
  final GlobalKey _dashboardBudgetKey = GlobalKey();
  late final List<Widget> _pages = [
    DashboardScreen(budgetCardKey: _dashboardBudgetKey),
    const HistoryScreen(),
    const SummaryScreen(),
    const BudgetScreen(),
  ];
  static const _titles = ['Overview', 'History', 'Summary', 'Budget & savings'];

  @override
  Widget build(BuildContext context) => Consumer<LedgerProvider>(builder: (context, ledger, _) {
    if (!ledger.ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 760;
      return Scaffold(
        appBar: AppBar(
          title: Text(_titles[_index], style: const TextStyle(fontWeight: FontWeight.w700)),
          actions: [IconButton(tooltip: 'Animation settings', onPressed: () => _showSettings(context, ledger),
            icon: const Icon(Icons.tune_rounded))],
        ),
        body: Stack(children: [
          if (ledger.animationsEnabled)
            const Positioned.fill(child: AbstractParticleBackground()),
          Row(children: [
            if (wide) NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (index) => setState(() => _index = index),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: Text('Home')),
                NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: Text('History')),
                NavigationRailDestination(icon: Icon(Icons.donut_small_outlined), selectedIcon: Icon(Icons.donut_small), label: Text('Summary')),
                NavigationRailDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: Text('Budget')),
              ],
            ),
            Expanded(child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: IndexedStack(index: _index, children: [
                for (var index = 0; index < _pages.length; index++)
                  TickerMode(enabled: _index == index, child: _pages[index]),
              ]),
            ))),
          ]),
        ]),
        bottomNavigationBar: wide ? null : NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'History'),
            NavigationDestination(icon: Icon(Icons.donut_small_outlined), selectedIcon: Icon(Icons.donut_small), label: 'Summary'),
            NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Budget'),
          ],
        ),
        floatingActionButton: _index == 0 ? FloatingActionButton(
          key: _addButtonKey,
          tooltip: 'Add transaction',
          onPressed: () => showTransactionForm(context, onSaved: _showTransactionFeedback),
          child: const Icon(Icons.add_rounded),
        ) : null,
      );
    });
  });

  void _showTransactionFeedback({required bool dailyBudgetReached, required bool monthlyBudgetReached}) {
    if (!context.read<LedgerProvider>().animationsEnabled) return;

    final addButton = _addButtonKey.currentContext?.findRenderObject();
    if (addButton is RenderBox && addButton.hasSize) {
      showActionParticleEffect(
        context,
        style: ParticleBurstStyle.action,
        anchorGlobal: addButton.localToGlobal(addButton.size.center(Offset.zero)),
      );
    }

    if (!dailyBudgetReached && !monthlyBudgetReached) return;
    final budgetCard = _dashboardBudgetKey.currentContext?.findRenderObject();
    if (budgetCard is RenderBox && budgetCard.hasSize) {
      final topLeft = budgetCard.localToGlobal(Offset.zero);
      showActionParticleEffect(
        context,
        style: ParticleBurstStyle.budgetAlert,
        anchorGlobal: topLeft + Offset(budgetCard.size.width / 2, budgetCard.size.height / 2),
        boundsGlobal: topLeft & budgetCard.size,
      );
    }
  }

  Future<void> _showSettings(BuildContext context, LedgerProvider ledger) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Preferences'),
      content: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Glowing particles'),
        subtitle: const Text('Background and balance card effects'),
        value: ledger.animationsEnabled,
        onChanged: ledger.setAnimationsEnabled,
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))],
    ),
  );
}