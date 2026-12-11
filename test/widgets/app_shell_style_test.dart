import 'package:calculus_system/main.dart';
import 'package:calculus_system/theme/app_design.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  group('reference palette tokens (whole-app via shared hubs)', () {
    test('dark tokens: near-black navy + violet accent + teal brand', () {
      final theme = ThemeProvider()..toggleTheme();
      expect(theme.isDark, isTrue);
      expect(theme.surface, const Color(0xFF10101C));
      expect(theme.card, const Color(0xFF1B1B2C));
      expect(theme.accentColor, const Color(0xFFF5F5F7));
      expect(theme.brandPurple, const Color(0xFFF5F5F7));
      expect(theme.onBrandPurple, const Color(0xFF101018));
      expect(theme.brandTeal, const Color(0xFFA3A3B3));
    });

    test('light tokens: near-white + deep violet accent + dark teal brand', () {
      final theme = ThemeProvider();
      expect(theme.isLight, isTrue);
      expect(theme.surface, const Color(0xFFF6F6F9));
      expect(theme.card, const Color(0xFFFFFFFF));
      expect(theme.accentColor, const Color(0xFF101018));
      expect(theme.brandPurple, const Color(0xFF101018));
      expect(theme.brandTeal, const Color(0xFF5A5A66));
    });

    test('AppDesign.app carries the violet brand', () {
      expect(AppDesign.app.accent, const Color(0xFF101018));
      expect(AppDesign.app.accentLight, const Color(0xFF8E8E93));
    });

    test('AppTheme schemes match the token hubs', () {
      final dark = AppTheme.dark();
      expect(dark.scaffoldBackgroundColor, const Color(0xFF10101C));
      expect(dark.colorScheme.primary, const Color(0xFFF5F5F7));
      expect(dark.colorScheme.secondary, const Color(0xFF8E8E93));
      final light = AppTheme.light();
      expect(light.scaffoldBackgroundColor, const Color(0xFFF6F6F9));
      expect(light.colorScheme.primary, const Color(0xFF101018));
      expect(light.colorScheme.secondary, const Color(0xFF55555F));
    });
  });

  testWidgets('parent container is a floating pill bar over 4 destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: ThemeProvider(),
        child: const CalculusApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Four destinations (Topics tab removed as redundant with the
    // dashboard Topics list; labels scoped to the nav bar).
    for (final label in ['Home', 'Notes', 'Calc', 'Settings']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }

    // The NavigationBar sits inside a rounded-28 floating container.
    final containerFinder = find.ancestor(
      of: find.byType(NavigationBar),
      matching: find.byType(Container),
    );
    expect(containerFinder, findsWidgets);
    final decoration =
        tester.widget<Container>(containerFinder.first).decoration
            as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(28));

    // Monochrome inverted indicator (dashboard style, no brand colour):
    // light theme → near-black pill (textPrimary) with surface-coloured ink.
    final navTheme = tester.widget<NavigationBarTheme>(
      find.descendant(
        of: find.byType(Container),
        matching: find.byType(NavigationBarTheme),
      ),
    );
    expect(navTheme.data.indicatorColor, const Color(0xFF0C0C09));
    final selectedLabel = navTheme.data.labelTextStyle!.resolve({
      WidgetState.selected,
    });
    expect(selectedLabel!.color, const Color(0xFF0C0C09));

    // Tapping a destination still navigates branches (selected index moves).
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Topics'),
      ),
      findsNothing,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Notes'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    // Notes is bar index 1 (shell branch 2) now that Topics is removed.
    expect(bar.selectedIndex, 1);
  });
}
