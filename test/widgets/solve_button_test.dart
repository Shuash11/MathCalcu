// B003: one uniform Solve button hierarchy for midterm + finals.
// Pins the canonical label/height, tap callback, disabled and loading states.
import 'package:calculus_system/shared/widgets/solve_button.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Widget _host(Widget child) {
  return ChangeNotifierProvider.value(
    value: ThemeProvider(),
    child: MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('SolveButton (B003 uniform CTA)', () {
    testWidgets('shows Solve at height 52 and fires onPressed once', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(_host(SolveButton(onPressed: () => taps++)));

      expect(find.text('Solve'), findsOneWidget);
      final size = tester.getSize(find.byType(SolveButton));
      expect(size.height, 52);

      await tester.tap(find.text('Solve'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('loading state shows a spinner and does not fire', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(SolveButton(onPressed: () => taps++, isLoading: true)),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Solve'), findsNothing);
      await tester.tap(find.byType(SolveButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('SolveIconButton is 48x48 and fires onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(SolveIconButton(onPressed: () => taps++)));

      final size = tester.getSize(find.byType(SolveIconButton));
      expect(size.width, 48);
      expect(size.height, 48);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('disabled (null onPressed) does not fire', (tester) async {
      await tester.pumpWidget(_host(const SolveButton(onPressed: null)));

      expect(find.text('Solve'), findsOneWidget);
      // Tapping a disabled button is a harmless no-op (no callback exists).
      await tester.tap(find.text('Solve'));
      await tester.pump();
      expect(find.text('Solve'), findsOneWidget);
    });
  });
}
