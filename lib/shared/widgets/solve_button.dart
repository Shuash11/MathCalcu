import 'package:calculus_system/shared/widgets/accent_glow.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Compact arrow submit used inside input fields (48x48 accent square).
/// Sibling of [SolveButton] for field-level submits; adopters that need
/// the old inset look wrap it in Padding(all: 6).
class SolveIconButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SolveIconButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Semantics(
      label: 'Submit',
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: onPressed,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.accentColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [AccentGlow.halo(context)],
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            color: theme.surface,
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// The one primary solve CTA for midterm + finals screens.
///
/// Uniform spec (previously 4+ variants): height 52, radius 14,
/// `accentColor` background with `surface` foreground (ThemeProvider tokens
/// only — no per-screen accent), halo shadow, calculate icon + "Solve"
/// label, press-scale feedback. Compact arrow submits inside input fields
/// are a separate affordance and do not use this widget.
class SolveButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const SolveButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  State<SolveButton> createState() => _SolveButtonState();
}

class _SolveButtonState extends State<SolveButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onPressed != null && !widget.isLoading;

    return Semantics(
      label: 'Solve',
      button: true,
      enabled: enabled,
      onTap: enabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed && !reduceMotion ? 0.97 : 1.0,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 100),
          child: Opacity(
            opacity: widget.onPressed == null ? 0.45 : 1.0,
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [AccentGlow.halo(context)],
              ),
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accentColor,
                  disabledBackgroundColor: theme.accentColor,
                  foregroundColor: theme.surface,
                  disabledForegroundColor: theme.surface,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                ),
                child: widget.isLoading
                    ? SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: theme.surface,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calculate_rounded,
                            size: 18,
                            color: theme.surface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Solve',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: theme.surface,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
