import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Displays the user's quiz history, score summary, and quick launch into quizzes.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  UserProfile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await ProfileService.instance.loadProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  Future<void> _openQuizzes() async {
    await Navigator.of(context).pushNamed(AppRoutes.quiz);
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

    if (_loading || _profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz History')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final profile = _profile!;
    final passedCount = profile.quizHistory.where((q) => q.passed).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz History'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _openQuizzes,
              icon: const Icon(Icons.quiz_outlined, size: 18),
              label: const Text('Take Quiz'),
            ),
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
                constraints: const BoxConstraints(maxWidth: 960),
                child: AnimatedFadeSlide(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tiles = [
                            StatTile(
                              title: 'Average Score',
                              value: '${profile.averageQuizScore}%',
                              subtitle: 'Automatic scoring',
                              icon: Icons.insights_rounded,
                            ),
                            StatTile(
                              title: 'Completed Quizzes',
                              value: '${profile.quizHistory.length}',
                              subtitle: '$passedCount passed (70%+)',
                              icon: Icons.history_edu_rounded,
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
                      const SizedBox(height: 18),
                      if (profile.quizHistory.isEmpty)
                        LicensiaCard(
                          child: Column(
                            children: [
                              Icon(
                                Icons.quiz_outlined,
                                size: 42,
                                color: colors.primary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No quiz attempts yet',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Take a Multiple-Choice, True/False, or Scenario quiz to start tracking your results.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                onPressed: _openQuizzes,
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Start a Quiz'),
                              ),
                            ],
                          ),
                        )
                      else
                        ...profile.quizHistory.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: LicensiaCard(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (entry.passed
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFD97706))
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      entry.passed
                                          ? Icons.emoji_events_outlined
                                          : Icons.refresh_rounded,
                                      color: entry.passed
                                          ? const Color(0xFF16A34A)
                                          : const Color(0xFFD97706),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.title,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Score: ${entry.score}/${entry.totalQuestions} • ${_formatDate(entry.completedAt)}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      '${entry.percentage.round()}% ${entry.passed ? 'Pass' : 'Review'}',
                                    ),
                                    backgroundColor: entry.passed
                                        ? colors.primaryContainer
                                        : colors.errorContainer,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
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
      ),
    );
  }
}
