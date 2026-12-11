import 'dart:math';

import 'package:calculus_system/theme/theme_provider.dart';
import 'package:calculus_system/shared/widgets/responsive_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../cards/inequalities/absolute_card.dart';
import '../../cards/inequalities/continued_card.dart';
import '../../cards/inequalities/linear_card.dart';
import '../../cards/inequalities/quadratic_card.dart';
import '../../cards/inequalities/rational_card.dart';
import '../../cards/inequalities/radical_card.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:calculus_system/shared/widgets/accent_glow.dart';

class InequalityCardPickerScreen extends StatelessWidget {
  const InequalityCardPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: theme.surface,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: _AmbientOrb(
              color: context.watch<ThemeProvider>().textPrimary.withValues(
                alpha: 0.12,
              ),
              size: 260,
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: _AmbientOrb(
              color: context.watch<ThemeProvider>().textPrimary.withValues(
                alpha: 0.10,
              ),
              size: 200,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AccentGlow.iconHalo(
                          context,
                          child: IconButton(
                            onPressed: () => context.go('/'),
                            tooltip: 'Back',
                            icon: Icon(
                              Icons.arrow_back_ios_rounded,
                              size: 16,
                              color: theme.accentColor,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: theme.accentColor.withValues(
                                alpha: 0.12,
                              ),
                              foregroundColor: theme.accentColor,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(44, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: theme.accentColor.withValues(
                                    alpha: 0.40,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const _PickerHeader(),
                    const SizedBox(height: 20),
                    _divider(context),
                    const SizedBox(height: 20),

                    // ── Cards wired in from their own files ──
                    const LinearCard(),
                    const SizedBox(height: 12),
                    const AbsoluteCard(),
                    const SizedBox(height: 12),
                    const ContinuedCard(),
                    const SizedBox(height: 12),
                    const RationalCard(),
                    const SizedBox(height: 12),
                    const QuadraticCard(),
                    const SizedBox(height: 12),
                    const RadicalCard(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // B016: divider gradient from token (was fixed #101018 alphas).
  Widget _divider(BuildContext context) => Container(
    height: 1,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.transparent,
          context.watch<ThemeProvider>().textPrimary.withValues(alpha: 0.3),
          context.watch<ThemeProvider>().textPrimary.withValues(alpha: 0.2),
          Colors.transparent,
        ],
      ),
    ),
  );
}

// ── Header ────────────────────────────────────────────────────────────────────

class _PickerHeader extends StatelessWidget {
  const _PickerHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _OrbitBadge(),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveText(
              'Inequality Solvers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.watch<ThemeProvider>().textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            ResponsiveText(
              'Select a module to explore',
              style: TextStyle(
                fontSize: 12,
                color: context.watch<ThemeProvider>().textSecondary,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: context.watch<ThemeProvider>().textPrimary.withValues(
              alpha: 0.08,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.watch<ThemeProvider>().textPrimary.withValues(
                alpha: 0.25,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dot(context.watch<ThemeProvider>().textPrimary),
              const SizedBox(width: 4),
              _dot(context.watch<ThemeProvider>().textPrimary),
              const SizedBox(width: 4),
              _dot(context.watch<ThemeProvider>().textPrimary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dot(Color c) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(
      color: c,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: c.withValues(alpha: 0.6),
          blurRadius: 4,
          spreadRadius: 1,
        ),
      ],
    ),
  );
}

// ── Orbit Badge ───────────────────────────────────────────────────────────────

class _OrbitBadge extends StatefulWidget {
  @override
  State<_OrbitBadge> createState() => _OrbitBadgeState();
}

class _OrbitBadgeState extends State<_OrbitBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => CustomPaint(
              size: const Size(52, 52),
              painter: _OrbitRingPainter(
                progress: _ctrl.value,
                color: context.watch<ThemeProvider>().textPrimary,
              ),
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.4,
                ),
                width: 1.5,
              ),
              gradient: RadialGradient(
                colors: [
                  context.watch<ThemeProvider>().textPrimary.withValues(
                    alpha: 0.25,
                  ),
                  context.watch<ThemeProvider>().textPrimary.withValues(
                    alpha: 0.08,
                  ),
                ],
              ),
            ),
            child: Icon(
              Icons.code_rounded,
              color: context.watch<ThemeProvider>().textPrimary,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitRingPainter extends CustomPainter {
  final double progress;

  /// B016: ring/dot color from tokens (was fixed #101018 — invisible ring
  /// in dark mode).
  final Color color;

  const _OrbitRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final angle = progress * 2 * pi;
    final dot = Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );
    canvas.drawCircle(dot, 5, Paint()..color = color.withValues(alpha: 0.3));
    canvas.drawCircle(dot, 2.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _OrbitRingPainter old) =>
      progress != old.progress || color != old.color;
}

// ── Ambient Orb ───────────────────────────────────────────────────────────────

class _AmbientOrb extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientOrb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}
