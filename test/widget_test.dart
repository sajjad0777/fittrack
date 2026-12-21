import 'package:fittrack/operations/bmi_calculator.dart';
import 'package:fittrack/operations/calorie_calculator_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: page));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('BMI calculator', () {
    testWidgets('computes BMI and category', (tester) async {
      await _pumpPage(tester, const BmiCalculatorPage());

      // Fields are height (cm) then weight (kg).
      await tester.enterText(find.byType(TextField).at(0), '175');
      await tester.enterText(find.byType(TextField).at(1), '70');
      await _tapText(tester, 'Calculate BMI');

      // 70 / 1.75^2 = 22.86
      expect(find.text('22.9'), findsOneWidget);
      // Shown as the result label (and again in the scale legend).
      expect(find.text('Normal Weight'), findsWidgets);
    });

    testWidgets('rejects invalid input', (tester) async {
      await _pumpPage(tester, const BmiCalculatorPage());

      await tester.enterText(find.byType(TextField).at(0), '0');
      await tester.enterText(find.byType(TextField).at(1), '70');
      await _tapText(tester, 'Calculate BMI');

      expect(find.text('Please enter valid height and weight.'),
          findsOneWidget);
    });
  });

  group('Calorie calculator', () {
    testWidgets('computes maintenance calories (Mifflin-St Jeor)',
        (tester) async {
      await _pumpPage(tester, const CalorieCalculatorPage());

      // Fields are weight (kg), height (cm), age.
      await tester.enterText(find.byType(TextField).at(0), '70');
      await tester.enterText(find.byType(TextField).at(1), '175');
      await tester.enterText(find.byType(TextField).at(2), '30');
      await _tapText(tester, 'Calculate Calories');

      // BMR = 700 + 1093.75 - 150 + 5 = 1648.75; x1.55 = 2555.6
      expect(find.text('1649 kcal'), findsOneWidget);
      expect(find.text('2556 kcal'), findsWidgets);
    });

    testWidgets('rejects non-positive values', (tester) async {
      await _pumpPage(tester, const CalorieCalculatorPage());

      await tester.enterText(find.byType(TextField).at(0), '-70');
      await tester.enterText(find.byType(TextField).at(1), '175');
      await tester.enterText(find.byType(TextField).at(2), '30');
      await _tapText(tester, 'Calculate Calories');

      expect(find.text('Please enter valid weight, height and age.'),
          findsOneWidget);
    });
  });
}
