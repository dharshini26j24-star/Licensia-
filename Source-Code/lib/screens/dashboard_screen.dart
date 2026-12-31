import 'package:material_ui/material_ui.dart';

import '../models/dashboard_data.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/locale_service.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Dynamic LICENSIA dashboard with learning categories, Creative Commons guide,
/// popular topics, daily legal tips, quiz progress tracking, and quick navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onOpenGuide,
    this.onOpenHistory,
    this.onOpenProfile,
  });

  final VoidCallback onCalculate;
  final VoidCallback? onOpenGuide;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenProfile;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  UserProfile? _profile;
  late int _tipIndex;
  String? _selectedCcCode;

  @override
  void initState() {
    super.initState();
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    _tipIndex = dayOfYear % DashboardSeedData.dailyTips.length;
    _selectedCcCode = DashboardSeedData.creativeCommons.first.code;
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.instance.loadProfile();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  void _nextTip() {
    setState(() {
      _tipIndex = (_tipIndex + 1) % DashboardSeedData.dailyTips.length;
    });
  }

  void _openGuide() {
    if (widget.onOpenGuide != null) {
      widget.onOpenGuide!();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.guide);
  }

  void _openHistory() {
    if (widget.onOpenHistory != null) {
      widget.onOpenHistory!();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.history);
  }

  void _openProfile() {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.profile);
  }

  Future<void> _bookmarkTopic(PopularTopic topic) async {
    final updated = await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: topic.id,
        title: topic.title,
        category: topic.category,
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _profile = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          LocaleService.instance.l10n.bookmarkSavedNotice(topic.title),
        ),
      ),
    );
  }

  void _showTopicSheet(PopularTopic topic) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text('${topic.category} • ${topic.readTime}'),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(height: 10),
              Text(topic.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(topic.summary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _openGuide();
                    },
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Read Full Guide'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _bookmarkTopic(topic);
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Bookmark'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    final l10n = LocaleService.instance.l10n;
    final profile = _profile ?? ProfileService.instance.currentProfile;
    final progressPercent = (profile.learningProgress * 100).round();
    final currentTip = DashboardSeedData.dailyTips[_tipIndex];
    final selectedCc = DashboardSeedData.creativeCommons.firstWhere(
      (c) => c.code == _selectedCcCode,
      orElse: () => DashboardSeedData.creativeCommons.first,
    );

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: RefreshIndicator(
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: AnimatedFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero Banner
                    _buildHeroBanner(theme, colors, profile),
                    const SizedBox(height: 20),

                    // Quick Navigation
                    _buildSectionTitle(theme, l10n.t('sec_quick_nav'), Icons.bolt_rounded),
                    const SizedBox(height: 10),
                    _buildQuickNavigation(colors),
                    const SizedBox(height: 24),

                    // Quizzes & Progress Tracking
                    _buildSectionTitle(
                      theme,
                      l10n.t('sec_quiz_progress'),
                      Icons.insights_rounded,
                    ),
                    const SizedBox(height: 10),
                    _buildProgressSection(theme, colors, profile, progressPercent),
                    const SizedBox(height: 24),

                    // Daily Legal Tip
                    _buildDailyTipCard(theme, colors, currentTip),
                    const SizedBox(height: 24),

                    // Learning Categories
                    _buildSectionTitle(
                      theme,
                      l10n.t('sec_categories'),
                      Icons.category_outlined,
                    ),
                    const SizedBox(height: 10),
                    _buildCategoriesGrid(theme, colors),
                    const SizedBox(height: 24),

                    // Creative Commons Explorer
                    _buildSectionTitle(
                      theme,
                      l10n.t('sec_cc_licenses'),
                      Icons.public_rounded,
                    ),
                    const SizedBox(height: 10),
                    _buildCreativeCommonsCard(theme, colors, selectedCc),
                    const SizedBox(height: 24),

                    // Popular Topics
                    _buildSectionTitle(
                      theme,
                      l10n.t('sec_popular_topics'),
                      Icons.trending_up_rounded,
                    ),
                    const SizedBox(height: 10),
                    _buildPopularTopics(theme, colors),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 22),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
      ],
    );
  }

  Widget _buildHeroBanner(
    ThemeData theme,
    ColorScheme colors,
    UserProfile profile,
  ) {
    final l10n = LocaleService.instance.l10n;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.t('dash_welcome_back')}, ${profile.name.toUpperCase()}',
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.t('dash_hero_title'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.t('dash_hero_sub'),
            style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _openGuide,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colors.primary,
                ),
                icon: const Icon(Icons.explore_outlined),
                label: Text(l10n.t('btn_explore_guides')),
              ),
              OutlinedButton.icon(
                onPressed: widget.onCalculate,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                icon: const Icon(Icons.calculate_outlined),
                label: Text(l10n.t('btn_license_calculator')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickNavigation(ColorScheme colors) {
    final l10n = LocaleService.instance.l10n;
    final actions = [
      _QuickAction(
        label: LocaleService.instance.isTamil
            ? 'பகுப்பாய்வு & அறிக்கை'
            : 'Analytics & Reports',
        icon: Icons.analytics_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.analytics),
      ),
      _QuickAction(
        label: LocaleService.instance.isTamil
            ? 'அறிவிப்புகள்'
            : 'Notifications',
        icon: Icons.notifications_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
      ),
      _QuickAction(
        label: LocaleService.instance.isTamil
            ? 'புக்மார்க் & குறிப்புகள்'
            : 'Bookmarks & Notes',
        icon: Icons.bookmarks_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.bookmarksNotes),
      ),
      _QuickAction(
        label: LocaleService.instance.isTamil
            ? 'ஆஃப்லைன் கற்றல்'
            : 'Offline & Sync',
        icon: Icons.download_for_offline_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.offlineLearning),
      ),
      _QuickAction(
        label: LocaleService.instance.isTamil
            ? 'குரல் & அணுகல்தன்மை'
            : 'Voice & Accessibility',
        icon: Icons.accessibility_new_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.accessibility),
      ),
      _QuickAction(
        label: l10n.t('qa_knowledge'),
        icon: Icons.manage_search_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.knowledgeSearch),
      ),
      _QuickAction(
        label: l10n.t('qa_recommendations'),
        icon: Icons.auto_awesome_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.recommendations),
      ),
      _QuickAction(
        label: l10n.t('qa_assessments'),
        icon: Icons.assessment_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.assessments),
      ),
      _QuickAction(
        label: l10n.t('qa_quizzes'),
        icon: Icons.quiz_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.quiz),
      ),
      _QuickAction(
        label: l10n.t('qa_modules'),
        icon: Icons.school_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.learningModules),
      ),
      _QuickAction(
        label: l10n.t('qa_guides'),
        icon: Icons.menu_book_outlined,
        onTap: _openGuide,
      ),
      _QuickAction(
        label: l10n.t('qa_examples'),
        icon: Icons.cases_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.realLifeExamples),
      ),
      _QuickAction(
        label: l10n.t('qa_compare'),
        icon: Icons.table_chart_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.licenseComparison),
      ),
      _QuickAction(
        label: l10n.t('qa_calculator'),
        icon: Icons.calculate_outlined,
        onTap: widget.onCalculate,
      ),
      _QuickAction(
        label: l10n.t('qa_history'),
        icon: Icons.history_edu_outlined,
        onTap: _openHistory,
      ),
      _QuickAction(
        label: l10n.t('qa_profile'),
        icon: Icons.person_outline_rounded,
        onTap: _openProfile,
      ),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: actions
          .map(
            (action) => ActionChip(
              avatar: Icon(action.icon, color: colors.primary, size: 18),
              label: Text(action.label),
              onPressed: action.onTap,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
          )
          .toList(),
    );
  }

  Widget _buildProgressSection(
    ThemeData theme,
    ColorScheme colors,
    UserProfile profile,
    int progressPercent,
  ) {
    final tiles = [
      StatTile(
        title: 'Learning Progress',
        value: '$progressPercent%',
        subtitle: '${profile.completedModules}/${profile.totalModules} modules',
        icon: Icons.school_outlined,
        onTap: _openProfile,
      ),
      StatTile(
        title: 'Quiz Average',
        value: '${profile.averageQuizScore}%',
        subtitle: '${profile.quizHistory.length} quizzes completed',
        icon: Icons.quiz_outlined,
        onTap: _openHistory,
      ),
      StatTile(
        title: 'Daily Streak',
        value: '${profile.streakDays} days',
        subtitle: '${profile.bookmarks.length} saved bookmarks',
        icon: Icons.local_fire_department_outlined,
        onTap: _openProfile,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 760) {
              return Row(
                children: tiles
                    .map(
                      (tile) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: tile,
                        ),
                      ),
                    )
                    .toList(),
              );
            }
            return Column(
              children: tiles
                  .map(
                    (tile) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: tile,
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        LicensiaCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Overall Curriculum Progress',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$progressPercent%',
                    style: theme.textTheme.titleMedium?.copyWith(color: colors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: profile.learningProgress,
                  minHeight: 10,
                  backgroundColor: colors.primaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDailyTipCard(
    ThemeData theme,
    ColorScheme colors,
    LegalTip tip,
  ) {
    return LicensiaCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.tips_and_updates_outlined, color: colors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY LEGAL TIP • ${tip.tag.toUpperCase()}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(tip.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(tip.body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Next tip',
            onPressed: _nextTip,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(ThemeData theme, ColorScheme colors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * 12) / crossAxisCount;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: DashboardSeedData.categories.map((cat) {
            return SizedBox(
              width: itemWidth,
              child: LicensiaCard(
                onTap: _openGuide,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(cat.icon, color: colors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(cat.title, style: theme.textTheme.titleMedium),
                              Text(
                                '${cat.completedCount}/${cat.moduleCount} modules',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(cat.subtitle, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: cat.progress,
                        minHeight: 6,
                        backgroundColor: colors.primaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildCreativeCommonsCard(
    ThemeData theme,
    ColorScheme colors,
    CreativeCommonsInfo selectedCc,
  ) {
    return LicensiaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap a license badge to compare permissions and restrictions:',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DashboardSeedData.creativeCommons.map((cc) {
              final selected = cc.code == selectedCc.code;
              return ChoiceChip(
                label: Text(cc.code),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCcCode = cc.code),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${selectedCc.code} — ${selectedCc.name}',
                  style: theme.textTheme.titleMedium?.copyWith(color: colors.primary),
                ),
                const SizedBox(height: 6),
                Text(selectedCc.summary, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Chip(
                      avatar: Icon(
                        selectedCc.commercialUse
                            ? Icons.check_circle_outline
                            : Icons.block_outlined,
                        size: 16,
                      ),
                      label: Text(
                        selectedCc.commercialUse
                            ? 'Commercial Use Allowed'
                            : 'Non-Commercial Only',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      avatar: Icon(
                        selectedCc.derivativesAllowed
                            ? Icons.edit_outlined
                            : Icons.lock_outline,
                        size: 16,
                      ),
                      label: Text(
                        selectedCc.derivativesAllowed
                            ? 'Derivatives Allowed'
                            : 'No Derivatives',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularTopics(ThemeData theme, ColorScheme colors) {
    return Column(
      children: DashboardSeedData.popularTopics.map((topic) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: LicensiaCard(
            onTap: () => _showTopicSheet(topic),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.article_outlined, color: colors.primary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(topic.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${topic.category} • ${topic.readTime}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Bookmark topic',
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onPressed: () => _bookmarkTopic(topic),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}
