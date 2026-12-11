import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';

import '../animations/time_anim.dart';
import '../models/field_def.dart';
import 'buttons.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class LabeledQuickKeyField extends StatefulWidget {
  final FieldDef field;
  final Color color;

  const LabeledQuickKeyField({
    super.key,
    required this.field,
    required this.color,
  });

  @override
  State<LabeledQuickKeyField> createState() => _LabeledQuickKeyFieldState();
}

class _LabeledQuickKeyFieldState extends State<LabeledQuickKeyField>
    with QuickKeyFocusMixin<LabeledQuickKeyField> {
  @override
  void initState() {
    super.initState();
    initQuickKeyFocus();
  }

  @override
  void dispose() {
    disposeQuickKeyFocus();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row with inline quick keys
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.field.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: widget.color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isFocused) ...[
                const SizedBox(width: 4),
                QuickKeyButton(
                  char: '/',
                  color: widget.color,
                  onTapDown: cancelFocusHide,
                  onTap: () => insertChar(widget.field.ctrl, '/'),
                ),
                const SizedBox(width: 4),
                QuickKeyButton(
                  char: '-',
                  color: widget.color,
                  onTapDown: cancelFocusHide,
                  onTap: () => insertChar(widget.field.ctrl, '-'),
                ),
              ],
            ],
          ),
        ),

        // Input field
        TextField(
          controller: widget.field.ctrl,
          focusNode: focusNode,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[-0-9./]')),
          ],
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.watch<ThemeProvider>().textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
          decoration: InputDecoration(
            hintText: widget.field.hint,
            hintStyle: TextStyle(
              color: context.watch<ThemeProvider>().textSecondary.withValues(
                alpha: 0.4,
              ),
              fontSize: 13,
              fontWeight: FontWeight.normal,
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
              horizontal: 10,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
