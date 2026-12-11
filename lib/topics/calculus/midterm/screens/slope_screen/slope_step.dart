import 'package:calculus_system/topics/calculus/midterm/solvers/slope_solver/slope_solver.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:provider/provider.dart';

class SlopeStepItem extends StatelessWidget {
  final int number;
  final SlopeStep step;
  final bool isFinal;
  final bool isLast;

  const SlopeStepItem({
    super.key,
    required this.number,
    required this.step,
    this.isFinal = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isFinal) return _FinalBox(step: step);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TimelineRail(number: number, isLast: isLast),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: context
                          .watch<ThemeProvider>()
                          .accentColor
                          .withValues(alpha: 0.6),
                      letterSpacing: 0.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.watch<ThemeProvider>().card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context
                            .watch<ThemeProvider>()
                            .accentColor
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectableMath.tex(
                        _convertToLatex(step.equation),
                        textStyle: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: context
                              .watch<ThemeProvider>()
                              .textPrimary
                              .withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _convertToLatex(String text) {
    String result = text;

    result = result.replaceAllMapped(
      RegExp(r'\(([^,]+),\s*([^)]+)\)'),
      (m) => r'\left(' + m.group(1)! + r',\,' + m.group(2)! + r'\right)',
    );

    result = result.replaceAll('??', '-');
    result = result.replaceAll('??', r'\times');
    result = result.replaceAll('?', r'\div');

    if (result.contains('=') && !result.contains(r'\=')) {
      if (result.contains(r'\implies') || result.contains(r'\rightarrow')) {
      } else {
        result = result.replaceAll(' = ', r' = ');
      }
    }

    if (result.contains('/') && !result.contains(r'\frac')) {
      final fractionMatch = RegExp(r'(\d+)/(\d+)').allMatches(result);
      for (final match in fractionMatch.toList().reversed) {
        final num = match.group(1)!;
        final den = match.group(2)!;
        result = result.replaceRange(
          match.start,
          match.end,
          '\\frac{$num}{$den}',
        );
      }
    }

    return result;
  }
}

class _TimelineRail extends StatelessWidget {
  final int number;
  final bool isLast;

  const _TimelineRail({required this.number, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.watch<ThemeProvider>().accentColor.withValues(
                alpha: 0.15,
              ),
              border: Border.all(
                color: context.watch<ThemeProvider>().accentColor,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: context.watch<ThemeProvider>().accentColor,
                ),
              ),
            ),
          ),
          if (!isLast)
            Expanded(
              child: Container(
                width: 1.5,
                color: context.watch<ThemeProvider>().accentColor.withValues(
                  alpha: 0.2,
                ),
                margin: const EdgeInsets.symmetric(vertical: 3),
              ),
            ),
        ],
      ),
    );
  }
}

class _FinalBox extends StatelessWidget {
  final SlopeStep step;

  const _FinalBox({required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.watch<ThemeProvider>().accentColor.withValues(alpha: 0.18),
            context.watch<ThemeProvider>().accentColor.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.watch<ThemeProvider>().accentColor.withValues(
            alpha: 0.4,
          ),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: context.watch<ThemeProvider>().accentColor.withValues(
                alpha: 0.15,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.watch<ThemeProvider>().accentColor.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
            child: Text(
              step.label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: context.watch<ThemeProvider>().accentColor,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              _convertToLatex(step.equation),
              textStyle: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: context.watch<ThemeProvider>().textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _convertToLatex(String text) {
    String result = text;

    result = result.replaceAllMapped(
      RegExp(r'\(([^,]+),\s*([^)]+)\)'),
      (m) => r'\left(' + m.group(1)! + r',\,' + m.group(2)! + r'\right)',
    );

    result = result.replaceAll('??', '-');
    result = result.replaceAll('??', r'\times');
    result = result.replaceAll('?', r'\div');

    if (result.contains('=') && !result.contains(r'\=')) {
      if (result.contains(r'\implies') || result.contains(r'\rightarrow')) {
      } else {
        result = result.replaceAll(' = ', r' = ');
      }
    }

    if (result.contains('/') && !result.contains(r'\frac')) {
      final fractionMatch = RegExp(r'(\d+)/(\d+)').allMatches(result);
      for (final match in fractionMatch.toList().reversed) {
        final num = match.group(1)!;
        final den = match.group(2)!;
        result = result.replaceRange(
          match.start,
          match.end,
          '\\frac{$num}{$den}',
        );
      }
    }

    return result;
  }
}
