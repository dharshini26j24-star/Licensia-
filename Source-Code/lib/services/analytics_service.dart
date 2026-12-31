import '../models/learning_module.dart';
import 'admin_service.dart';
import 'assessment_service.dart';
import 'learning_progress_service.dart';
import 'profile_service.dart';

/// Single point on a chronological score improvement trend chart.
class ScoreTrendPoint {
  const ScoreTrendPoint({
    required this.label,
    required this.percentage,
    required this.date,
  });

  final String label;
  final double percentage;
  final DateTime date;
}

/// Topic-wise performance entry combining curriculum completion & assessment scores.
class TopicPerformanceMetric {
  const TopicPerformanceMetric({
    required this.topic,
    required this.percentage,
    required this.detail,
  });

  final String topic;
  final double percentage;
  final String detail;
}

/// Comprehensive learner analytics report.
class LearnerAnalyticsReport {
  const LearnerAnalyticsReport({
    required this.learnerName,
    required this.averageQuizScore,
    required this.bestQuizScore,
    required this.quizzesCompleted,
    required this.completedLessons,
    required this.totalLessons,
    required this.totalLearningMinutes,
    required this.preTestPercent,
    required this.postTestPercent,
    required this.improvementPoints,
    required this.topicPerformance,
    required this.scoreTrend,
  });

  final String learnerName;
  final int averageQuizScore;
  final int bestQuizScore;
  final int quizzesCompleted;
  final int completedLessons;
  final int totalLessons;
  final int totalLearningMinutes;
  final double? preTestPercent;
  final double? postTestPercent;
  final double? improvementPoints;
  final List<TopicPerformanceMetric> topicPerformance;
  final List<ScoreTrendPoint> scoreTrend;

  double get lessonCompletionPercent =>
      totalLessons == 0 ? 0.0 : (completedLessons / totalLessons) * 100.0;

  /// Generates a plain-text summary suitable for clipboard export/sharing.
  String toSummaryText() {
    final buf = StringBuffer()
      ..writeln('LICENSIA Progress Report — $learnerName')
      ..writeln('Completed Lessons: $completedLessons/$totalLessons (${lessonCompletionPercent.round()}%)')
      ..writeln('Estimated Learning Time: $totalLearningMinutes min')
      ..writeln('Quizzes Completed: $quizzesCompleted (Avg: $averageQuizScore%, Best: $bestQuizScore%)');
    if (preTestPercent != null || postTestPercent != null) {
      buf.writeln(
        'Assessments: Pre-Test ${preTestPercent?.round() ?? '—'}% → Post-Test ${postTestPercent?.round() ?? '—'}%'
        '${improvementPoints != null ? ' (${improvementPoints! >= 0 ? '+' : ''}${improvementPoints!.round()}%)' : ''}',
      );
    }
    buf.writeln('Topic Performance:');
    for (final t in topicPerformance) {
      buf.writeln('  - ${t.topic}: ${t.percentage.round()}% (${t.detail})');
    }
    return buf.toString().trim();
  }
}

/// Platform-wide administrator analytics report.
class AdminAnalyticsReport {
  const AdminAnalyticsReport({
    required this.totalUsers,
    required this.activeUsers,
    required this.adminCount,
    required this.moderatorCount,
    required this.learnerCount,
    required this.totalLessons,
    required this.totalLicences,
    required this.totalMaterials,
    required this.publishedMaterials,
    required this.totalQuizQuestions,
    required this.averageLessonsPerUser,
    required this.topLearners,
  });

  final int totalUsers;
  final int activeUsers;
  final int adminCount;
  final int moderatorCount;
  final int learnerCount;
  final int totalLessons;
  final int totalLicences;
  final int totalMaterials;
  final int publishedMaterials;
  final int totalQuizQuestions;
  final double averageLessonsPerUser;
  final List<AdminUserRecord> topLearners;

  double get activeUserRate =>
      totalUsers == 0 ? 0.0 : (activeUsers / totalUsers) * 100.0;
}

