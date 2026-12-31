import 'package:material_ui/material_ui.dart';

import '../models/quiz_models.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/locale_service.dart';
import '../services/profile_service.dart';
import '../services/recommendation_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Hub for browsing and launching Multiple-Choice, True/False, Scenario-Based,
/// and Mixed quizzes, plus viewing saved quiz history.
class QuizHubScreen extends StatefulWidget {
  const QuizHubScreen({super.key});

  @override
  State<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends State<QuizHubScreen> {
  String _selectedFilter = 'All';
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.instance.loadProfile();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  List<QuizPack> get _visiblePacks {
    if (_selectedFilter == 'All') return QuizCatalog.packs;
    return QuizCatalog.packs
        .where((p) => p.category == _selectedFilter)
        .toList();
  }

  Future<void> _startQuiz(QuizPack pack) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(pack: pack),
      ),
    );
    await _loadProfile();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final profile = _profile ?? ProfileService.instance.currentProfile;
    final passedCount = profile.quizHistory.where((q) => q.passed).length;

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final l10n = LocaleService.instance.l10n;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.t('quizzes_title')),
            actions: [
              const LanguageSwitcher(),
              if (isWide)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.assessments),
                    icon: const Icon(Icons.assessment_outlined, size: 18),
                    label: Text(l10n.t('btn_pre_post')),
                  ),
                )
              else
                IconButton(
                  tooltip: l10n.t('btn_pre_post'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.assessments),
                  icon: const Icon(Icons.assessment_outlined),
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
                        // Hero Banner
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
                                l10n.t('quizzes_eyebrow'),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.t('quizzes_hero'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.t('quizzes_hero_sub'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // KPI Stats
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final tiles = [
                              StatTile(
                                title: l10n.t('quiz_avg_score'),
                                value: '${profile.averageQuizScore}%',
                                subtitle: '${profile.quizHistory.length} ${l10n.t('quiz_taken')}',
                                icon: Icons.insights_rounded,
                              ),
                              StatTile(
                                title: l10n.t('quiz_taken'),
                                value: '${profile.quizHistory.length}',
                                subtitle: '$passedCount ${l10n.t('quiz_pass_badge')} (70%+)',
                                icon: Icons.quiz_outlined,
                              ),
                            ];
                            if (constraints.maxWidth >= 600) {
                              return Row(
                                children: [
                                  Expanded(child: tiles[0]),
                                  const SizedBox(width: 12),
                                  Expanded(child: tiles[1]),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                tiles[0],
                                const SizedBox(height: 10),
                                tiles[1],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Filter Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: QuizCatalog.filterCategories.map((cat) {
                            return ChoiceChip(
                              label: Text(l10n.quizFilterLabel(cat)),
                              selected: _selectedFilter == cat,
                              onSelected: (_) =>
                                  setState(() => _selectedFilter = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),

                        // Quiz Pack Cards
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth >= 760 ? 2 : 1;
                            final width =
                                (constraints.maxWidth - (cols - 1) * 14) / cols;

                            return Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: _visiblePacks.map((pack) {
                                return SizedBox(
                                  width: width,
                                  child: LicensiaCard(
                                    onTap: () => _startQuiz(pack),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: pack.accent
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                pack.icon,
                                                color: pack.accent,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${l10n.quizFilterLabel(pack.category)} • ${l10n.difficultyLabel(pack.difficulty)}',
                                                    style: theme
                                                        .textTheme.labelSmall
                                                        ?.copyWith(
                                                      color: pack.accent,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  Text(
                                                    l10n.quizPackTitle(pack),
                                                    style: theme
                                                        .textTheme.titleMedium,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          l10n.quizPackSubtitle(pack),
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 14),
                                        Wrap(
                                          spacing: 10,
                                          runSpacing: 8,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          alignment:
                                              WrapAlignment.spaceBetween,
                                          children: [
                                            Chip(
                                              label: Text(
                                                '${pack.questions.length} ${l10n.t('quiz_questions_label')}',
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            FilledButton.icon(
                                              onPressed: () => _startQuiz(pack),
                                              icon: const Icon(
                                                Icons.play_arrow_rounded,
                                                size: 18,
                                              ),
                                              label: Text(
                                                l10n.t('btn_start_quiz'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Recent Quiz History
                        Text(
                          l10n.t('quiz_recent_history'),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        LicensiaCard(
                          child: profile.quizHistory.isEmpty
                              ? Text(
                                  l10n.t('quizzes_hero_sub'),
                                  style: theme.textTheme.bodyMedium,
                                )
                              : Column(
                                  children:
                                      profile.quizHistory.take(6).map((entry) {
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceContainerLow,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              entry.passed
                                                  ? Icons.check_circle_rounded
                                                  : Icons.refresh_rounded,
                                              color: entry.passed
                                                  ? const Color(0xFF16A34A)
                                                  : const Color(0xFFD97706),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    entry.title,
                                                    style: theme
                                                        .textTheme.bodyLarge
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${entry.score}/${entry.totalQuestions} • ${_formatDate(entry.completedAt)}',
                                                    style: theme
                                                        .textTheme.bodySmall,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Chip(
                                              label: Text(
                                                '${entry.percentage.round()}% ${entry.passed ? l10n.t('quiz_pass_badge') : l10n.t('quiz_review_badge')}',
                                              ),
                                              backgroundColor: entry.passed
                                                  ? colors.primaryContainer
                                                  : colors.errorContainer,
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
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
      },
    );
  }
}

/// Interactive Quiz Runner with instant answer feedback, automatic scoring,
/// persistent history saving, and a complete Answer Review screen.
class QuizRunnerScreen extends StatefulWidget {
  const QuizRunnerScreen({super.key, required this.pack});

  final QuizPack pack;

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = <int, int>{};
  bool _answerChecked = false;
  bool _finished = false;

  QuizQuestion get _question => widget.pack.questions[_currentIndex];

  int get _score {
    int total = 0;
    for (int i = 0; i < widget.pack.questions.length; i++) {
      if (_selectedAnswers[i] == widget.pack.questions[i].correctIndex) {
        total++;
      }
    }
    return total;
  }

  void _selectOption(int optionIndex) {
    if (_answerChecked) return;
    setState(() {
      _selectedAnswers[_currentIndex] = optionIndex;
    });
  }

  void _checkAnswer() {
    if (!_selectedAnswers.containsKey(_currentIndex)) return;
    setState(() => _answerChecked = true);
  }

  Future<void> _nextOrFinish() async {
    if (_currentIndex < widget.pack.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _answerChecked = false;
      });
      return;
    }

    final finalScore = _score;
    final List<String> correctIds = [];
    final List<String> incorrectIds = [];
    for (int i = 0; i < widget.pack.questions.length; i++) {
      final q = widget.pack.questions[i];
      if (_selectedAnswers[i] == q.correctIndex) {
        correctIds.add(q.id);
      } else {
        incorrectIds.add(q.id);
      }
    }
    await RecommendationService.instance.recordQuestionOutcomes(
      correctIds: correctIds,
      incorrectIds: incorrectIds,
    );

    final loc = LocaleService.instance.l10n;
    await ProfileService.instance.addQuizEntry(
      QuizHistoryEntry(
        id: '${widget.pack.id}-${DateTime.now().millisecondsSinceEpoch}',
        title: loc.quizPackTitle(widget.pack),
        score: finalScore,
        totalQuestions: widget.pack.questions.length,
        completedAt: DateTime.now(),
      ),
    );

    if (!mounted) return;
    setState(() => _finished = true);
  }

  void _retake() {
    setState(() {
      _currentIndex = 0;
      _selectedAnswers.clear();
      _answerChecked = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        if (_finished) {
          return _buildResultsAndReview(context);
        }
        return _buildQuestionView(context);
      },
    );
  }

  Widget _buildQuestionView(BuildContext context) {
    final l10n = LocaleService.instance.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final total = widget.pack.questions.length;
    final selected = _selectedAnswers[_currentIndex];
    final isCorrect = selected == _question.correctIndex;
    final options = l10n.questionOptions(_question);
    final scenario = l10n.questionScenario(_question);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quizPackTitle(widget.pack)),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: AnimatedFadeSlide(
                key: ValueKey('${_question.id}-${l10n.language.code}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Progress Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_currentIndex + 1} / $total',
                          style: theme.textTheme.titleMedium,
                        ),
                        Chip(
                          avatar: Icon(
                            _question.type.icon,
                            size: 16,
                            color: _question.type.color,
                          ),
                          label: Text(l10n.quizTypeLabel(_question.type)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (_currentIndex + 1) / total,
                        minHeight: 8,
                        backgroundColor: colors.primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Question Card
                    LicensiaCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (scenario != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _question.type.color
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _question.type.color
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.t('quiz_scenario_badge'),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: _question.type.color,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    scenario,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          Text(
                            l10n.questionPrompt(_question),
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 18),

                          // Answer Options
                          ...options.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final optionText = entry.value;
                            final isSelected = selected == idx;
                            final isCorrectOption = idx == _question.correctIndex;

                            Color borderColor = colors.outlineVariant;
                            Color? bgColor;
                            IconData leadingIcon =
                                Icons.radio_button_unchecked_rounded;
                            Color iconColor = colors.outline;

                            if (_answerChecked) {
                              if (isCorrectOption) {
                                borderColor = const Color(0xFF16A34A);
                                bgColor = const Color(0xFF16A34A)
                                    .withValues(alpha: 0.10);
                                leadingIcon = Icons.check_circle_rounded;
                                iconColor = const Color(0xFF16A34A);
                              } else if (isSelected && !isCorrectOption) {
                                borderColor = const Color(0xFFDC2626);
                                bgColor = const Color(0xFFDC2626)
                                    .withValues(alpha: 0.10);
                                leadingIcon = Icons.cancel_rounded;
                                iconColor = const Color(0xFFDC2626);
                              }
                            } else if (isSelected) {
                              borderColor = colors.primary;
                              bgColor = colors.primaryContainer
                                  .withValues(alpha: 0.45);
                              leadingIcon = Icons.radio_button_checked_rounded;
                              iconColor = colors.primary;
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _selectOption(idx),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: borderColor,
                                      width: isSelected ||
                                              (_answerChecked && isCorrectOption)
                                          ? 1.8
                                          : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(leadingIcon, color: iconColor),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          optionText,
                                          style: theme.textTheme.bodyLarge,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Instant Explanation Box
                          if (_answerChecked) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: (isCorrect
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFFD97706))
                                    .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        isCorrect
                                            ? Icons.check_circle_rounded
                                            : Icons.info_outline_rounded,
                                        color: isCorrect
                                            ? const Color(0xFF16A34A)
                                            : const Color(0xFFD97706),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        isCorrect
                                            ? l10n.t('quiz_correct')
                                            : l10n.t('quiz_incorrect'),
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.questionExplanation(_question),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Action Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: !_answerChecked
                          ? FilledButton.icon(
                              onPressed: selected != null ? _checkAnswer : null,
                              icon: const Icon(Icons.fact_check_outlined),
                              label: Text(l10n.t('btn_check_answer')),
                            )
                          : FilledButton.icon(
                              onPressed: _nextOrFinish,
                              icon: Icon(
                                _currentIndex < total - 1
                                    ? Icons.arrow_forward_rounded
                                    : Icons.emoji_events_outlined,
                              ),
                              label: Text(
                                _currentIndex < total - 1
                                    ? l10n.t('btn_next_question')
                                    : l10n.t('btn_view_results'),
                              ),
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

  Widget _buildResultsAndReview(BuildContext context) {
    final l10n = LocaleService.instance.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final total = widget.pack.questions.length;
    final score = _score;
    final pct = total == 0 ? 0 : ((score / total) * 100).round();
    final passed = pct >= 70;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t('quiz_results_title')),
        actions: const [LanguageSwitcher()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: AnimatedFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Score Summary Banner
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: passed
                              ? [const Color(0xFF1565C0), const Color(0xFF16A34A)]
                              : [colors.primary, const Color(0xFFD97706)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            passed
                                ? Icons.emoji_events_rounded
                                : Icons.school_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            passed
                                ? l10n.t('quiz_passed')
                                : l10n.t('quiz_keep_practicing'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$score / $total ($pct%) — ${l10n.t('quiz_saved_notice')}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: _retake,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: colors.primary,
                                ),
                                icon: const Icon(Icons.replay_rounded),
                                label: Text(l10n.t('btn_retake_quiz')),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).pop(),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: Text(l10n.t('btn_back_quizzes')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Full Answer Review
                    Text(
                      l10n.t('quiz_answer_review'),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...widget.pack.questions.asMap().entries.map((entry) {
                      final i = entry.key;
                      final q = entry.value;
                      final userIdx = _selectedAnswers[i];
                      final correct = userIdx == q.correctIndex;
                      final badgeColor = correct
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626);
                      final opts = l10n.questionOptions(q);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LicensiaCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    correct
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: badgeColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Q${i + 1}: ${l10n.questionPrompt(q)}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${l10n.t('quiz_your_answer')}: ${userIdx != null ? opts[userIdx] : '—'}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: badgeColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (!correct) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.t('quiz_correct_answer')}: ${opts[q.correctIndex]}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF16A34A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l10n.questionExplanation(q),
                                  style: theme.textTheme.bodySmall,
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
  }
}
