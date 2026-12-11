import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final card = themeProvider.card;
    final textMuted = themeProvider.textSecondary;

    final surface = themeProvider.surface;
    // Bar destinations skip the Topics branch (index 1): the dashboard
    // Topics list already covers it, so a Topics tab would be redundant.
    // Bar index -> shell branch index; Topics branch keeps Home lit.
    const branchForBar = [0, 2, 3, 4];
    final currentBranch = navigationShell.currentIndex;
    final barIndex = currentBranch <= 1 ? 0 : currentBranch - 1;
    // Monochrome inverted pill (dashboard style): primary text colour as
    // the indicator, surface colour as the selected ink — adapts to both
    // themes with zero colour. Uniform icons, no glow.
    final indicator = themeProvider.textPrimary;
    final onIndicator = surface;

    return Scaffold(
      backgroundColor: surface,
      body: navigationShell,
      // Parent container (dashboard style): floating monochrome pill bar
      // with an inverted selected indicator, instead of a flat strip.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: indicator.withValues(alpha: 0.08)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.30),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  height: 64,
                  backgroundColor: Colors.transparent,
                  indicatorColor: indicator,
                  indicatorShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                  iconTheme: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return IconThemeData(color: onIndicator, size: 24);
                    }
                    return IconThemeData(color: textMuted, size: 24);
                  }),
                  labelTextStyle: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        // Label sits below/outside the indicator pill, so it
                        // takes the indicator colour itself (bright in dark
                        // mode) — onIndicator would vanish on the bar.
                        color: indicator,
                        letterSpacing: 0.2,
                      );
                    }
                    return TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: textMuted,
                      letterSpacing: 0.2,
                    );
                  }),
                ),
                child: NavigationBar(
                  selectedIndex: barIndex,
                  onDestinationSelected: (index) {
                    final branch = branchForBar[index];
                    navigationShell.goBranch(
                      branch,
                      initialLocation: branch == navigationShell.currentIndex,
                    );
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.sticky_note_2_outlined),
                      selectedIcon: Icon(Icons.sticky_note_2_rounded),
                      label: 'Notes',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calculate_outlined),
                      selectedIcon: Icon(Icons.calculate_rounded),
                      label: 'Calc',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings_rounded),
                      label: 'Settings',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
