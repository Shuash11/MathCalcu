import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
// lib/Screens/SubScreens/result_section.dart

import 'package:calculus_system/topics/calculus/midterm/solvers/circles_solver/center_solver.dart';
import 'package:material_ui/material_ui.dart';

class CenterResultSection extends StatelessWidget {
  final CenterResult? result;

  const CenterResultSection({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    if (result == null) return const SizedBox.shrink();

    final h = result!.h;
    final k = result!.k;
    final showHApprox = !h.isWhole;
    final showKApprox = !k.isWhole;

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
            'CENTER',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.watch<ThemeProvider>().textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),

          // Exact form: C ( 7/2 , 5 )
          Text(
            'C ( ${result!.hExact}, ${result!.kExact} )',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: context.watch<ThemeProvider>().textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // Approximations when not whole numbers
          if (showHApprox || showKApprox)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showHApprox) ...[
                    Text(
                      'h ?ˆ ${result!.hApprox}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.watch<ThemeProvider>().textSecondary,
                      ),
                    ),
                    if (showKApprox)
                      Text(
                        '    ',
                        style: TextStyle(
                          color: context.watch<ThemeProvider>().textSecondary,
                        ),
                      ),
                  ],
                  if (showKApprox)
                    Text(
                      'k ?ˆ ${result!.kApprox}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.watch<ThemeProvider>().textSecondary,
                      ),
                    ),
                ],
              ),
            ),

          // If both are whole, show simple equals
          if (!showHApprox && !showKApprox)
            Text(
              'h = ${result!.hExact}     k = ${result!.kExact}',
              style: TextStyle(
                fontSize: 14,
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
