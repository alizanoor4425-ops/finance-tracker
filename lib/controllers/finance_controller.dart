import 'package:get/get.dart';

import '../models/finance_transaction.dart';

class FinanceController extends GetxController {
  FinanceController() : transactions = _initialTransactions().obs;

  final RxList<FinanceTransaction> transactions;
  final RxString categoryFilter = 'All'.obs;
  final RxInt selectedTab = 0.obs;

  double get totalIncome => transactions
      .where((transaction) => transaction.isIncome)
      .fold(0, (total, transaction) => total + transaction.amount);

  double get totalExpenses => transactions
      .where((transaction) => !transaction.isIncome)
      .fold(0, (total, transaction) => total + transaction.amount);

  double get balance => totalIncome - totalExpenses;

  List<FinanceTransaction> get filteredTransactions {
    final visible = categoryFilter.value == 'All'
        ? transactions.toList()
        : transactions
            .where((transaction) => transaction.category == categoryFilter.value)
            .toList();
    visible.sort((a, b) => b.date.compareTo(a.date));
    return visible;
  }

  List<double> get weeklyExpenses {
    final today = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - index));
      return transactions
          .where(
            (transaction) =>
                !transaction.isIncome &&
                transaction.date.year == day.year &&
                transaction.date.month == day.month &&
                transaction.date.day == day.day,
          )
          .fold(0.0, (total, transaction) => total + transaction.amount);
    });
  }

  Map<String, double> get expenseBreakdown {
    final breakdown = <String, double>{};
    for (final transaction in transactions.where((item) => !item.isIncome)) {
      breakdown.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return breakdown;
  }

  void addTransaction(FinanceTransaction transaction) {
    transactions.add(transaction);
  }

  void updateTransaction(FinanceTransaction updated) {
    final index = transactions.indexWhere((item) => item.id == updated.id);
    if (index != -1) transactions[index] = updated;
  }

  void deleteTransaction(String id) {
    transactions.removeWhere((transaction) => transaction.id == id);
  }

  static List<FinanceTransaction> _initialTransactions() {
    final today = DateTime.now();
    DateTime daysAgo(int days) =>
        DateTime(today.year, today.month, today.day).subtract(Duration(days: days));

    return [
      FinanceTransaction(
        id: 'salary',
        title: 'Monthly salary',
        amount: 4200,
        category: 'Salary',
        date: daysAgo(5),
        type: TransactionType.income,
      ),
      FinanceTransaction(
        id: 'freelance',
        title: 'Design project',
        amount: 680,
        category: 'Freelance',
        date: daysAgo(2),
        type: TransactionType.income,
      ),
      FinanceTransaction(
        id: 'rent',
        title: 'Apartment rent',
        amount: 1450,
        category: 'Bills',
        date: daysAgo(4),
        type: TransactionType.expense,
      ),
      FinanceTransaction(
        id: 'groceries',
        title: 'Weekly groceries',
        amount: 86.4,
        category: 'Food',
        date: daysAgo(0),
        type: TransactionType.expense,
      ),
      FinanceTransaction(
        id: 'transport',
        title: 'City transport',
        amount: 28.5,
        category: 'Transport',
        date: daysAgo(1),
        type: TransactionType.expense,
      ),
      FinanceTransaction(
        id: 'shopping',
        title: 'New headphones',
        amount: 120,
        category: 'Shopping',
        date: daysAgo(3),
        type: TransactionType.expense,
      ),
      FinanceTransaction(
        id: 'coffee',
        title: 'Coffee with Alex',
        amount: 12.5,
        category: 'Food',
        date: daysAgo(0),
        type: TransactionType.expense,
      ),
    ];
  }
}
