import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
// lib/Screens/SubScreens/steps_section.dart
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:material_ui/material_ui.dart';

/// Step panel for the "Find the Center" solver.
///
/// When a per-line LaTeX view ([stepsLatex]) is supplied, each math line is
/// rendered through the LaTeX renderer (with horizontal safety and an explicit
/// readable fallback); otherwise it falls back to the pre-formatted monospace
/// [steps] string, so the string path stays working for any other consumer.
class CenterStepsSection extends StatelessWidget {
  final String? steps;

  /// Per-line LaTeX view of [steps] (KaTeX subset), aligned line-for-line with
  /// [steps] -- a blank entry renders as a vertical gap.
  final List<String>? stepsLatex;

  const CenterStepsSection({super.key, required this.steps, this.stepsLatex});

  // B012: was a static const with a hardcoded light-on-dark color; now
  // resolved from tokens at build time.
  static TextStyle _bodyStyle(BuildContext context) => TextStyle(
    fontSize: 13,
    color: context.watch<ThemeProvider>().textPrimary,
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    if (steps == null) return const SizedBox.shrink();
    final latex = stepsLatex;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.watch<ThemeProvider>().textPrimary.withValues(
          alpha: 0.07,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.watch<ThemeProvider>().textPrimary.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.list_alt_rounded,
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.8,
                ),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'SOLUTION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.watch<ThemeProvider>().textPrimary.withValues(
                    alpha: 0.8,
                  ),
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (latex != null && latex.isNotEmpty)
            ...latex.map((l) => _latexLine(context, l))
          else
            ...steps!.split('\n').map((l) => _plainLine(context, l)),
        ],
      ),
    );
  }

  /// One math line via [SelectableMath.tex] with horizontal safety and an
  /// explicit readable fallback (a plain text line -- never a red error box).
  Widget _latexLine(BuildContext context, String line) {
    if (line.trim().isEmpty) return const SizedBox(height: 12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableMath.tex(
          line,
          textStyle: _bodyStyle(context),
          onErrorFallback: (error) => Text(
            line,
            style: _bodyStyle(context).copyWith(fontFamily: 'monospace'),
          ),
        ),
      ),
    );
  }

  /// Legacy plain-text path: one monospace [Text] per line.
  Widget _plainLine(BuildContext context, String line) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      line,
      style: _bodyStyle(context).copyWith(fontFamily: 'monospace'),
    ),
  );
}
