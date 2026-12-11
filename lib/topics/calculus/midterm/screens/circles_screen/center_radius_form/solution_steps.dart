import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:calculus_system/topics/calculus/midterm/solvers/circles_solver/center_radius_solver.dart';
import 'package:material_ui/material_ui.dart';

import 'step_tile.dart';

class SolutionSteps extends StatelessWidget {
  final List<SolverStep> steps;

  const SolutionSteps({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Solution',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.watch<ThemeProvider>().textPrimary.withValues(
              alpha: 0.9,
            ),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 14),
        ...List.generate(
          steps.length,
          (i) =>
              StepTile(step: steps[i], index: i, isLast: i == steps.length - 1),
        ),
      ],
    );
  }
}
