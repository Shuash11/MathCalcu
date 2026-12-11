import 'dart:async';

import 'package:calculus_system/topics/calculus/finals/finals_theme.dart';
import 'package:calculus_system/topics/calculus/finals/finals_module_registry.dart';
import 'package:calculus_system/core/curriculum_registry.dart';
import 'package:calculus_system/shared/widgets/curriculum_result_card.dart';
import 'package:calculus_system/shared/widgets/module_card.dart';
import 'package:calculus_system/shared/widgets/picker_header.dart';
import 'package:calculus_system/shared/widgets/empty_state.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

// -------------------------------------------------------------
// FINALS PICKER SCREEN
//
// Sister screen to CategoryPickerScreen.
// Reads from FinalsModuleRegistry — add entries there, not here.
// Theme lives in FinalsTheme — change colours there, not here.
//
// To wire a new card:
//   1. Create  screens/finals/cards/your_card.dart
//   2. Add entry to FinalsModuleRegistry.modules
//
// -------------------------------------------------------------

class FinalsPickerScreen extends StatefulWidget {
  const FinalsPickerScreen({super.key});

  @override
  State<FinalsPickerScreen> createState() => _FinalsPickerScreenState();
}

class _FinalsPickerScreenState extends State<FinalsPickerScreen>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _fadeAnims;
  late final List<Animation<Offset>> _slideAnims;

  /// Staggered card-entry timers. Kept as cancelable Timers (not
  /// Future.delayed) so they are canceled in dispose — a timer that
  /// outlives the screen mid-stagger is a leak and trips the widget
  /// test framework's pending-timer invariant.
  late final List<Timer> _staggerTimers;

  final List<FinalsModuleEntry> _modules = FinalsModuleRegistry.modules;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();

    _controllers = List.generate(
      // Always animate at least 1 slot so the empty state also fades in
      _modules.isEmpty ? 1 : _modules.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      ),
    );

    _fadeAnims = _controllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();

    _slideAnims = _controllers
        .map(
          (c) => Tween<Offset>(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutCubic)),
        )
        .toList();

    _staggerTimers = List.generate(_controllers.length, (i) {
      return Timer(Duration(milliseconds: 120 + i * 100), () {
        if (mounted) _controllers[i].forward();
      });
    });
  }

  @override
  void dispose() {
    for (final t in _staggerTimers) {
      t.cancel();
    }
    for (final c in _controllers) {
      c.dispose();
    }
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<FinalsModuleEntry> get _filtered {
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
  List<CurriculumSearchHit> get _curriculumHits {
    if (_query.trim().isEmpty) return const [];
    return CurriculumRegistry.search(_query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    _searchFocusNode.requestFocus();
  }

  Widget _buildModuleCard(FinalsModuleEntry module) {
    // Uniform rows (dashboard style): every Finals topic uses the shared
    // ModuleCard — no oversized bespoke/default cards.
    return ModuleCard(
      icon: module.icon,
      title: module.label,
      subtitle: module.subtitle,
      // go() matches the previous bespoke Finals cards' behaviour.
      onTap: () => context.go(module.route),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FinalsTheme.surface(context),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(),
            _buildSearchBar(),
            _buildList(),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  // -- Header ------------------------------------------------

  Widget _buildHeader() {
    final theme = context.watch<ThemeProvider>();
    return SliverToBoxAdapter(
      child: PickerHeader(
        title: 'Finals',
        subtitle:
            '${_modules.length} topic${_modules.length == 1 ? '' : 's'} available',
        backTooltip: 'Back to finals',
        icon: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: theme.cardSecondary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.local_fire_department_rounded,
            color: theme.textPrimary,
            size: 24,
          ),
        ),
      ),
    );
  }

  // -- Module list -------------------------------------------

  Widget _buildList() {
    final hits = _filtered;
    final curriculumHits = _curriculumHits;
    if (_query.trim().isNotEmpty && hits.isEmpty && curriculumHits.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: NoTopicsEmptyState(onClear: _clearSearch),
        ),
      );
    }
    if (hits.isEmpty && curriculumHits.isEmpty) {
      return SliverToBoxAdapter(
        child: FadeTransition(
          opacity: _fadeAnims[0],
          child: SlideTransition(
            position: _slideAnims[0],
            child: _EmptyState(),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index < hits.length) {
            final module = hits[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FadeTransition(
                opacity: _fadeAnims[index],
                child: SlideTransition(
                  position: _slideAnims[index],
                  child: _buildModuleCard(module),
                ),
              ),
            );
          }
          // Curriculum matches render below the local hits.
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: CurriculumMatchesSection(query: _query),
          );
        }, childCount: hits.length + (curriculumHits.isEmpty ? 0 : 1)),
      ),
    );
  }

  // -- Search bar (reuses ModMat pattern) ----------------------

  Widget _buildSearchBar() {
    final theme = context.watch<ThemeProvider>();
    final accent = theme.accentColor;
    final isFocused = _searchFocusNode.hasFocus;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: theme.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accent.withValues(alpha: isFocused ? 0.45 : 0.18),
              width: isFocused ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (query) => setState(() => _query = query),
            style: TextStyle(color: theme.textPrimary),
            cursorColor: accent,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search topics, e.g. derivative, limit',
              hintStyle: TextStyle(color: theme.textSecondary),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isFocused ? accent : theme.textSecondary,
              ),
              suffixIcon: _query.trim().isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: _clearSearch,
                      icon: Icon(
                        Icons.close_rounded,
                        color: theme.textSecondary,
                      ),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// EMPTY STATE
// Shown when FinalsModuleRegistry.modules is empty
// -------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final accent = theme.accentColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Icon(Icons.hourglass_empty_rounded, size: 48, color: accent),
            const SizedBox(height: 16),
            Text(
              'Topics coming soon',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Finals modules will appear here once added\nto FinalsModuleRegistry.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: theme.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// DEFAULT CARD
// Used for any module that doesn't have a custom card yet.
// Replace with a custom card by adding a branch in
