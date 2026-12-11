import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A single labelled text field for numeric input.
class RadiusInputField extends StatefulWidget {
  const RadiusInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.focusNode,
    this.textInputAction,
    this.onEditingComplete,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;

  @override
  State<RadiusInputField> createState() => _RadiusInputFieldState();
}

class _RadiusInputFieldState extends State<RadiusInputField> {
  late final FocusNode _internalFocusNode;
  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;
  bool _isFocused = false;

  void _onFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  @override
  void initState() {
    super.initState();
    _internalFocusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(RadiusInputField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _internalFocusNode.dispose();
    super.dispose();
  }

  void _insertCharacter(String char) {
    final ctrl = widget.controller;
    final sel = ctrl.selection;
    final text = ctrl.text;
    final start = sel.start < 0 ? text.length : sel.start;
    final end = sel.end < 0 ? text.length : sel.end;
    ctrl.value = TextEditingValue(
      text: text.replaceRange(start, end, char),
      selection: TextSelection.collapsed(offset: start + char.length),
    );
  }

  Widget _quickKey(String char) {
    return GestureDetector(
      onTap: () => _insertCharacter(char),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: context.watch<ThemeProvider>().textPrimary.withValues(
            alpha: 0.15,
          ),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: context.watch<ThemeProvider>().textPrimary.withValues(
              alpha: 0.35,
            ),
            width: 1,
          ),
        ),
        child: Text(
          char,
          style: TextStyle(
            color: context.watch<ThemeProvider>().textPrimary,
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
          focusNode: _focusNode,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          textInputAction: widget.textInputAction,
          onEditingComplete: widget.onEditingComplete,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[-0-9./]')),
          ],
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
              borderSide: BorderSide(
                color: context.watch<ThemeProvider>().textPrimary,
                width: 1.5,
              ),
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

/// A card grouping two [RadiusInputField]s under a titled section.
class RadiusInputCard extends StatelessWidget {
  const RadiusInputCard({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.leftController,
    required this.leftLabel,
    required this.leftHint,
    required this.rightController,
    required this.rightLabel,
    required this.rightHint,
    this.leftFocusNode,
    this.rightFocusNode,
    this.leftTextInputAction,
    this.leftOnEditingComplete,
    this.rightTextInputAction,
    this.rightOnEditingComplete,
  });

  final String label;
  final Color color;
  final IconData icon;

  final TextEditingController leftController;
  final String leftLabel;
  final String leftHint;
  final FocusNode? leftFocusNode;
  final TextInputAction? leftTextInputAction;
  final VoidCallback? leftOnEditingComplete;

  final TextEditingController rightController;
  final String rightLabel;
  final String rightHint;
  final FocusNode? rightFocusNode;
  final TextInputAction? rightTextInputAction;
  final VoidCallback? rightOnEditingComplete;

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
          // Section title row
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Two side-by-side fields
          Row(
            children: [
              Expanded(
                child: RadiusInputField(
                  controller: leftController,
                  label: leftLabel,
                  hint: leftHint,
                  focusNode: leftFocusNode,
                  textInputAction: leftTextInputAction,
                  onEditingComplete: leftOnEditingComplete,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RadiusInputField(
                  controller: rightController,
                  label: rightLabel,
                  hint: rightHint,
                  focusNode: rightFocusNode,
                  textInputAction: rightTextInputAction,
                  onEditingComplete: rightOnEditingComplete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
