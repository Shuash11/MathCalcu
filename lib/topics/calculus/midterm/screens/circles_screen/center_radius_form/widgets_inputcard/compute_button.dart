import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GradientComputeButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const GradientComputeButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, context.watch<ThemeProvider>().textPrimary],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            // B012: surface token contrasts the accent/textPrimary gradient
            // in both modes (was fixed white).
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.watch<ThemeProvider>().surface,
            ),
          ),
        ),
      ),
    );
  }
}
