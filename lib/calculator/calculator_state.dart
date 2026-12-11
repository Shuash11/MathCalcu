import 'calculator_engine.dart';

/// Pure key-press state machine for the calculator screen.
///
/// Separated from the widget so chaining behaviour is unit-testable without
/// pumping the UI. Semantics after `=`:
/// - operator / function / `(` continues from the last answer (Ans),
/// - digit / `.` / constant starts a fresh entry,
/// - ⌫ restores the just-evaluated expression for editing,
/// - Ans inserts the plain numeric value (never the fraction display form),
/// - an error keeps the expression intact so it can be corrected.
class CalculatorState {
  String expression = '';
  String result = '';
  String history = '';
  bool showResult = false;
  bool hasError = false;

  /// Last successfully evaluated numeric value, remembered across `C`.
  double? ans;

  bool get _justEvaluated => showResult && !hasError && ans != null;

  static const _operators = {'+', '−', '-', '×', '*', '/', '^', '%', '!'};
  static const _functions = {'sin(', 'cos(', 'tan(', 'log(', 'ln(', '√('};

  /// Handles one button press. [token] is the raw button label, except
  /// function buttons which the screen passes already mapped with `(`.
  void press(String token) {
    if (token == 'C') {
      expression = '';
      result = '';
      history = '';
      showResult = false;
      hasError = false;
      return;
    }
    if (token == '⌫') {
      _backspace();
      return;
    }
    if (token == '=') {
      _equals();
      return;
    }
    if (token == 'Ans') {
      _insertAns();
      return;
    }

    if (_justEvaluated && !_isContinuation(token)) {
      // Digit / decimal point / constant right after `=`: fresh entry.
      expression = '';
    }
    if (hasError) {
      // Any edit press after an error returns the display to the
      // (preserved) expression so the user can fix it.
      hasError = false;
      showResult = false;
      result = '';
    } else if (showResult) {
      showResult = false;
    }
    _append(token);
  }

  bool _isContinuation(String token) =>
      _operators.contains(token) || _functions.contains(token) || token == '(';

  void _append(String token) {
    // Implicit multiplication: `2(3+1)`, `2sin(1)`, `(1+1)(2)` are entered
    // the way students write them; the parser has no implicit `*`.
    final needsMultiply =
        (token == '(' || _functions.contains(token)) &&
        expression.isNotEmpty &&
        _endsWithValue(expression);
    if (needsMultiply) expression += '×';
    expression += token;
  }

  bool _endsWithValue(String expr) {
    final last = expr[expr.length - 1];
    return last.contains(RegExp(r'[0-9.)]')) ||
        expr.endsWith('π') ||
        expr.endsWith('e');
  }

  void _insertAns() {
    final value = ans;
    if (value == null) return;
    if (_justEvaluated) {
      // Expression already is the plain Ans value after `=`.
      showResult = false;
      return;
    }
    hasError = false;
    showResult = false;
    result = '';
    final plain = CalculatorEngine.formatPlain(value);
    expression += value < 0 ? '($plain)' : plain;
  }

  void _backspace() {
    if (showResult && !hasError && history.isNotEmpty) {
      // Restore the evaluated expression so it can be edited.
      expression = history;
      history = '';
      result = '';
      showResult = false;
      return;
    }
    if (hasError) {
      hasError = false;
      showResult = false;
      result = '';
    }
    if (expression.isNotEmpty) {
      expression = expression.substring(0, expression.length - 1);
    }
  }

  void _equals() {
    if (expression.trim().isEmpty) return;
    try {
      final value = CalculatorEngine.evaluate(expression);
      history = expression;
      ans = value;
      result = CalculatorEngine.formatResult(value);
      hasError = false;
      showResult = true;
      // Expression becomes the plain Ans value: a following operator
      // chains naturally (`2` then `+3` → `2+3`), while a following
      // digit clears it in [press].
      expression = CalculatorEngine.formatPlain(value);
    } catch (_) {
      result = 'Error';
      hasError = true;
      showResult = true;
      // Expression intentionally preserved for correction via ⌫.
    }
  }
}
