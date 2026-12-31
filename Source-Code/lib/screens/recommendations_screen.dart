import 'package:material_ui/material_ui.dart';

import '../models/quiz_models.dart';
import '../services/recommendation_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';
import 'learning_modules_screen.dart';
import 'quiz_screen.dart';

/// Personalized Smart Recommendations screen suggesting lessons and targeted
/// practice questions based on quiz scores, completed topics, and missed answers.
class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  RecommendationReport? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final report = await RecommendationService.instance.generateReport();
    if (!mounted) return;
    setState(() {
      _report = report;
      _loading = false;
    });
  }

  Future<void> _openLesson(LessonRecommendation rec) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ModuleLessonScreen(
          module: rec.module,
          initialLessonIndex: rec.lessonIndex,
        ),
      ),
    );
    await _load();
  }

  Future<void> _startSmartDrill(List<PracticeRecommendation> items) async {
    if (items.isEmpty) return;
    final dynamicPack = QuizPack(
      id: 'smart-drill',
      title: 'Smart Practice Drill',
      subtitle: 'Personalized practice built from your performance and missed answers.',
      category: 'Smart Practice',
      difficulty: 'Adaptive',
      accent: const Color(0xFF1565C0),
      icon: Icons.auto_awesome_rounded,
      questions: items.map((e) => e.question).toList(),
    );

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizRunnerScreen(pack: dynamicPack),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading || _report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Smart Recommendations')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final report = _report!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Recommendations'),
        actions: [
          IconButton(
            tooltip: 'Refresh recommendations',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                            const Row(
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'ADAPTIVE LEARNING PATH',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Personalized Next Steps For You',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              report.missedCount > 0
                                  ? 'We found ${report.missedCount} missed '
                                      '${report.missedCount == 1 ? 'question' : 'questions'} '
                                      'and built a targeted lesson and practice plan to help you master them.'
                                  : 'Your recommendations adapt automatically to your quiz scores, '
                                      'assessment weak areas, and completed lessons.',
                              style: const TextStyle(
                                color: Colors.white,
                                height: 1.4,
                              ),
                            ),
                            if (report.practiceQuestions.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () =>
                                    _startSmartDrill(report.practiceQuestions),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: colors.primary,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(
                                  'Start Smart Practice Drill (${report.practiceQuestions.length} Qs)',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Adaptive Signals KPI Row
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tiles = [
                            StatTile(
                              title: 'Missed Questions',
                              value: '${report.missedCount}',
                              subtitle: report.missedCount == 0
                                  ? 'All caught up!'
                                  : 'Queued for review',
                              icon: Icons.error_outline_rounded,
                            ),
                            StatTile(
                              title: 'Weak Domains',
                              value: '${report.weakDomainCount}',
                              subtitle: 'Below 80% mastery',
                              icon: Icons.track_changes_rounded,
                            ),
                            StatTile(
                              title: 'Modules Progress',
                              value:
                                  '${report.completedLessonCount}/${report.totalLessonCount}',
                              subtitle: 'Avg quiz: ${report.averageQuizScore}%',
                              icon: Icons.school_outlined,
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
                      const SizedBox(height: 22),

                      // Recommended Lessons Section
                      Row(
                        children: [
                          Icon(Icons.menu_book_rounded, color: colors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Recommended Lessons',
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (report.lessons.isEmpty)
                        LicensiaCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF16A34A),
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'You have completed all lessons with no unresolved errors! Great mastery.',
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...report.lessons.map(
                          (rec) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: LicensiaCard(
                              onTap: () => _openLesson(rec),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _PriorityPill(priority: rec.priority),
                                      Chip(
                                        label: Text(rec.module.level.label),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      Text(
                                        '${rec.lesson.durationMinutes} min',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    rec.lesson.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rec.module.title,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: rec.priority.color
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.lightbulb_outline_rounded,
                                          size: 16,
                                          color: rec.priority.color,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            rec.reason,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton.tonalIcon(
                                      onPressed: () => _openLesson(rec),
                                      icon: const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Study Lesson'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),

                      // Recommended Practice Questions Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.quiz_outlined, color: colors.primary),
                              const SizedBox(width: 8),
                              Text(
                                'Recommended Practice Questions',
                                style: theme.textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...report.practiceQuestions.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: LicensiaCard(
                            onTap: () => _startSmartDrill([item]),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _PriorityPill(priority: item.priority),
                                    Chip(
                                      avatar: Icon(
                                        item.question.type.icon,
                                        size: 14,
                                        color: item.question.type.color,
                                      ),
                                      label: Text(item.question.type.label),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${idx + 1}. ${item.question.prompt}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.reason,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => _startSmartDrill([item]),
                                      icon: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Practice'),
                                    ),
                                  ],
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
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.priority});

  final RecommendationPriority priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: priority.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: priority.color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
