import 'package:calculus_system/shared/widgets/accessible_back_button.dart';
import 'package:calculus_system/shared/widgets/responsive_text.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Shared picker header (Midterm + Finals MUST look identical):
/// back row with accent bar, large title row, grey subtitle.
///
/// One component, two titles — change the look here and every picker
/// using it follows. Colours come only from [ThemeProvider] tokens
/// (monochrome): no glows, no shadows, no per-section palettes.
class PickerHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget icon;
  final String backTooltip;
  final EdgeInsetsGeometry padding;

  const PickerHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.backTooltip = 'Back',
    this.padding = const EdgeInsets.fromLTRB(28, 48, 28, 16),
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AccessibleBackButton(semanticLabel: backTooltip),
              // Accent bar (neutral, same in every picker)
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.textPrimary.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 12),
              Expanded(
                child: ResponsiveText(
                  title,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                    height: 1.1,
                    letterSpacing: -1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 60),
            child: Text(
              subtitle,
              style: TextStyle(fontSize: 15, color: theme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
