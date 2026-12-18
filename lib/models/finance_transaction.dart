// ignore: deprecated_member_use
import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class FinanceTransaction {
  FinanceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.type,
  });

  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final TransactionType type;

  bool get isIncome => type == TransactionType.income;
}

const expenseCategories = <String>[
  'Food',
  'Transport',
  'Shopping',
  'Bills',
  'Health',
  'Entertainment',
  'Other',
];

const incomeCategories = <String>[
  'Salary',
  'Freelance',
  'Investment',
  'Other',
];

IconData categoryIcon(String category) => switch (category) {
  'Food' => Icons.restaurant_rounded,
  'Transport' => Icons.directions_car_rounded,
  'Shopping' => Icons.shopping_bag_rounded,
  'Bills' => Icons.receipt_long_rounded,
  'Health' => Icons.favorite_rounded,
  'Entertainment' => Icons.movie_rounded,
  'Salary' => Icons.account_balance_wallet_rounded,
  'Freelance' => Icons.laptop_mac_rounded,
  'Investment' => Icons.trending_up_rounded,
  _ => Icons.category_rounded,
};
