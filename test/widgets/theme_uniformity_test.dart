// B006 smoke: finals and midterm solver screens render without exception
// in both light and dark token modes (statics removed in favour of
// ThemeProvider-derived FinalsTheme accessors).
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:calculus_system/topics/calculus/finals/screens/slope_using_derivatives_screen/slope_solver_screen.dart';
import 'package:calculus_system/topics/calculus/midterm/screens/circles_screen/center/center_screen.dart';
import 'package:calculus_system/topics/calculus/midterm/graph/slope_graph/slopegraph.dart';
import 'package:calculus_system/topics/calculus/midterm/screens/circles_screen/radius/radiusui.dart';
import 'package:calculus_system/topics/calculus/midterm/screens/pointslope_screen/pointslopescreen.dart';
import 'package:calculus_system/topics/calculus/midterm/solvers/slope_solver/slope_solver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child, {required bool dark}) {
  final theme = ThemeProvider();
  if (dark) theme.toggleTheme();
  return ChangeNotifierProvider.value(
    value: theme,
    // Scaffold supplies the Material ancestor solver screens' TextFields
    // require (same harness as test/a11y/step_list_and_finals_test.dart).
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const {});
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    void useTallViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets('finals slope screen renders in $mode mode', (tester) async {
      useTallViewport(tester);
      await tester.pumpWidget(_wrap(const SlopeSolverScreen(), dark: dark));
      await tester.pumpAndSettle();
      expect(find.byType(SlopeSolverScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // B012: circles screens were dark-slate in both modes; they must now
    // render from tokens without exception in light and dark.
    testWidgets('circles center screen renders in $mode mode', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(const FindingCenterScreen(), dark: dark));
      await tester.pump();
      expect(find.byType(FindingCenterScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('circles radius screen renders in $mode mode', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(const FindingRadiusScreen(), dark: dark));
      await tester.pump();
      expect(find.byType(FindingRadiusScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // B015: slope graph painter colors derive from labelColor token —
    // renders (grid/labels visible by construction) in both modes.
    testWidgets('slope graph screen renders in $mode mode', (tester) async {
      useTallViewport(tester);
      final result = SlopeSolver.solve(0, 1, 2, 5);
      await tester.pumpWidget(
        _wrap(SlopeGraphScreen(result1: result), dark: dark),
      );
      await tester.pump();
      expect(find.byType(SlopeGraphScreen), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('midterm point-slope screen renders in $mode mode', (
      tester,
    ) async {
      // Default viewport + pump (not settle): same harness as
      // cycle10_pointslope_error_banner_test; this screen animates
      // continuously, so pumpAndSettle would time out. Reset the view
      // explicitly: the finals test's tall viewport otherwise leaks in.
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(const PointSlopeScreen(), dark: dark));
      await tester.pump();
      expect(find.byType(PointSlopeScreen), findsOneWidget);
      expect(find.text('Solve'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
