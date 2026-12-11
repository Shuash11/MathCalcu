import 'package:material_ui/material_ui.dart';
import 'package:calculus_system/shared/widgets/responsive_text.dart';
import 'package:calculus_system/topics/calculus/finals/finals_theme.dart';

class LimitsAnswerCard extends StatelessWidget {
  final String problemNotation;
  final String resultString;
  final bool hasError;
  final String? errorMessage;
  final VoidCallback onTap;

  const LimitsAnswerCard({
    super.key,
    required this.problemNotation,
    required this.resultString,
    this.hasError = false,
    this.errorMessage,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'View limit solution steps',
      button: true,
      child: GestureDetector(
        onTap: hasError ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: hasError
                ? LinearGradient(
                    colors: [
                      FinalsTheme.dangerFor(context).withValues(alpha: 0.1),
                      FinalsTheme.dangerFor(context).withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : FinalsTheme.cardGlowFor(context, hovered: true),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasError
                  ? FinalsTheme.dangerFor(context).withValues(alpha: 0.3)
                  : FinalsTheme.primaryFor(context).withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: hasError
                    ? FinalsTheme.dangerFor(context).withValues(alpha: 0.1)
                    : FinalsTheme.primaryFor(context).withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      hasError ? 'Error Occurred' : 'Limit Result',
                      style: FinalsTheme.labelStyle(context).copyWith(
                        color: hasError ? FinalsTheme.dangerFor(context) : null,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!hasError)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: FinalsTheme.primaryFor(context)
                            .withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: FinalsTheme.primaryFor(context),
                        size: 18,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (hasError)
                Text(
                  errorMessage ?? 'Invalid input or evaluation error.',
                  style: FinalsTheme.subtitleStyle(context)
                      .copyWith(color: FinalsTheme.dangerFor(context)),
                )
              else ...[
                Text(
                  problemNotation,
                  style: FinalsTheme.subtitleStyle(context)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: FinalsTheme.surface(context).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "= $resultString",
                    style: FinalsTheme.titleStyle(context).copyWith(
                      fontSize: 22,
                      color: FinalsTheme.primaryFor(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: ResponsiveText(
                    '',
                    style: FinalsTheme.labelStyle(context)
                        .copyWith(fontSize: 9, letterSpacing: 0.5),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
