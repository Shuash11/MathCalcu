// Rescan iter21: dark-mode rendering smoke over every registered route.
// Light-mode routing is covered by curriculum_routing_test; this pumps the
// same destinations under a dark ThemeProvider and asserts no exception
// (overflow/mode-blind color crashes) and no dead-end stub.
import 'package:calculus_system/app_router.dart';
import 'package:calculus_system/core/curriculum_registry.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:calculus_system/topics/calculus/finals/finals_module_registry.dart';
import 'package:calculus_system/topics/modmat/modmat_module_registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const {});
  });

  tearDown(() {
    AppRouter.router.go('/');
  });

  testWidgets('every registered route renders in dark mode', (tester) async {
    final theme = ThemeProvider()..toggleTheme();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: theme,
        child: MaterialApp.router(routerConfig: AppRouter.router),
      ),
    );
    await tester.pump();

    final routes = <String>{
      '/topics/calculus/midterm',
      '/topics/calculus/finals',
      '/topics/calculus/finals/limits',
      '/topics/calculus/finals/limits/substitution',
      '/topics/calculus/finals/limits/conjugate',
      '/topics/calculus/finals/limits/factoring',
      '/topics/calculus/finals/limits/lcd',
      '/topics/calculus/finals/limits/lhopital',
      '/inequalities',
      '/inequalities/strict',
      '/inequalities/absolute',
      '/inequalities/rational',
      '/slope',
      '/distance',
      '/midpoint',
      '/point-slope',
      '/slope-intercept-form',
      '/parallel-perpendicular',
      '/two-point-slope',
      '/circle',
      '/circle/finding-radius',
      '/circle/finding-center',
      '/circle/finding-center-radius',
      '/notes',
      '/calculator',
      '/settings',
      '/search',
      '/developers',
      for (final t in CurriculumRegistry.allTopics())
        if (t.solverAvailable) t.route,
      for (final m in FinalsModuleRegistry.modules) m.route,
      for (final m in ModmatModuleRegistry.foundationsModules) m.route,
      for (final m in ModmatModuleRegistry.advancedModules) m.route,
    }..removeWhere((r) => r.isEmpty);

    expect(routes.length, greaterThan(40));

    for (final route in routes) {
      AppRouter.router.go(route);
      // pump (not settle): several screens animate continuously.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(
        tester.takeException(),
        isNull,
        reason: 'dark-mode render threw at $route',
      );
      expect(
        find.text('Topic coming soon'),
        findsNothing,
        reason: 'dead-end stub at $route',
      );
    }
  });
}
