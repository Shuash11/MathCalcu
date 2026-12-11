import 'package:calculus_system/theme/theme_provider.dart';
import 'package:provider/provider.dart';

import 'models/field_def.dart';
import 'widgets_inputcard/compute_button.dart';
import 'widgets_inputcard/quick_key_field.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_math_fork/flutter_math.dart';

class InputCard extends StatelessWidget {
  final String title;
  final String formula;
  final Color color;
  final List<FieldDef> fields;
  final String buttonLabel;
  final VoidCallback onTap;

  const InputCard({
    super.key,
    required this.title,
    required this.formula,
    required this.color,
    required this.fields,
    required this.buttonLabel,
    required this.onTap,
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
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildFieldsRow(),
          const SizedBox(height: 16),
          GradientComputeButton(label: buttonLabel, color: color, onTap: onTap),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.watch<ThemeProvider>().textPrimary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Math.tex(
            _convertToLatex(formula),
            textStyle: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  String _convertToLatex(String formula) {
    return formula
        .replaceAll('²', '^2')
        .replaceAll('Â³', '^3')
        .replaceAll('(', r'\left(')
        .replaceAll(')', r'\right)');
  }

  Widget _buildFieldsRow() {
    return Row(
      children: fields.asMap().entries.map((entry) {
        final index = entry.key;
        final field = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == fields.length - 1 ? 0 : 10,
            ),
            child: LabeledQuickKeyField(field: field, color: color),
          ),
        );
      }).toList(),
    );
  }
}
