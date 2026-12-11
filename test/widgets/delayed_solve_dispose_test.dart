// Rescan iter20 regression: derivatives/limits screens await a 400ms
// UI-feel delay before setState. Disposing mid-delay (user navigates back)
// must not crash with setState-after-dispose.
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:calculus_system/topics/calculus/finals/screens/derivatives_screen/derivatives_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> _pumpDerivatives(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: ThemeProvider(),
      child: const MaterialApp(home: Scaffold(body: DerivativeScreen())),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('disposing during the 400ms solve delay does not crash', (
    tester,
  ) async {
    await _pumpDerivatives(tester);

    await tester.enterText(find.byType(TextField).first, 'x^2 + 3*x');
    await tester.tap(find.text('Solve'));
    await tester.pump(); // delay timer now pending

    // Navigate away (dispose the screen) mid-delay.
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox.shrink())),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
