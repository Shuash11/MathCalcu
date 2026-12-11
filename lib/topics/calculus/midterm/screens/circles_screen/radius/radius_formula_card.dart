import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';

class RadiusFormulaCard extends StatelessWidget {
  const RadiusFormulaCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: context.watch<ThemeProvider>().textPrimary.withValues(
          alpha: 0.08,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.watch<ThemeProvider>().textPrimary.withValues(
            alpha: 0.3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.functions_rounded,
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.8,
                ),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Formula',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.watch<ThemeProvider>().textPrimary.withValues(
                    alpha: 0.8,
                  ),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Math.tex(
            r'r = \sqrt{(x - h)^2 + (y - k)^2}',
            textStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.watch<ThemeProvider>().textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            r'(x, y) = point on the circle     (h, k) = center',
            style: TextStyle(
              fontSize: 12,
              color: context.watch<ThemeProvider>().textSecondary.withValues(
                alpha: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
