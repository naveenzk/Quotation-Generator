import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quotation_generator/core/theme/app_theme.dart';

void main() {
  Widget app(ThemeData theme) => MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              const Text('hello'),
              Card(child: const Text('card')),
              FilledButton(onPressed: () {}, child: const Text('save')),
              OutlinedButton(onPressed: () {}, child: const Text('cancel')),
              const TextField(
                  decoration: InputDecoration(labelText: 'Field')),
            ],
          ),
        ),
      );

  testWidgets('AppTheme.light() builds and renders core widgets',
      (tester) async {
    await tester.pumpWidget(app(AppTheme.light()));
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('AppTheme.dark() builds and renders core widgets',
      (tester) async {
    await tester.pumpWidget(app(AppTheme.dark()));
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
  });
}
