import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';

class RadiusResultCard extends StatelessWidget {
  const RadiusResultCard({super.key, required this.formattedRadius});

  /// Pre-formatted radius string from [RadiusResult.formattedRadius].
  final String formattedRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.watch<ThemeProvider>().textPrimary.withValues(alpha: 0.2),
            context.watch<ThemeProvider>().textPrimary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.watch<ThemeProvider>().textPrimary.withValues(
            alpha: 0.3,
          ),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            'RADIUS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.watch<ThemeProvider>().textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'r = ',
                style: TextStyle(
                  fontSize: 20,
                  color: context
                      .watch<ThemeProvider>()
                      .textSecondary
                      .withValues(alpha: 0.8),
                ),
              ),
              Text(
                formattedRadius,
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: context.watch<ThemeProvider>().textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
