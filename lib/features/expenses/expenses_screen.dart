import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Travel Expenses',
      subtitle: 'Track your planned and actual travel spending.',
      icon: Icons.account_balance_wallet,
    );
  }
}
