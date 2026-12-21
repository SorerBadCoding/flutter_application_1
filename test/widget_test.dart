import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/history_screen.dart';
import 'package:flutter_application_1/theme.dart';

void main() {
  testWidgets('App starts with the splash screen', (tester) async {
    await tester.pumpWidget(const BankApp());
    expect(find.text(appName), findsOneWidget);
    // Let the splash timer finish so the test ends cleanly.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('History search shows "No transactions found"', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HistoryScreen()));
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('No transactions found'), findsOneWidget);
  });
}
