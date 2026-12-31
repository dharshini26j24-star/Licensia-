import 'package:material_ui/material_ui.dart';

import '../models/assessment_models.dart';
import '../routes/app_routes.dart';
import '../services/assessment_service.dart';
import '../services/recommendation_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Pre-Test and Post-Test hub with side-by-side result comparison,
/// improvement percentages, domain analytics, and areas requiring improvement.
class AssessmentHubScreen extends StatefulWidget {
  const AssessmentHubScreen({super.key});

  @override
  State<AssessmentHubScreen> createState() => _AssessmentHubScreenState();
}

class _AssessmentHubScreenState extends State<AssessmentHubScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await AssessmentService.instance.loadResults();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _startAssessment(AssessmentType type) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AssessmentRunnerScreen(type: type),
      ),
    );
    await _load();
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

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pre-Test & Post-Test')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final service = AssessmentService.instance;
    final pre = service.preTestResult;
    final post = service.postTestResult;
    final improvement = service.improvementPoints;
    final comparisons = service.buildDomainComparisons();
    final weakAreas = service.areasRequiringImprovement;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-Test & Post-Test'),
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
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEARNING IMPACT ANALYTICS',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Pre-Test & Post-Test Assessments',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Take the Pre-Test before studying, complete your learning modules, '
                            'then take the Post-Test to measure score improvement and identify weak areas.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // KPI Comparison Row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final improvementText = improvement == null
                            ? '—'
                            : '${improvement >= 0 ? '+' : ''}${improvement.round()}%';
                        final improvementSubtitle = improvement == null
                            ? 'Complete both tests'
                            : improvement > 0
                                ? 'Knowledge gained!'
                                : improvement == 0
                                    ? 'Same as baseline'
                                    : 'Review weak topics';

                        final tiles = [
                          StatTile(
                            title: 'Pre-Test Score',
                            value: pre == null
                                ? 'Not taken'
                                : '${pre.percentage.round()}%',
                            subtitle: pre == null
                                ? 'Baseline assessment'
                                : '${pre.score}/${pre.totalQuestions} • ${_formatDate(pre.completedAt)}',
                            icon: Icons.assignment_outlined,
                          ),
                          StatTile(
                            title: 'Post-Test Score',
                            value: post == null
                                ? 'Not taken'
                                : '${post.percentage.round()}%',
                            subtitle: post == null
                                ? 'After learning'
                                : '${post.score}/${post.totalQuestions} • ${_formatDate(post.completedAt)}',
                            icon: Icons.assignment_turned_in_outlined,
                          ),
                          StatTile(
                            title: 'Improvement',
                            value: improvementText,
                            subtitle: improvementSubtitle,
                            icon: Icons.trending_up_rounded,
                          ),
                        ];

                        if (constraints.maxWidth >= 760) {
                          return Row(
                            children: tiles
                                .map(
                                  (t) => Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      child: t,
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        }
                        return Column(
                          children: tiles
                              .map(
                                (t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: t,
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // Assessment Launch Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final preCard = _AssessmentActionCard(
                          type: AssessmentType.preTest,
                          result: pre,
                          onStart: () => _startAssessment(AssessmentType.preTest),
                        );
                        final postCard = _AssessmentActionCard(
                          type: AssessmentType.postTest,
                          result: post,
                          onStart: () => _startAssessment(AssessmentType.postTest),
                        );

                        if (constraints.maxWidth >= 700) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: preCard),
                              const SizedBox(width: 14),
                              Expanded(child: postCard),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            preCard,
                            const SizedBox(height: 14),
                            postCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),

                    // Domain-by-Domain Comparison
                    Text(
                      'Topic Performance Comparison',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    LicensiaCard(
                      padding: const EdgeInsets.all(18),
                      child: (pre == null && post == null)
                          ? Text(
                              'Complete the Pre-Test or Post-Test above to unlock your topic-by-topic mastery breakdown.',
                              style: theme.textTheme.bodyMedium,
                            )
                          : Column(
                              children: comparisons.map((row) {
                                final delta = row.delta;
                                final deltaColor = delta == null
                                    ? colors.outline
                                    : delta >= 0
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFFDC2626);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            row.domain.icon,
                                            size: 18,
                                            color: colors.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              row.domain.label,
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                          ),
                                          if (delta != null)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: deltaColor
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '${delta >= 0 ? '+' : ''}${delta.round()}%',
                                                style: TextStyle(
                                                  color: deltaColor,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if (row.prePercentage != null)
                                        _DomainBar(
                                          label: 'Pre-Test',
                                          percentage: row.prePercentage!,
                                          color: AssessmentType.preTest.color,
                                        ),
                                      if (row.postPercentage != null) ...[
                                        const SizedBox(height: 6),
                                        _DomainBar(
                                          label: 'Post-Test',
                                          percentage: row.postPercentage!,
                                          color: AssessmentType.postTest.color,
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: 22),

                    // Areas Requiring Improvement
                    Text(
                      'Areas Requiring Improvement',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    LicensiaCard(
                      padding: const EdgeInsets.all(18),
                      child: (pre == null && post == null)
                          ? Text(
                              'Your personalized focus areas will appear here once you complete an assessment.',
                              style: theme.textTheme.bodyMedium,
                            )
                          : weakAreas.isEmpty
                              ? Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: Color(0xFF16A34A),
                                      size: 28,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Excellent! You scored 80% or higher across all 5 licensing competency areas.',
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ...weakAreas.map(
                                      (area) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD97706)
                                                .withValues(alpha: 0.08),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: const Color(0xFFD97706)
                                                  .withValues(alpha: 0.25),
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.priority_high_rounded,
                                                color: Color(0xFFD97706),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${area.domain.label} (${area.latestPercentage.round()}%)',
                                                      style: theme
                                                          .textTheme.titleMedium,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      area.domain.studyTip,
                                                      style: theme
                                                          .textTheme.bodyMedium,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 8,
                                      children: [
                                        FilledButton.icon(
                                          onPressed: () => Navigator.of(context)
                                              .pushNamed(AppRoutes.recommendations),
                                          icon: const Icon(
                                            Icons.auto_awesome_outlined,
                                          ),
                                          label: const Text(
                                            'View Smart Recommendations',
                                          ),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () => Navigator.of(context)
                                              .pushNamed(AppRoutes.learningModules),
                                          icon: const Icon(Icons.school_outlined),
                                          label: const Text(
                                            'Review Learning Modules',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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

class _AssessmentActionCard extends StatelessWidget {
  const _AssessmentActionCard({
    required this.type,
    required this.result,
    required this.onStart,
  });

  final AssessmentType type;
  final AssessmentResult? result;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final questions = AssessmentCatalog.questionsFor(type);

    return LicensiaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: type.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(type.icon, color: type.color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label, style: theme.textTheme.titleMedium),
                    Text(
                      '${questions.length} questions • 5 domains',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(type.subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Chip(
                label: Text(
                  result == null
                      ? 'Not Started'
                      : 'Latest: ${result!.score}/${result!.totalQuestions} (${result!.percentage.round()}%)',
                ),
                visualDensity: VisualDensity.compact,
              ),
              FilledButton.icon(
                onPressed: onStart,
                icon: Icon(
                  result == null
                      ? Icons.play_arrow_rounded
                      : Icons.replay_rounded,
                  size: 18,
                ),
                label: Text(result == null ? 'Start' : 'Retake'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DomainBar extends StatelessWidget {
  const _DomainBar({
    required this.label,
    required this.percentage,
    required this.color,
  });

  final String label;
  final double percentage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (percentage / 100.0).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 40,
          child: Text(
            '${percentage.round()}%',
            textAlign: TextAlign.end,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

/// Interactive runner for taking either the Pre-Test or Post-Test assessment.
class AssessmentRunnerScreen extends StatefulWidget {
  const AssessmentRunnerScreen({super.key, required this.type});

  final AssessmentType type;

  @override
  State<AssessmentRunnerScreen> createState() => _AssessmentRunnerScreenState();
}

class _AssessmentRunnerScreenState extends State<AssessmentRunnerScreen> {
  late final List<AssessmentQuestion> _questions;
  int _index = 0;
  final Map<int, int> _answers = <int, int>{};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _questions = AssessmentCatalog.questionsFor(widget.type);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);

    int totalCorrect = 0;
    final Map<CompetencyDomain, int> domainCorrect = {};
    final Map<CompetencyDomain, int> domainTotal = {};
    final List<String> correctIds = [];
    final List<String> incorrectIds = [];

    for (int i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      domainTotal[q.domain] = (domainTotal[q.domain] ?? 0) + 1;
      if (_answers[i] == q.correctIndex) {
        totalCorrect++;
        domainCorrect[q.domain] = (domainCorrect[q.domain] ?? 0) + 1;
        correctIds.add(q.id);
      } else {
        incorrectIds.add(q.id);
      }
    }

    await RecommendationService.instance.recordQuestionOutcomes(
      correctIds: correctIds,
      incorrectIds: incorrectIds,
    );

    final domainScores = CompetencyDomain.values
        .map(
          (d) => DomainScore(
            domain: d,
            correct: domainCorrect[d] ?? 0,
            total: domainTotal[d] ?? 0,
          ),
        )
        .toList();

    final result = AssessmentResult(
      type: widget.type,
      score: totalCorrect,
      totalQuestions: _questions.length,
      completedAt: DateTime.now(),
      domainScores: domainScores,
    );

    await AssessmentService.instance.saveResult(result);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.type.shortLabel} saved: ${result.score}/${result.totalQuestions} (${result.percentage.round()}%)',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final q = _questions[_index];
    final selected = _answers[_index];
    final isLast = _index == _questions.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text(widget.type.label)),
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
                key: ValueKey(q.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Question ${_index + 1} of ${_questions.length}',
                          style: theme.textTheme.titleMedium,
                        ),
                        Chip(
                          avatar: Icon(q.domain.icon, size: 16),
                          label: Text(q.domain.label),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (_index + 1) / _questions.length,
                        minHeight: 8,
                        backgroundColor: colors.primaryContainer,
                      ),
                    ),
                    const SizedBox(height: 18),
                    LicensiaCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(q.prompt, style: theme.textTheme.titleLarge),
                          const SizedBox(height: 18),
                          ...q.options.asMap().entries.map((entry) {
                            final optIdx = entry.key;
                            final text = entry.value;
                            final isSelected = selected == optIdx;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    setState(() => _answers[_index] = optIdx),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colors.primaryContainer
                                            .withValues(alpha: 0.45)
                                        : null,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? colors.primary
                                          : colors.outlineVariant,
                                      width: isSelected ? 1.8 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons
                                                .radio_button_unchecked_rounded,
                                        color: isSelected
                                            ? colors.primary
                                            : colors.outline,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          text,
                                          style: theme.textTheme.bodyLarge,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _index > 0 && !_submitting
                              ? () => setState(() => _index--)
                              : null,
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Previous'),
                        ),
                        FilledButton.icon(
                          onPressed: selected == null || _submitting
                              ? null
                              : () {
                                  if (isLast) {
                                    _submit();
                                  } else {
                                    setState(() => _index++);
                                  }
                                },
                          icon: Icon(
                            isLast
                                ? Icons.check_circle_outline_rounded
                                : Icons.arrow_forward_rounded,
                          ),
                          label: Text(
                            isLast
                                ? 'Submit ${widget.type.shortLabel}'
                                : 'Next Question',
                          ),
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
  }
}
