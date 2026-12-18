import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:finance_tracker/controllers/finance_controller.dart';
import 'package:finance_tracker/main.dart';
import 'package:finance_tracker/models/finance_transaction.dart';

void main() {
  setUp(() {
    Get.put(FinanceController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('dashboard displays totals and reflects transaction changes',
      (tester) async {
    await tester.pumpWidget(const FinanceTrackerApp());

    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('Spending activity'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('By category'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('By category'), findsOneWidget);

    final controller = Get.find<FinanceController>();
    final startingIncome = controller.totalIncome;
    final transaction = FinanceTransaction(
      id: 'test-income',
      title: 'Test income',
      amount: 125,
      category: 'Freelance',
      date: DateTime.now(),
      type: TransactionType.income,
    );
    controller.addTransaction(transaction);
    await tester.pump();
    expect(controller.totalIncome, startingIncome + 125);

    controller.updateTransaction(
      FinanceTransaction(
        id: transaction.id,
        title: transaction.title,
        amount: 200,
        category: transaction.category,
        date: transaction.date,
        type: transaction.type,
      ),
    );
    expect(controller.totalIncome, startingIncome + 200);

    controller.deleteTransaction(transaction.id);
    expect(controller.totalIncome, startingIncome);
  });
}
