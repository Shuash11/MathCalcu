import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Uniform "Show keyboard" strip + sliding bottom banner (B004).
///
/// Previously the keyboard rendered inline inside each screen's scroll
/// column, at a different position on every screen, with a per-screen
/// accent color. Now every midterm/finals screen shows the same strip;
/// tapping it slides up one themed banner anchored to the bottom of the
/// screen, identical everywhere. The banner honours `hideSignal`
/// (screens increment it on solve) by popping itself.

/// Full-width strip that opens the math keyboard banner.
class MathKeyboardButton extends StatelessWidget {
  final TextEditingController controller;
  final ValueNotifier<int>? hideSignal;

  const MathKeyboardButton({
    super.key,
    required this.controller,
    this.hideSignal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Semantics(
      label: 'Show keyboard',
      button: true,
      onTap: () => showMathKeyboardBanner(
        context,
        controller: controller,
        hideSignal: hideSignal,
      ),
      excludeSemantics: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: () => showMathKeyboardBanner(
          context,
          controller: controller,
          hideSignal: hideSignal,
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: theme.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.textPrimary.withValues(alpha: 0.15),
            ),
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.keyboard_arrow_up,
                      size: 18,
                      color: theme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Show keyboard',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w600,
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

/// Slides up the themed math keyboard banner anchored at the screen bottom.
Future<void> showMathKeyboardBanner(
  BuildContext context, {
  required TextEditingController controller,
  ValueNotifier<int>? hideSignal,
}) {
  final theme = context.read<ThemeProvider>();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: theme.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        _MathKeyboardBanner(controller: controller, hideSignal: hideSignal),
  );
}

class _MathKeyboardBanner extends StatefulWidget {
  final TextEditingController controller;
  final ValueNotifier<int>? hideSignal;

  const _MathKeyboardBanner({required this.controller, this.hideSignal});

  @override
  State<_MathKeyboardBanner> createState() => _MathKeyboardBannerState();
}

class _MathKeyboardBannerState extends State<_MathKeyboardBanner> {
  int? _lastSignal;

  @override
  void initState() {
    super.initState();
    _lastSignal = widget.hideSignal?.value;
    widget.hideSignal?.addListener(_onHideSignal);
  }

  @override
  void dispose() {
    widget.hideSignal?.removeListener(_onHideSignal);
    super.dispose();
  }

  void _onHideSignal() {
    final value = widget.hideSignal?.value;
    if (value != null && value != _lastSignal && mounted) {
      _lastSignal = value;
      Navigator.of(context).maybePop();
    }
  }

  void _insert(String text) {
    final value = widget.controller.value;
    final sel = value.selection;
    // Opening the banner can leave the field unfocused (invalid selection);
    // treat that as "append at end" instead of silently dropping the key.
    final effective = sel.isValid
        ? sel
        : TextSelection.collapsed(offset: value.text.length);

    String newText;
    int offset;
    if (effective.isCollapsed) {
      final cursor = effective.baseOffset;
      newText =
          value.text.substring(0, cursor) + text + value.text.substring(cursor);
      offset = cursor + text.length;
    } else {
      newText =
          value.text.substring(0, effective.start) +
          text +
          value.text.substring(effective.end);
      offset = effective.start + text.length;
    }

    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  void _backspace() {
    final value = widget.controller.value;
    final sel = value.selection;
    final effective = sel.isValid
        ? sel
        : TextSelection.collapsed(offset: value.text.length);

    String newText;
    int offset;
    if (effective.isCollapsed) {
      final cursor = effective.baseOffset;
      if (cursor <= 0) return;
      newText =
          value.text.substring(0, cursor - 1) + value.text.substring(cursor);
      offset = cursor - 1;
    } else {
      newText =
          value.text.substring(0, effective.start) +
          value.text.substring(effective.end);
      offset = effective.start;
    }

    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: offset),
    );
  }

  Widget _key(String label, {String? insert, bool backspace = false}) {
    final theme = context.watch<ThemeProvider>();
    final semanticLabel = backspace ? 'Backspace' : 'Insert $label';
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Semantics(
          label: semanticLabel,
          button: true,
          onTap: () => backspace ? _backspace() : _insert(insert ?? label),
          excludeSemantics: true,
          child: Material(
            color: backspace
                ? theme.accentColor.withValues(alpha: 0.15)
                : theme.cardSecondary,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              excludeFromSemantics: true,
              borderRadius: BorderRadius.circular(8),
              onTap: () => backspace ? _backspace() : _insert(insert ?? label),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: backspace
                      ? Icon(
                          Icons.backspace_outlined,
                          size: 20,
                          color: theme.accentColor,
                        )
                      : Text(
                          label,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: theme.textPrimary,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<Widget> keys) {
    return Row(children: keys);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.textPrimary.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(width: 8),
                Text(
                  'Math keyboard',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
                const Spacer(),
                Semantics(
                  label: 'Close keyboard',
                  button: true,
                  onTap: () => Navigator.of(context).maybePop(),
                  excludeSemantics: true,
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        size: 22,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _buildRow([
              _key('('),
              _key(')'),
              _key('√', insert: 'sqrt('),
              _key('|'),
              _key('x'),
              _key('\u03C0'),
            ]),
            const SizedBox(height: 2),
            _buildRow([
              _key('7'),
              _key('8'),
              _key('9'),
              _key('+'),
              _key('-'),
              _key('^'),
            ]),
            const SizedBox(height: 2),
            _buildRow([
              _key('4'),
              _key('5'),
              _key('6'),
              _key('<'),
              _key('>'),
              _key('/'),
            ]),
            const SizedBox(height: 2),
            _buildRow([
              _key('1'),
              _key('2'),
              _key('3'),
              _key('\u2264'),
              _key('\u2265'),
              _key('', backspace: true),
            ]),
            const SizedBox(height: 2),
            Row(
              children: [
                _key('0'),
                _key('.'),
                const Expanded(flex: 4, child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
