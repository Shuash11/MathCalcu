import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';

// lib/Screens/SubScreens/input_section.dart
import 'centercontroller.dart';

import 'package:material_ui/material_ui.dart';

class CenterInputSection extends StatelessWidget {
  final CenterController controller;
  final FocusNode x1Focus, y1Focus, x2Focus, y2Focus;
  final VoidCallback? onCalculate;

  const CenterInputSection({
    super.key,
    required this.controller,
    required this.x1Focus,
    required this.y1Focus,
    required this.x2Focus,
    required this.y2Focus,
    this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PointCard(
          label: 'Point A  —  Endpoint 1',
          subtitle: '(x1, y1)',
          color: context.watch<ThemeProvider>().textPrimary,
          xCtrl: controller.x1Ctrl,
          yCtrl: controller.y1Ctrl,
          xFocus: x1Focus,
          yFocus: y1Focus,
          xHint: 'e.g. -2',
          yHint: 'e.g. 3',
          onYEditingComplete: () => x2Focus.requestFocus(),
        ),
        const SizedBox(height: 16),
        _PointCard(
          label: 'Point B  —  Endpoint 2',
          subtitle: '(x2, y2)',
          color: context.watch<ThemeProvider>().textPrimary,
          xCtrl: controller.x2Ctrl,
          yCtrl: controller.y2Ctrl,
          xFocus: x2Focus,
          yFocus: y2Focus,
          xHint: 'e.g. 4',
          yHint: 'e.g. 5',
          onYEditingComplete: () => y2Focus.unfocus(),
        ),
        const SizedBox(height: 32),
        _ActionButtons(
          onClear: controller.clear,
          onCalculate: onCalculate ?? controller.calculate,
        ),
      ],
    );
  }
}

class _PointCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final Color color;
  final TextEditingController xCtrl;
  final TextEditingController yCtrl;
  final FocusNode xFocus;
  final FocusNode yFocus;
  final String xHint;
  final String yHint;
  final VoidCallback? onYEditingComplete;

  const _PointCard({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.xCtrl,
    required this.yCtrl,
    required this.xFocus,
    required this.yFocus,
    required this.xHint,
    required this.yHint,
    this.onYEditingComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.watch<ThemeProvider>().card,
            context.watch<ThemeProvider>().cardSecondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.circle, color: color, size: 10),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: color.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Field(
                  controller: xCtrl,
                  focusNode: xFocus,
                  label: 'x',
                  hint: xHint,
                  color: color,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: () => yFocus.requestFocus(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Field(
                  controller: yCtrl,
                  focusNode: yFocus,
                  label: 'y',
                  hint: yHint,
                  color: color,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: onYEditingComplete ?? () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final Color color;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;

  const _Field({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.color,
    this.textInputAction,
    this.onEditingComplete,
  });

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(_Field old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = widget.focusNode.hasFocus;
    });
  }

  void _insertCharacter(String char) {
    final ctrl = widget.controller;
    final sel = ctrl.selection;
    final text = ctrl.text;

    final start = sel.start < 0 ? text.length : sel.start;
    final end = sel.end < 0 ? text.length : sel.end;

    final newText = text.replaceRange(start, end, char);

    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + char.length),
    );
  }

  Widget _quickKey(String char) {
    return GestureDetector(
      onTap: () => _insertCharacter(char),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: widget.color.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        child: Text(
          char,
          style: TextStyle(
            color: widget.color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row — shows quick-key buttons when focused
        Row(
          children: [
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.watch<ThemeProvider>().textSecondary,
              ),
            ),
            if (_isFocused) ...[
              const Spacer(),
              _quickKey('/'),
              const SizedBox(width: 6),
              _quickKey('-'),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: TextInputType.text,
          textInputAction: widget.textInputAction,
          onEditingComplete: widget.onEditingComplete,
          style: TextStyle(
            color: context.watch<ThemeProvider>().textPrimary,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              color: context.watch<ThemeProvider>().textSecondary.withValues(
                alpha: 0.4,
              ),
            ),
            filled: true,
            fillColor: context.watch<ThemeProvider>().textPrimary,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: widget.color, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onCalculate;

  const _ActionButtons({required this.onClear, required this.onCalculate});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onClear,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: context.watch<ThemeProvider>().textPrimary.withValues(
                  alpha: 0.08,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.watch<ThemeProvider>().textPrimary.withValues(
                    alpha: 0.3,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.watch<ThemeProvider>().textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: onCalculate,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    context.watch<ThemeProvider>().textPrimary,
                    context.watch<ThemeProvider>().textPrimary,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: context
                        .watch<ThemeProvider>()
                        .textPrimary
                        .withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Find Center',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.watch<ThemeProvider>().surface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