/// Aggregates real learner progress, assessment deltas, and platform admin metrics.
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  Future<LearnerAnalyticsReport> buildLearnerReport() async {
    await LearningProgressService.instance.loadProgress();
    await AssessmentService.instance.loadResults();
    final profile = await ProfileService.instance.loadProfile();

    final progress = LearningProgressService.instance;
    final assessment = AssessmentService.instance;

    // Calculate total learning time from completed lessons + quizzes (4 min/quiz)
    int lessonMinutes = 0;
    for (final lesson in LearningCurriculum.allLessons) {
      if (progress.isLessonCompleted(lesson.id)) {
        lessonMinutes += lesson.durationMinutes;
      }
    }
    final quizMinutes = profile.quizHistory.length * 4;
    final totalMinutes = lessonMinutes + quizMinutes;

    // Best quiz score
    int bestScore = 0;
    for (final entry in profile.quizHistory) {
      final pct = entry.percentage.round();
      if (pct > bestScore) bestScore = pct;
    }

    // Score trend (chronological order)
    final chronological = [...profile.quizHistory]
      ..sort((a, b) => a.completedAt.compareTo(b.completedAt));
    final trendPoints = chronological.asMap().entries.map((e) {
      return ScoreTrendPoint(
        label: 'Q${e.key + 1}',
        percentage: e.value.percentage,
        date: e.value.completedAt,
      );
    }).toList();

    // Topic-wise performance across all 5 competency domains
    final domainComparisons = assessment.buildDomainComparisons();
    final hasAssessment =
        assessment.preTestResult != null || assessment.postTestResult != null;

    final List<TopicPerformanceMetric> topics;
    if (hasAssessment) {
      topics = domainComparisons.map((c) {
        final deltaStr = c.delta == null
            ? 'Latest score'
            : '${c.delta! >= 0 ? '+' : ''}${c.delta!.round()}% vs Pre-Test';
        return TopicPerformanceMetric(
          topic: c.domain.label,
          percentage: c.latestPercentage,
          detail: deltaStr,
        );
      }).toList();
    } else {
      // Derive topic mastery from module completion if assessments haven't been taken yet
      topics = LearningCurriculum.modules.map((m) {
        final done = progress.completedLessonsInModule(m);
        final pct = progress.moduleProgress(m) * 100.0;
        return TopicPerformanceMetric(
          topic: m.title,
          percentage: pct,
          detail: '$done/${m.lessons.length} lessons completed',
        );
      }).toList();
    }

    return LearnerAnalyticsReport(
      learnerName: profile.name,
      averageQuizScore: profile.averageQuizScore,
      bestQuizScore: bestScore,
      quizzesCompleted: profile.quizHistory.length,
      completedLessons: progress.completedCount,
      totalLessons: progress.totalCount,
      totalLearningMinutes: totalMinutes,
      preTestPercent: assessment.preTestResult?.percentage,
      postTestPercent: assessment.postTestResult?.percentage,
      improvementPoints: assessment.improvementPoints,
      topicPerformance: topics,
      scoreTrend: trendPoints,
    );
  }

  Future<AdminAnalyticsReport> buildAdminReport() async {
    await AdminService.instance.init();
    final admin = AdminService.instance;
    final users = admin.users;

    final activeCount = users.where((u) => u.active).length;
    final adminCount = users.where((u) => u.role == UserRole.admin).length;
    final modCount = users.where((u) => u.role == UserRole.moderator).length;
    final learnerCount = users.where((u) => u.role == UserRole.learner).length;

    final totalCompletedByUsers =
        users.fold<int>(0, (sum, u) => sum + u.completedLessons);
    final avgLessons =
        users.isEmpty ? 0.0 : totalCompletedByUsers / users.length;

    final topLearners = [...users]
      ..sort((a, b) => b.completedLessons.compareTo(a.completedLessons));

    return AdminAnalyticsReport(
      totalUsers: users.length,
      activeUsers: activeCount,
      adminCount: adminCount,
      moderatorCount: modCount,
      learnerCount: learnerCount,
      totalLessons: admin.lessons.length,
      totalLicences: admin.licences.length,
      totalMaterials: admin.materials.length,
      publishedMaterials: admin.materials.where((m) => m.published).length,
      totalQuizQuestions: admin.quizQuestions.length,
      averageLessonsPerUser: avgLessons,
      topLearners: topLearners.take(5).toList(),
    );
  }
}
