import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:calculus_system/services/history_service.dart';
import 'package:calculus_system/shared/widgets/responsive_text.dart';
import 'package:provider/provider.dart';
import 'package:calculus_system/theme/theme_provider.dart';

/// Dashboard (home): iOS-style grouped lists instead of square cards.
///
/// Layout, top to bottom: left-aligned header, pill search field, an
/// optional "Jump back in" continue row (last solved topic, from the
/// offline [HistoryService]), then Topics and Tools grouped lists.
/// Every icon uses ONE uniform colour (soft primary) inside a plain
/// circle — no per-topic rainbow. Solution-step glow lives on the
/// solver screens; the dashboard chrome stays calm/monochrome.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                // Header (left-aligned, iOS large-title style)
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ResponsiveText(
                            'MathCalcu',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: theme.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          ResponsiveText(
                            'Your math companion',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Search pill → offline global search
                _SearchPill(theme: theme, onTap: () => context.push('/search')),
                const SizedBox(height: 26),

                // Continue (only when there is saved history)
                FutureBuilder<List<SolvedHistoryEntry>>(
                  future: const HistoryService().getRecentSolved(),
                  builder: (context, snapshot) {
                    final entries = snapshot.data;
                    if (entries == null || entries.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final last = entries.first;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionLabel(theme: theme, text: 'Jump back in'),
                        const SizedBox(height: 8),
                        _GroupedBox(
                          theme: theme,
                          children: [
                            _NavRow(
                              theme: theme,
                              icon: Icons.history_rounded,
                              title: last.label,
                              subtitle: 'Continue where you left off',
                              onTap: () => context.push(
                                last.route.startsWith('/')
                                    ? last.route
                                    : '/topics',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                      ],
                    );
                  },
                ),

                // Topics (offline catalogue entries)
                _SectionLabel(theme: theme, text: 'Topics'),
                const SizedBox(height: 8),
                _GroupedBox(
                  theme: theme,
                  children: [
                    _NavRow(
                      theme: theme,
                      icon: Icons.calculate_rounded,
                      title: 'Calculus',
                      subtitle: 'Midterm & finals',
                      onTap: () => context.push('/topics/calculus'),
                    ),
                    _NavRow(
                      theme: theme,
                      icon: Icons.auto_awesome_rounded,
                      title: 'Modern Math',
                      subtitle: 'Logic, sets & proofs',
                      onTap: () => context.push('/topics/modmat'),
                    ),
                    _NavRow(
                      theme: theme,
                      icon: Icons.school_rounded,
                      title: 'Elementary Math',
                      subtitle: 'Fractions, decimals & more',
                      onTap: () => context.push('/grade6'),
                    ),
                    _NavRow(
                      theme: theme,
                      icon: Icons.menu_book_rounded,
                      title: 'Advanced Math',
                      subtitle: 'Trig, logs & integrals',
                      onTap: () => context.push('/topics/shs'),
                    ),
                    _NavRow(
                      theme: theme,
                      icon: Icons.dashboard_rounded,
                      title: 'Topic Hub',
                      subtitle: 'Browse by subject',
                      onTap: () => context.push('/topics/hub'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Tools
                _SectionLabel(theme: theme, text: 'Tools'),
                const SizedBox(height: 8),
                _GroupedBox(
                  theme: theme,
                  children: [
                    _NavRow(
                      theme: theme,
                      icon: Icons.calculate_outlined,
                      title: 'Calculator',
                      subtitle: 'Quick calculations',
                      onTap: () => context.go('/calculator'),
                    ),
                    _NavRow(
                      theme: theme,
                      icon: Icons.sticky_note_2_outlined,
                      title: 'Notes',
                      subtitle: 'Your saved notes',
                      onTap: () => context.go('/notes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS-style section caption (small, grey, starts at the group edge).
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.theme, required this.text});

  final ThemeProvider theme;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: ResponsiveText(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: theme.textSecondary,
        ),
      ),
    );
  }
}

/// Pill-shaped search field (tap target → offline global search).
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.theme, required this.onTap});

  final ThemeProvider theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Search topics',
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: theme.cardSecondary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: theme.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ResponsiveText(
                    'Search topics, e.g. slope, derivative…',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: theme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One rounded list container (radius 20, clipped) holding [children] rows
/// separated by inset hairlines — the iOS grouped-list look, no squares.
class _GroupedBox extends StatelessWidget {
  const _GroupedBox({required this.theme, required this.children});

  final ThemeProvider theme;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 72,
            color: theme.textPrimary.withValues(alpha: 0.07),
          ),
        );
      }
      rows.add(children[i]);
    }
    return Container(
      decoration: BoxDecoration(
        color: theme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.textPrimary.withValues(alpha: 0.06)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(children: rows),
      ),
    );
  }
}

/// One navigation row: uniform-colour icon in a plain circle, title +
/// subtitle, chevron. Icon colour is always theme.textPrimary — uniform.
class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final ThemeProvider theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: title,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.cardSecondary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 21, color: theme.textPrimary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: theme.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 1),
                      ResponsiveText(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
