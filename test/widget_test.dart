import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:budgetgo/app/budget_go_app.dart';
import 'package:budgetgo/state/app_state.dart';

Future<Widget> _buildApp() async {
  SharedPreferences.setMockInitialValues({});
  final state = await AppState.load();
  return ChangeNotifierProvider<AppState>.value(
    value: state,
    child: const BudgetGoApp(),
  );
}

void main() {
  testWidgets('Splash shows BudgetGo, then Home appears', (tester) async {
    await tester.pumpWidget(await _buildApp());

    expect(find.text('BudgetGo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Traveller!'), findsOneWidget);
    expect(find.text('Find My Trip'), findsOneWidget);
  });

  testWidgets('Bottom navigation opens every tab', (tester) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Explore trips'), findsOneWidget);

    await tester.tap(find.text('Bookings').last);
    await tester.pumpAndSettle();
    expect(find.text('My bookings'), findsOneWidget);

    await tester.tap(find.text('Expenses').last);
    await tester.pumpAndSettle();
    expect(find.text('Nothing to track yet'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('My profile'), findsOneWidget);
  });
}
