import 'package:calculus_system/shared/widgets/accent_glow.dart';
import 'package:calculus_system/shared/widgets/responsive_text.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'calculator_state.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  /// Key-press logic (Ans chaining, error recovery) lives in the pure
  /// [CalculatorState]; this widget only renders it and forwards taps.
  final CalculatorState _state = CalculatorState();

  void _onButtonTap(String value) {
    setState(() => _state.press(value));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: ResponsiveText(
          'Calculator',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Dynamic spacing: 2px (small), 3px (medium), 4px (large)
            final double buttonSpacing = constraints.maxHeight < 600
                ? 2.0
                : constraints.maxHeight < 700
                ? 3.0
                : 4.0;

            // Budget: outer column spacers (8 top/mid/bottom) come off the
            // top; the button grid flexes (Expanded rows below) so short
            // bodies (app-shell nav, landscape) can never overflow — the
            // previous fixed-height grid with a 44px min clamp overflowed
            // by 32px at shell-body heights (rescan iter21).
            const double spacersTotal = 24.0; // 8 top + 8 mid + 8 bottom
            final double spacingTotal = 7 * buttonSpacing;
            final double availableForContent =
                constraints.maxHeight - spacersTotal - spacingTotal;

            // Display takes ~22%, clamped 50-160px (lower min for tiny test screens)
            final double displayHeight = (availableForContent * 0.22).clamp(
              50.0,
              160.0,
            );

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Display - use explicit height
                  SizedBox(
                    height: displayHeight,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: (displayHeight * 0.1).clamp(6.0, 20.0),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: [
                            theme.card.withValues(alpha: 0.90),
                            theme.card.withValues(alpha: 0.80),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: theme.accentColor.withValues(alpha: 0.15),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.accentColor.withValues(alpha: 0.10),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: displayHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (_state.history.isNotEmpty) ...[
                              ResponsiveText(
                                _state.history,
                                style: TextStyle(
                                  fontSize: (displayHeight * 0.1).clamp(
                                    8.0,
                                    12.0,
                                  ),
                                  color: theme.textSecondary,
                                ),
                              ),
                              SizedBox(
                                height: (displayHeight * 0.03).clamp(1.0, 4.0),
                              ),
                            ],
                            ResponsiveText(
                              _state.expression.isEmpty
                                  ? '0'
                                  : _state.expression,
                              style: TextStyle(
                                fontSize: (displayHeight * 0.22).clamp(
                                  14.0,
                                  24.0,
                                ),
                                fontWeight: FontWeight.w600,
                                color: theme.textPrimary,
                              ),
                            ),
                            if (_state.showResult) ...[
                              SizedBox(
                                height: (displayHeight * 0.03).clamp(1.0, 4.0),
                              ),
                              ResponsiveText(
                                '= ${_state.result}',
                                style: TextStyle(
                                  fontSize: (displayHeight * 0.15).clamp(
                                    10.0,
                                    16.0,
                                  ),
                                  fontWeight: FontWeight.w400,
                                  color: _state.result == 'Error'
                                      ? theme.errorColor
                                      : theme.accentColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Button grid flexes to the remaining height (never
                  // overflows on short screens; rows size to available).
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _buildButtonRow(
                            ['C', '(', ')', '⌫'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['7', '8', '9', '\u00D7'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['4', '5', '6', '\u2212'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['1', '2', '3', '\u221B'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['0', '.', 'Ans', '+'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['sin', 'cos', 'tan', '^'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['log', 'ln', '\u221A', '='],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                        SizedBox(height: buttonSpacing),
                        Expanded(
                          child: _buildButtonRow(
                            ['\u03C0', 'e', '%', '!'],
                            theme,
                            buttonSpacing,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildButtonRow(
    List<String> buttons,
    ThemeProvider theme,
    double spacing,
  ) {
    return Row(
      children: buttons.map((btn) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing / 2),
            child: _buildButton(btn, theme),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildButton(String value, ThemeProvider theme) {
    final isOperator = ['+', '\u00D7', '\u2212', '\u221B', '='].contains(value);
    final isSpecial = ['C', '⌫', 'Ans'].contains(value);
    final isFunction = [
      'sin',
      'cos',
      'tan',
      'log',
      'ln',
      '\u221A',
    ].contains(value);
    final isConstant = ['\u03C0', 'e'].contains(value);

    Color bgColor;
    Color textColor;
    double fontSize = 20;
    FontWeight fontWeight = FontWeight.w500;

    if (value == '=') {
      bgColor = theme.accentColor;
      textColor = theme.surface;
      fontWeight = FontWeight.w700;
    } else if (isOperator) {
      bgColor = theme.accentColor.withValues(alpha: 0.15);
      textColor = theme.accentColor;
      fontWeight = FontWeight.w600;
    } else if (isSpecial) {
      bgColor = theme.errorColor.withValues(alpha: 0.15);
      textColor = theme.errorColor;
    } else if (isFunction || isConstant) {
      bgColor = theme.cardSecondary;
      textColor = theme.textPrimary;
      fontSize = 16;
    } else {
      bgColor = theme.card;
      textColor = theme.textPrimary;
    }

    void activate() {
      HapticFeedback.lightImpact();
      String insert = value;
      if (value == 'sin' ||
          value == 'cos' ||
          value == 'tan' ||
          value == 'log' ||
          value == 'ln' ||
          value == '\u221A') {
        insert = '$value(';
      } else if (value == '!') {
        insert = '!';
      }
      _onButtonTap(insert);
    }

    return Semantics(
      label: 'Calculator key $value',
      button: true,
      onTap: activate,
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: activate,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: value == '='
                  ? theme.accentColor
                  : textColor.withValues(alpha: 0.1),
              width: value == '=' ? 0 : 1,
            ),
            boxShadow: value == '=' ? [AccentGlow.halo(context)] : const [],
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: fontWeight,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
