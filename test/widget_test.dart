import 'package:flutter_test/flutter_test.dart';

import 'package:budgetgo/app/budget_go_app.dart';

void main() {
  testWidgets('Splash shows BudgetGo, then Home appears', (tester) async {
    await tester.pumpWidget(const BudgetGoApp());

    expect(find.text('BudgetGo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Traveller!'), findsOneWidget);
  });
}
