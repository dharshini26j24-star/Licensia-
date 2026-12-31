import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../services/analytics_service.dart';
import '../services/locale_service.dart';
import '../widgets/analytics_charts.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Comprehensive Learner Progress Report & Analytics screen displaying quiz scores,
/// completed lessons, learning time, topic-wise performance, and improvement charts.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  LearnerAnalyticsReport? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final report = await AnalyticsService.instance.buildLearnerReport();
    if (!mounted) return;
    setState(() {
      _report = report;
      _loading = false;
    });
  }

  Future<void> _copyReport(LearnerAnalyticsReport report) async {
    await Clipboard.setData(ClipboardData(text: report.toSummaryText()));
    if (!mounted) return;
    final isTamil = LocaleService.instance.isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil
              ? 'முன்னேற்ற அறிக்கை நகலெடுக்கப்பட்டது'
              : 'Progress report copied to clipboard',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading || _report == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analytics & Reports')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final report = _report!;

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final isTamil = LocaleService.instance.isTamil;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              isTamil ? 'பகுப்பாய்வு & அறிக்கைகள்' : 'Analytics & Progress Reports',
            ),
            actions: [
              IconButton(
                tooltip: isTamil ? 'அறிக்கையை நகலெடு' : 'Copy report summary',
                onPressed: () => _copyReport(report),
                icon: const Icon(Icons.copy_rounded),
              ),
              const LanguageSwitcher(),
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
                                Text(
                                  isTamil
                                      ? 'கற்றல் செயல்திறன் அறிக்கை'
                                      : 'LEARNER PROGRESS REPORT',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  report.learnerName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isTamil
                                      ? 'வினாடி வினா மதிப்பெண்கள், முடித்த பாடங்கள், கற்றல் நேரம் மற்றும் தலைப்பு வாரியான முன்னேற்றம்.'
                                      : 'Track quiz scores, completed lessons, total study time, topic-wise mastery, and improvement charts.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: () => _copyReport(report),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: colors.primary,
                                      ),
                                      icon: const Icon(Icons.share_outlined),
                                      label: Text(
                                        isTamil
                                            ? 'அறிக்கையை ஏற்றுமதி செய்'
                                            : 'Export Report Summary',
                                      ),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(AppRoutes.admin),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(
                                          color: Colors.white70,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.admin_panel_settings_outlined,
                                      ),
                                      label: Text(
                                        isTamil
                                            ? 'நிர்வாக பகுப்பாய்வு'
                                            : 'Admin Analytics',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 4 KPI Metric Cards
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final tiles = [
                                StatTile(
                                  title: isTamil
                                      ? 'சராசரி மதிப்பெண்'
                                      : 'Avg Quiz Score',
                                  value: '${report.averageQuizScore}%',
                                  subtitle:
                                      'Best: ${report.bestQuizScore}% (${report.quizzesCompleted} taken)',
                                  icon: Icons.quiz_outlined,
                                ),
                                StatTile(
                                  title: isTamil
                                      ? 'முடித்த பாடங்கள்'
                                      : 'Completed Lessons',
                                  value:
                                      '${report.completedLessons}/${report.totalLessons}',
                                  subtitle:
                                      '${report.lessonCompletionPercent.round()}% curriculum',
                                  icon: Icons.school_outlined,
                                ),
                                StatTile(
                                  title: isTamil
                                      ? 'கற்றல் நேரம்'
                                      : 'Learning Time',
                                  value: '${report.totalLearningMinutes} min',
                                  subtitle: isTamil
                                      ? 'பாடங்கள் + தேர்வுகள்'
                                      : 'Lessons + quizzes',
                                  icon: Icons.schedule_rounded,
                                ),
                                StatTile(
                                  title: isTamil
                                      ? 'முன்னேற்றம்'
                                      : 'Pre → Post Gain',
                                  value: report.improvementPoints == null
                                      ? '—'
                                      : '${report.improvementPoints! >= 0 ? '+' : ''}${report.improvementPoints!.round()}%',
                                  subtitle: report.improvementPoints == null
                                      ? 'Take Pre & Post Test'
                                      : 'Measured growth',
                                  icon: Icons.trending_up_rounded,
                                ),
                              ];

                              final cols = constraints.maxWidth >= 900
                                  ? 4
                                  : constraints.maxWidth >= 560
                                      ? 2
                                      : 1;
                              final width =
                                  (constraints.maxWidth - (cols - 1) * 12) /
                                      cols;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: tiles
                                    .map((t) => SizedBox(width: width, child: t))
                                    .toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 20),

                          // Charts Row: Score Trend + Pre/Post Comparison
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final trendCard = LicensiaCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.show_chart_rounded,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            isTamil
                                                ? 'மதிப்பெண் முன்னேற்ற வரைபடம்'
                                                : 'Quiz Score Trend Chart',
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isTamil
                                          ? 'பச்சைக் கோடு = 70% தேர்ச்சி இலக்கு'
                                          : 'Green guideline indicates 70% mastery threshold',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 12),
                                    ScoreTrendLineChart(
                                      points: report.scoreTrend,
                                    ),
                                  ],
                                ),
                              );

                              final improvementCard = LicensiaCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.bar_chart_rounded,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            isTamil
                                                ? 'முன் & பின் தேர்வு ஒப்பீடு'
                                                : 'Pre-Test vs Post-Test Growth',
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    PrePostComparisonChart(
                                      prePercent: report.preTestPercent,
                                      postPercent: report.postTestPercent,
                                      improvementPoints:
                                          report.improvementPoints,
                                    ),
                                    const SizedBox(height: 14),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () => Navigator.of(context)
                                            .pushNamed(AppRoutes.assessments),
                                        icon: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          isTamil
                                              ? 'தேர்வுகளுக்குச் செல்'
                                              : 'Open Assessments',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (constraints.maxWidth >= 780) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 6, child: trendCard),
                                    const SizedBox(width: 16),
                                    Expanded(flex: 5, child: improvementCard),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  trendCard,
                                  const SizedBox(height: 16),
                                  improvementCard,
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 20),

                          // Topic-Wise Performance Bar Chart
                          LicensiaCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.donut_large_rounded,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isTamil
                                            ? 'தலைப்பு வாரியான செயல்திறன்'
                                            : 'Topic-Wise Performance Breakdown',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                TopicBarChart(metrics: report.topicPerformance),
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
          ),
        );
      },
    );
  }
}
