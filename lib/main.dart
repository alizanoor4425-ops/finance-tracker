import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/finance_controller.dart';
import 'models/finance_transaction.dart';

const _ink = Color(0xFF172A24);
const _green = Color(0xFF26745B);
const _mint = Color(0xFFE7F2EC);
const _canvas = Color(0xFFF6F8F5);
const _muted = Color(0xFF84918A);

void main() {
  Get.put(FinanceController());
  runApp(const FinanceTrackerApp());
}

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pennywise Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const FinanceHomeScreen(),
    );
  }
}

class FinanceHomeScreen extends StatelessWidget {
  const FinanceHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();
    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: controller.selectedTab.value == 0
                ? const _DashboardPage(key: ValueKey('dashboard'))
                : const _TransactionsPage(key: ValueKey('transactions')),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTransactionForm(context),
        backgroundColor: _green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add transaction'),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.selectedTab.value,
          onDestinationSelected: (index) => controller.selectedTab.value = index,
          backgroundColor: Colors.white,
          indicatorColor: _mint,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Transactions',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 110),
        children: [
          const _WelcomeHeader(),
          const SizedBox(height: 24),
          Obx(() => _BalanceCard(balance: controller.balance)),
          const SizedBox(height: 14),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Income',
                    amount: controller.totalIncome,
                    icon: Icons.south_west_rounded,
                    color: _green,
                    background: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Expenses',
                    amount: controller.totalExpenses,
                    icon: Icons.north_east_rounded,
                    color: const Color(0xFFD66C55),
                    background: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _SectionHeading(
            title: 'Spending activity',
            subtitle: 'Your expenses over the last 7 days',
            trailing: const _PeriodPill(),
          ),
          const SizedBox(height: 13),
          Obx(() => _WeeklyChart(values: controller.weeklyExpenses)),
          const SizedBox(height: 26),
          _SectionHeading(
            title: 'By category',
            subtitle: 'Where your money goes',
            trailing: const Icon(
              Icons.more_horiz_rounded,
              color: _muted,
            ),
          ),
          const SizedBox(height: 13),
          Obx(
            () => _CategoryBreakdown(
              values: controller.expenseBreakdown,
              total: controller.totalExpenses,
            ),
          ),
          const SizedBox(height: 26),
          _SectionHeading(
            title: 'Recent transactions',
            subtitle: 'Your latest activity',
            trailing: TextButton(
              onPressed: () => controller.selectedTab.value = 1,
              child: const Text(
                'See all',
                style: TextStyle(color: _green, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Obx(() {
            final recent = controller.filteredTransactions.take(4).toList();
            if (recent.isEmpty) return const _EmptyTransactions();
            return _TransactionList(transactions: recent);
          }),
        ],
      ),
    );
  }
}

class _TransactionsPage extends StatelessWidget {
  const _TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FinanceController>();
    return _PageFrame(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 110),
        children: [
          const Text(
            'Transactions',
            style: TextStyle(
              color: _ink,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Keep track of every little thing.',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
          const SizedBox(height: 22),
          Obx(() {
            final categories = <String>{
              'All',
              ...controller.transactions.map((transaction) => transaction.category),
            };
            return SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: categories
                    .map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: controller.categoryFilter.value == category,
                          onSelected: (_) => controller.categoryFilter.value = category,
                          selectedColor: _mint,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: controller.categoryFilter.value == category
                                ? _mint
                                : const Color(0xFFE8ECE8),
                          ),
                          labelStyle: TextStyle(
                            color: controller.categoryFilter.value == category
                                ? _green
                                : _muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          }),
          const SizedBox(height: 14),
          Obx(() {
            final items = controller.filteredTransactions;
            if (items.isEmpty) return const _EmptyTransactions();
            return _TransactionList(transactions: items, showDates: true);
          }),
        ],
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: child,
        ),
      );
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Good morning,',
                  style: TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your finances',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: _mint, shape: BoxShape.circle),
            child: const Icon(Icons.person_rounded, color: _green),
          ),
        ],
      );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: _green,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Available balance',
                  style: TextStyle(color: Color(0xFFD5E9DF), fontSize: 14),
                ),
                const Spacer(),
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              _money(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.trending_up_rounded, color: Colors.white, size: 15),
                      SizedBox(width: 4),
                      Text(
                        'This month',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Income minus expenses',
                  style: TextStyle(color: Color(0xFFD5E9DF), fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEBEFEB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 17),
                const SizedBox(width: 7),
                Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 9),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _money(amount),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ),
          ],
        ),
      );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          trailing,
        ],
      );
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEBEFEB)),
        ),
        child: const Row(
          children: [
            Text(
              'Week',
              style: TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down_rounded, size: 15, color: _muted),
          ],
        ),
      );
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold(0.0, math.max);
    final today = 6;
    final todayDate = DateTime.now();
    const weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Container(
      height: 185,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 11),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final height = maxValue == 0 ? 5.0 : 90 * values[index] / maxValue;
          final isToday = index == today;
          final date = DateTime(todayDate.year, todayDate.month, todayDate.day)
              .subtract(Duration(days: 6 - index));
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (values[index] > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      values[index] >= 100
                          ? '\$${(values[index] / 100).round()}h'
                          : '\$${values[index].toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 15),
                Container(
                  height: math.max(5, height),
                  width: 20,
                  decoration: BoxDecoration(
                    color: isToday ? _green : const Color(0xFFDCEBE2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  weekdayLabels[date.weekday - 1],
                  style: TextStyle(
                    color: isToday ? _green : _muted,
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.values, required this.total});

  final Map<String, double> values;
  final double total;

  @override
  Widget build(BuildContext context) {
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: _cardDecoration(),
      child: entries.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text('Add an expense to see your breakdown.',
                    style: TextStyle(color: _muted)),
              ),
            )
          : Row(
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: CustomPaint(
                    painter: _DonutPainter(values: entries, total: total),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'TOTAL',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _compactMoney(total),
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: entries.take(4).map((entry) {
                      final color = _categoryColor(entry.key);
                      final percent = total == 0 ? 0 : entry.value / total * 100;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                entry.key,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${percent.round()}%',
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.total});

  final List<MapEntry<String, double>> values;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final rect = Offset.zero & size;
    var start = -math.pi / 2;
    for (final entry in values) {
      final sweep = entry.value / total * math.pi * 2;
      final paint = Paint()
        ..color = _categoryColor(entry.key)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 17
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect.deflate(9), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.total != total;
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({
    required this.transactions,
    this.showDates = false,
  });

  final List<FinanceTransaction> transactions;
  final bool showDates;

  @override
  Widget build(BuildContext context) => Column(
        children: transactions
            .map(
              (transaction) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showTransactionForm(context, transaction),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: _categoryColor(transaction.category)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              categoryIcon(transaction.category),
                              color: _categoryColor(transaction.category),
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  transaction.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  showDates
                                      ? '${transaction.category} · ${_formatDate(transaction.date)}'
                                      : transaction.category,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${transaction.isIncome ? '+' : '−'}${_money(transaction.amount)}',
                            style: TextStyle(
                              color: transaction.isIncome
                                  ? _green
                                  : const Color(0xFF35433D),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (showDates)
                            PopupMenuButton<String>(
                              tooltip: 'Transaction actions',
                              icon: const Icon(
                                Icons.more_vert_rounded,
                                color: _muted,
                                size: 18,
                              ),
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _showTransactionForm(context, transaction);
                                } else {
                                  _confirmDelete(context, transaction);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.receipt_long_rounded, color: _muted, size: 28),
            SizedBox(height: 8),
            Text(
              'No transactions yet',
              style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 3),
            Text(
              'Add a transaction to get started.',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
      );
}

class _TransactionForm extends StatefulWidget {
  const _TransactionForm({this.transaction});

  final FinanceTransaction? transaction;

  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late TransactionType _type;
  late String _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _titleController = TextEditingController(text: transaction?.title ?? '');
    _amountController = TextEditingController(
      text: transaction == null ? '' : transaction.amount.toString(),
    );
    _type = transaction?.type ?? TransactionType.expense;
    _category = transaction?.category ?? expenseCategories.first;
    _date = transaction?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        _type == TransactionType.income ? incomeCategories : expenseCategories;
    if (!categories.contains(_category)) _category = categories.first;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        9,
        22,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE3DE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 19),
              Text(
                widget.transaction == null ? 'Add transaction' : 'Edit transaction',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.north_east_rounded),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.south_west_rounded),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? _green
                        : _muted,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: _inputDecoration('Title', Icons.edit_note_rounded),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a transaction title'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _inputDecoration('Amount', Icons.attach_money_rounded),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Enter an amount greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: _inputDecoration('Category', Icons.category_outlined),
                items: categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_rounded, size: 17),
                label: Text(_formatDate(_date)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: Color(0xFFE2E8E2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    widget.transaction == null
                        ? 'Save transaction'
                        : 'Update transaction',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final controller = Get.find<FinanceController>();
    final existing = widget.transaction;
    final transaction = FinanceTransaction(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _category,
      date: _date,
      type: _type,
    );
    if (existing == null) {
      controller.addTransaction(transaction);
    } else {
      controller.updateTransaction(transaction);
    }
    Navigator.of(context).pop();
  }
}

Future<void> _showTransactionForm(
  BuildContext context, [
  FinanceTransaction? transaction,
]) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TransactionForm(transaction: transaction),
  );
}

Future<void> _confirmDelete(
  BuildContext context,
  FinanceTransaction transaction,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete transaction?'),
      content: Text('“${transaction.title}” will be removed.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD66C55)),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (shouldDelete == true) {
    Get.find<FinanceController>().deleteTransaction(transaction.id);
  }
}

InputDecoration _inputDecoration(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 19, color: _muted),
      filled: true,
      fillColor: const Color(0xFFFAFBF9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EAE5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EAE5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _green, width: 1.4),
      ),
    );

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFFEBEFEB)),
    );

Color _categoryColor(String category) => switch (category) {
      'Food' => const Color(0xFFE49B48),
      'Transport' => const Color(0xFF5888C7),
      'Shopping' => const Color(0xFFA17ACB),
      'Bills' => const Color(0xFFD66C55),
      'Health' => const Color(0xFFD47791),
      'Entertainment' => const Color(0xFF55A8A0),
      'Salary' => _green,
      'Freelance' => const Color(0xFF5388A5),
      'Investment' => const Color(0xFF7DA45E),
      _ => const Color(0xFF89968F),
    };

String _money(double amount) => '\$${amount.toStringAsFixed(2)}';

String _compactMoney(double amount) => amount >= 1000
    ? '\$${(amount / 1000).toStringAsFixed(1)}k'
    : '\$${amount.toStringAsFixed(0)}';

String _formatDate(DateTime date) {
  final today = DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final todayDate = DateTime(today.year, today.month, today.day);
  if (day == todayDate) return 'Today';
  if (day == todayDate.subtract(const Duration(days: 1))) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}';
}
