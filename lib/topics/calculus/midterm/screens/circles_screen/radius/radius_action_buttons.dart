import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RadiusActionButtons extends StatelessWidget {
  const RadiusActionButtons({
    super.key,
    required this.onClear,
    required this.onCalculate,
  });

  final VoidCallback onClear;
  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    // B012: token colors (was fixed #101018 + white, unreadable in dark mode).
    final theme = context.watch<ThemeProvider>();
    return Row(
      children: [
        // Clear button
        Expanded(
          child: GestureDetector(
            onTap: onClear,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: theme.textPrimary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.textPrimary.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Calculate button
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: onCalculate,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: theme.accentColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: theme.accentColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Calculate Radius',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.surface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
