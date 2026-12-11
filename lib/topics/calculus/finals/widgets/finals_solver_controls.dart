import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:calculus_system/shared/widgets/accent_glow.dart';
import 'package:calculus_system/shared/widgets/solve_button.dart';

/// Finals primary CTA. Delegates to the shared [SolveButton] so midterm and
/// finals use one identical solve hierarchy (label "Solve", height 52).
class FinalsSolverButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const FinalsSolverButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SolveButton(onPressed: onPressed, isLoading: isLoading);
  }
}

class FinalsVariableChip extends StatelessWidget {
  final String variable;
  final VoidCallback onTap;

  const FinalsVariableChip({
    super.key,
    required this.variable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Semantics(
      label: 'Insert variable $variable',
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: theme.accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.accentColor.withValues(alpha: 0.3)),
            boxShadow: [AccentGlow.soft(context)],
          ),
          child: Text(
            variable,
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: theme.accentColor,
            ),
          ),
        ),
      ),
    );
  }
}
