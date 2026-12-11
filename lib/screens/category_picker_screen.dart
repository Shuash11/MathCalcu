import 'package:calculus_system/core/curriculum_registry.dart';
import 'package:calculus_system/core/module_registry.dart';
import 'package:calculus_system/shared/widgets/module_card.dart';
import 'package:calculus_system/shared/widgets/picker_header.dart';
import 'package:calculus_system/shared/widgets/curriculum_result_card.dart';
import 'package:calculus_system/shared/widgets/empty_state.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class CategoryPickerScreen extends StatefulWidget {
  const CategoryPickerScreen({super.key});

  @override
  State<CategoryPickerScreen> createState() => _CategoryPickerScreenState();
}

class _CategoryPickerScreenState extends State<CategoryPickerScreen>
    with SingleTickerProviderStateMixin {
  AnimationController? _staggerController;
  late final List<ModuleEntry> _modules;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _modules = ModuleRegistry.modules;
    _staggerController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + _modules.length * 60),
    )..forward();
  }

  @override
  void dispose() {
    _staggerController?.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<ModuleEntry> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _modules;
    return _modules
        .where(
          (m) =>
              m.label.toLowerCase().contains(q) ||
              m.subtitle.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Curriculum hits (G6 seed + G7–College entries) for the same query.
  /// Empty when the search box is blank so the default list shows.
  List<CurriculumSearchHit> get _curriculumHits {
    if (_query.trim().isEmpty) return const [];
    return CurriculumRegistry.search(_query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    _searchFocusNode.requestFocus();
  }

  Animation<double> _fadeFor(int index) {
    final ctrl = _staggerController;
    if (ctrl == null) return const AlwaysStoppedAnimation(1.0);
    final start = (index * 0.06).clamp(0.0, 0.85);
    final end = (start + 0.25).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: ctrl,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
  }

  Animation<Offset> _slideFor(int index) {
    final ctrl = _staggerController;
    if (ctrl == null) return const AlwaysStoppedAnimation(Offset.zero);
    final start = (index * 0.06).clamp(0.0, 0.85);
    final end = (start + 0.30).clamp(0.0, 1.0);
    return Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: ctrl,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ),
    );
  }

  Widget _buildModuleCard(ModuleEntry module) {
    // Uniform rows (dashboard style): every module uses the shared
    // ModuleCard — no bespoke decorative oversized cards.
    return ModuleCard(
      icon: module.icon,
      title: module.label,
      subtitle: module.subtitle,
      onTap: () => context.push(module.route),
    );
  }

  Widget _buildSearchBar(ThemeProvider theme) {
    final isFocused = _searchFocusNode.hasFocus;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: theme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.accentColor.withValues(alpha: isFocused ? 0.45 : 0.18),
            width: isFocused ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          onChanged: (query) => setState(() => _query = query),
          style: TextStyle(color: theme.textPrimary),
          cursorColor: theme.accentColor,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search topics, e.g. slope, midpoint',
            hintStyle: TextStyle(color: theme.textSecondary),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: isFocused ? theme.accentColor : theme.textSecondary,
            ),
            suffixIcon: _query.trim().isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: _clearSearch,
                    icon: Icon(Icons.close_rounded, color: theme.textSecondary),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fixed header — never participates in scroll layout
            PickerHeader(
              title: 'Midterm',
              subtitle: '${_modules.length} topics available',
              icon: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.cardSecondary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.school_rounded,
                  color: theme.textPrimary,
                  size: 24,
                ),
              ),
            ),
            _buildSearchBar(theme),
            // List takes the remaining bounded space
            Expanded(
              child: _filtered.isEmpty && _curriculumHits.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      children: [NoTopicsEmptyState(onClear: _clearSearch)],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      children: [
                        for (int index = 0; index < _filtered.length; index++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: FadeTransition(
                              opacity: _fadeFor(index),
                              child: SlideTransition(
                                position: _slideFor(index),
                                child: RepaintBoundary(
                                  child: _buildModuleCard(_filtered[index]),
                                ),
                              ),
                            ),
                          ),
                        if (_curriculumHits.isNotEmpty) ...[
                          CurriculumMatchesSection(
                            query: _query,
                            padding: const EdgeInsets.only(top: 4),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
