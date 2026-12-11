import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
// lib/Screens/SubScreens/header_bar.dart
import 'package:material_ui/material_ui.dart';

class CenterHeaderBar extends StatelessWidget {
  const CenterHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.watch<ThemeProvider>().textPrimary.withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.3,
                ),
              ),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: context.watch<ThemeProvider>().textPrimary,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.watch<ThemeProvider>().textPrimary,
                context.watch<ThemeProvider>().textPrimary,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.adjust_rounded,
            color: context.watch<ThemeProvider>().surface,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Finding the Center',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: context.watch<ThemeProvider>().textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Midpoint formula method',
                style: TextStyle(
                  fontSize: 13,
                  color: context.watch<ThemeProvider>().textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
