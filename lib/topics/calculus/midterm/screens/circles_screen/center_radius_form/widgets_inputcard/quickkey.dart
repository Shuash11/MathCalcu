import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';

import '../animations/time_anim.dart';
import '../models/field_def.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'quick_key_toolbar.dart';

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
  // CRITICAL FIX: Stable key prevents DOM element replacement
  final GlobalKey _textFieldKey = GlobalKey();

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
        // Label row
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
              // Quick keys in label row (inline style)
              QuickKeyToolbar(
                focusNode: focusNode,
                color: widget.color,
                onInsert: (char) => insertChar(widget.field.ctrl, char),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),

        // TextField with stable key - never rebuilds for focus changes
        TextField(
          key: _textFieldKey, // CRITICAL: Prevents DOM element replacement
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
