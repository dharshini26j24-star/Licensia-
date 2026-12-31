import 'package:material_ui/material_ui.dart';

import '../models/learning_module.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/bookmarks_notes_service.dart';
import '../services/learning_progress_service.dart';
import '../services/locale_service.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/speak_button.dart';

/// Interactive Learning Modules hub with Beginner, Intermediate, and Advanced
/// tiers, persistent completion tracking, and lesson reader navigation.
class LearningModulesScreen extends StatefulWidget {
  const LearningModulesScreen({super.key});

  @override
  State<LearningModulesScreen> createState() => _LearningModulesScreenState();
}

class _LearningModulesScreenState extends State<LearningModulesScreen> {
  LearningLevel? _selectedLevel;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await LearningProgressService.instance.loadProgress();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  List<LearningModule> get _visibleModules {
    if (_selectedLevel == null) return LearningCurriculum.modules;
    return LearningCurriculum.modulesForLevel(_selectedLevel!);
  }

  Future<void> _openModule(LearningModule module, {int initialLesson = 0}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ModuleLessonScreen(
          module: module,
          initialLessonIndex: initialLesson,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _confirmResetProgress() async {
    final l10n = LocaleService.instance.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('reset_progress_title')),
        content: Text(l10n.t('reset_progress_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.t('btn_cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.t('btn_reset')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await LearningProgressService.instance.resetProgress();
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t('reset_progress_notice'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final progressService = LearningProgressService.instance;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Learning Modules')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final completed = progressService.completedCount;
    final total = progressService.totalCount;
    final overallPercent = (progressService.overallProgress * 100).round();

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final loc = LocaleService.instance.l10n;
        return Scaffold(
          appBar: AppBar(
            title: Text(loc.t('modules_title')),
            actions: [
              IconButton(
                tooltip: 'Offline Downloads & Sync',
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.offlineLearning),
                icon: const Icon(Icons.download_for_offline_outlined),
              ),
              const LanguageSwitcher(),
              if (completed > 0)
                IconButton(
                  tooltip: loc.t('btn_reset'),
                  onPressed: _confirmResetProgress,
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero Progress Banner
                        Container(
                          padding: const EdgeInsets.all(22),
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
                                loc.t('modules_eyebrow'),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                loc.t('modules_hero'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$completed/$total ($overallPercent%)',
                                style: const TextStyle(color: Colors.white, height: 1.4),
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progressService.overallProgress,
                                  minHeight: 10,
                                  backgroundColor: Colors.white24,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Level Progress Summary Row
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final levelCards = LearningLevel.values.map((level) {
                              final pct =
                                  (progressService.levelProgress(level) * 100).round();
                              final selected = _selectedLevel == level;
                              return LicensiaCard(
                                onTap: () => setState(() {
                                  _selectedLevel = selected ? null : level;
                                }),
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(level.icon, color: level.color, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            loc.levelLabel(level),
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(color: level.color),
                                          ),
                                        ),
                                        Text(
                                          '$pct%',
                                          style: theme.textTheme.labelLarge?.copyWith(
                                            color: level.color,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progressService.levelProgress(level),
                                        minHeight: 6,
                                        backgroundColor:
                                            level.color.withValues(alpha: 0.14),
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          level.color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList();

                            if (constraints.maxWidth >= 700) {
                              return Row(
                                children: levelCards
                                    .map(
                                      (c) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                          ),
                                          child: c,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            }
                            return Column(
                              children: levelCards
                                  .map(
                                    (c) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: c,
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Level Filter Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(loc.t('all_levels')),
                              selected: _selectedLevel == null,
                              onSelected: (_) => setState(() => _selectedLevel = null),
                            ),
                            ...LearningLevel.values.map(
                              (level) => ChoiceChip(
                                avatar: Icon(level.icon, size: 18, color: level.color),
                                label: Text(loc.levelLabel(level)),
                                selected: _selectedLevel == level,
                                onSelected: (_) =>
                                    setState(() => _selectedLevel = level),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Module Cards
                        ..._visibleModules.map((module) {
                          final doneCount =
                              progressService.completedLessonsInModule(module);
                          final totalLessons = module.lessons.length;
                          final modProgress = progressService.moduleProgress(module);
                          final isDone = progressService.isModuleCompleted(module);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: LicensiaCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: module.level.color
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          module.icon,
                                          color: module.level.color,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: module.level.color,
                                                    borderRadius:
                                                        BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    loc.levelLabel(module.level),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  '${module.totalMinutes} ${loc.t('min_short')} • $doneCount/$totalLessons',
                                                  style: theme.textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              loc.moduleTitle(module),
                                              style: theme.textTheme.titleLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              loc.moduleSubtitle(module),
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isDone)
                                        Icon(
                                          Icons.verified_rounded,
                                          color: module.level.color,
                                          size: 26,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: modProgress,
                                      minHeight: 7,
                                      backgroundColor:
                                          module.level.color.withValues(alpha: 0.14),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        module.level.color,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ...module.lessons.asMap().entries.map((entry) {
                                    final lessonIdx = entry.key;
                                    final lesson = entry.value;
                                    final lessonDone =
                                        progressService.isLessonCompleted(lesson.id);
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => _openModule(
                                        module,
                                        initialLesson: lessonIdx,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              lessonDone
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                      .radio_button_unchecked_rounded,
                                              color: lessonDone
                                                  ? module.level.color
                                                  : colors.outline,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                loc.lessonTitle(lesson),
                                                style: theme.textTheme.bodyLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${lesson.durationMinutes} ${loc.t('min_short')}',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.icon(
                                      onPressed: () => _openModule(module),
                                      icon: Icon(
                                        isDone
                                            ? Icons.replay_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                                      label: Text(
                                        isDone
                                            ? loc.t('btn_review_module')
                                            : doneCount > 0
                                                ? loc.t('btn_continue_module')
                                                : loc.t('btn_start_module'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Interactive lesson reader with visual illustration, takeaways, practical example,
/// bookmarking, and persistent completion toggle.
class ModuleLessonScreen extends StatefulWidget {
  const ModuleLessonScreen({
    super.key,
    required this.module,
    this.initialLessonIndex = 0,
  });

  final LearningModule module;
  final int initialLessonIndex;

  @override
  State<ModuleLessonScreen> createState() => _ModuleLessonScreenState();
}

class _ModuleLessonScreenState extends State<ModuleLessonScreen> {
  late int _lessonIndex;
  final Set<String> _bookmarkedIds = <String>{};

  @override
  void initState() {
    super.initState();
    _lessonIndex = widget.initialLessonIndex.clamp(
      0,
      widget.module.lessons.length - 1,
    );
  }

  ModuleLesson get _lesson => widget.module.lessons[_lessonIndex];

  Future<void> _toggleComplete() async {
    final progressService = LearningProgressService.instance;
    final willComplete = !progressService.isLessonCompleted(_lesson.id);
    await progressService.setLessonCompleted(_lesson.id, willComplete);
    if (!mounted) return;
    final loc = LocaleService.instance.l10n;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          loc.lessonCompletionNotice(loc.lessonTitle(_lesson), willComplete),
        ),
      ),
    );
  }

  Future<void> _bookmarkLesson() async {
    final loc = LocaleService.instance.l10n;
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: 'lesson-${_lesson.id}',
        title: loc.lessonTitle(_lesson),
        category: '${loc.levelLabel(widget.module.level)} Module',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _bookmarkedIds.add(_lesson.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(loc.bookmarkSavedNotice(loc.lessonTitle(_lesson)))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = !ResponsiveLayout.isMobile(context);
    final accent = widget.module.level.color;
    final isDone = LearningProgressService.instance.isLessonCompleted(_lesson.id);
    final isBookmarked = _bookmarkedIds.contains(_lesson.id);

    return ListenableBuilder(
      listenable: Listenable.merge([
        LocaleService.instance,
        BookmarksNotesService.instance,
      ]),
      builder: (context, _) {
        final loc = LocaleService.instance.l10n;
        final isFavorite =
            BookmarksNotesService.instance.isLessonFavorite(_lesson.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(loc.moduleTitle(widget.module)),
            actions: [
              const LanguageSwitcher(),
              IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Favorite lesson',
                onPressed: () => BookmarksNotesService.instance
                    .toggleFavoriteLesson(_lesson.id),
                icon: Icon(
                  isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFavorite ? const Color(0xFFD97706) : null,
                ),
              ),
              IconButton(
                tooltip: loc.t('profile_bookmarks'),
                onPressed: _bookmarkLesson,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: AnimatedFadeSlide(
                    key: ValueKey('${_lesson.id}-${loc.language.code}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Lesson switcher chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(widget.module.lessons.length, (i) {
                            final item = widget.module.lessons[i];
                            final itemDone = LearningProgressService.instance
                                .isLessonCompleted(item.id);
                            return ChoiceChip(
                              avatar: Icon(
                                itemDone
                                    ? Icons.check_circle_rounded
                                    : Icons.article_outlined,
                                size: 16,
                                color: itemDone ? accent : null,
                              ),
                              label: Text('${loc.t('lesson_label')} ${i + 1}'),
                              selected: i == _lessonIndex,
                              onSelected: (_) => setState(() => _lessonIndex = i),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),

                        // Main Lesson Card
                        LicensiaCard(
                          padding: const EdgeInsets.all(22),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final sideBySide = constraints.maxWidth >= 680;
                              final illustration = _LessonIllustration(
                                lesson: _lesson,
                                accent: accent,
                              );

                              final body = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Chip(
                                        label: Text(
                                          loc.levelLabel(widget.module.level),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      Chip(
                                        avatar: const Icon(
                                          Icons.schedule_outlined,
                                          size: 16,
                                        ),
                                        label: Text(
                                          '${_lesson.durationMinutes} ${loc.t('min_short')}',
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    loc.lessonTitle(_lesson),
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    loc.lessonSummary(_lesson),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 12),
                                  SpeakButton(
                                    id: 'lesson-tts-${_lesson.id}',
                                    text:
                                        '${loc.lessonTitle(_lesson)}. ${loc.lessonSummary(_lesson)}. '
                                        '${loc.lessonTakeaways(_lesson).join('. ')}. '
                                        '${loc.lessonExampleTitle(_lesson)}: ${loc.lessonExampleBody(_lesson)}',
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    loc.t('key_takeaways'),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  ...loc.lessonTakeaways(_lesson).map(
                                    (point) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            size: 18,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              point,
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Practical Example Box
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.lightbulb_outline_rounded,
                                              color: accent,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                loc.lessonExampleTitle(_lesson),
                                                style: theme.textTheme.titleMedium
                                                    ?.copyWith(color: accent),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          loc.lessonExampleBody(_lesson),
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Pro Tip Box
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.tips_and_updates_outlined,
                                          size: 18,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${loc.t('pro_tip_prefix')}: ${loc.lessonProTip(_lesson)}',
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );

                              if (sideBySide) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(width: 230, child: illustration),
                                    const SizedBox(width: 22),
                                    Expanded(child: body),
                                  ],
                                );
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  illustration,
                                  const SizedBox(height: 18),
                                  body,
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Action Footer
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            FilledButton.icon(
                              onPressed: _toggleComplete,
                              style: isDone
                                  ? FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF16A34A),
                                    )
                                  : null,
                              icon: Icon(
                                isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.task_alt_rounded,
                              ),
                              label: Text(
                                isDone
                                    ? loc.t('btn_completed_undo')
                                    : loc.t('btn_mark_complete'),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _lessonIndex > 0
                                      ? () => setState(() => _lessonIndex--)
                                      : null,
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  label: Text(loc.t('btn_previous')),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonalIcon(
                                  onPressed: _lessonIndex <
                                          widget.module.lessons.length - 1
                                      ? () => setState(() => _lessonIndex++)
                                      : null,
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: Text(loc.t('btn_next_lesson')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Visual concept illustration for each module lesson.
class _LessonIllustration extends StatelessWidget {
  const _LessonIllustration({
    required this.lesson,
    required this.accent,
  });

  final ModuleLesson lesson;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.14),
            accent.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(lesson.illustrationIcon, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
            child: Text(
              lesson.illustrationFlowFrom,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Icon(Icons.arrow_downward_rounded, color: accent, size: 20),
          const SizedBox(height: 6),
          Text(
            lesson.illustrationFlowTo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
