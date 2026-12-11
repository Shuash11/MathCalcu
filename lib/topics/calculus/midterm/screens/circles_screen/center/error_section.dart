// lib/Screens/SubScreens/error_section.dart
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CenterErrorSection extends StatelessWidget {
  final String? errorMsg;

  const CenterErrorSection({super.key, required this.errorMsg});

  @override
  Widget build(BuildContext context) {
    if (errorMsg == null) return const SizedBox.shrink();
    final theme = context.watch<ThemeProvider>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.errorColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: theme.errorColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              errorMsg!,
              style: TextStyle(color: theme.errorColor, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
