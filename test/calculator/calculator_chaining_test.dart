// B002 regression: after `1+1=2`, pressing `+3=` must continue from the
// previous answer (Ans) instead of clearing the expression and erroring.
// Also covers Ans inserting a plain number (never the fraction display
// form), digit-after-= starting fresh, and error recovery via ⌫.
import 'package:calculus_system/calculator/calculator_engine.dart';
import 'package:calculus_system/calculator/calculator_screen.dart';
import 'package:calculus_system/calculator/calculator_state.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

CalculatorState _pressAll(List<String> tokens) {
  final state = CalculatorState();
  for (final t in tokens) {
    state.press(t);
  }
  return state;
}

void main() {
  group('CalculatorState chaining (B002)', () {
    test('1+1=2 then +3= gives 5 (operator continues from Ans)', () {
      final s = _pressAll(['1', '+', '1', '=', '+', '3', '=']);
      expect(s.result, '5');
      expect(s.hasError, isFalse);
      expect(s.history, '2+3');
    });

    test('chaining works repeatedly', () {
      final s = _pressAll([
        '1',
        '+',
        '1',
        '=',
        '+',
        '3',
        '=',
        '×',
        '2',
        '=',
        '−',
        '4',
        '=',
      ]);
      expect(s.result, '6');
    });

    test('digit after = starts a fresh entry', () {
      final s = _pressAll(['1', '+', '1', '=', '7', '=']);
      expect(s.history, '7');
      expect(s.result, '7');
    });

    test('Ans inserts the plain numeric value, not the fraction form', () {
      // 1/2 displays as a fraction; Ans must insert 0.5 so ×4 evaluates.
      final s = _pressAll(['1', '/', '2', '=', 'C', 'Ans', '×', '4', '=']);
      expect(s.result, '2');
      expect(s.hasError, isFalse);
    });

    test('Ans right after = keeps the answer as the expression', () {
      final s = _pressAll(['2', '+', '3', '=', 'Ans', '+', '1', '=']);
      expect(s.result, '6');
    });

    test('negative Ans chains correctly', () {
      final s = _pressAll(['1', '−', '4', '=', '+', '1', '=']);
      expect(s.result, '-2');
    });

    test('error preserves the expression; typing the operand fixes it', () {
      final s = _pressAll(['2', '+', '=']);
      expect(s.hasError, isTrue);
      expect(s.expression, '2+');
      s.press('3');
      expect(s.expression, '2+3');
      s.press('=');
      expect(s.result, '5');
      expect(s.hasError, isFalse);
    });

    test('backspace after = restores the evaluated expression', () {
      final s = _pressAll(['1', '+', '1', '=']);
      expect(s.expression, '2');
      s.press('⌫');
      expect(s.expression, '1+1');
      expect(s.showResult, isFalse);
    });

    test('= on empty expression is a no-op, not an error', () {
      final s = _pressAll(['=']);
      expect(s.hasError, isFalse);
      expect(s.expression, '');
    });

    test('repeated = re-evaluates the Ans value safely', () {
      final s = _pressAll(['4', '×', '5', '=', '=']);
      expect(s.result, '20');
    });

    test('Ans before any calculation does nothing', () {
      final s = _pressAll(['Ans', '1', '=']);
      expect(s.result, '1');
    });
  });

  group('CalculatorEngine.formatPlain', () {
    test('integers and decimals, never fractions', () {
      expect(CalculatorEngine.formatPlain(2), '2');
      expect(CalculatorEngine.formatPlain(0.5), '0.5');
      expect(CalculatorEngine.formatPlain(-3), '-3');
      expect(CalculatorEngine.formatPlain(1 / 3), '0.3333333333');
    });
  });

  group('CalculatorScreen widget chaining', () {
    testWidgets('tapping 1+1= then +3= shows = 5', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: ThemeProvider(),
          child: const MaterialApp(home: CalculatorScreen()),
        ),
      );

      Future<void> tapKey(String label) async {
        await tester.tap(find.text(label));
        await tester.pump();
      }

      await tapKey('1');
      await tapKey('+');
      await tapKey('1');
      await tapKey('=');
      expect(find.text('= 2'), findsOneWidget);

      await tapKey('+');
      await tapKey('3');
      await tapKey('=');
      expect(find.text('= 5'), findsOneWidget);
      expect(find.text('= Error'), findsNothing);
    });
  });
}
