import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/assessment_models.dart';
import '../models/learning_module.dart';
import '../models/quiz_models.dart';
import 'assessment_service.dart';
import 'learning_progress_service.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Priority level for a personalized recommendation.
enum RecommendationPriority {
  high(label: 'High Priority', color: Color(0xFFDC2626)),
  medium(label: 'Focus Area', color: Color(0xFFD97706)),
  nextStep(label: 'Next Step', color: Color(0xFF1565C0));

  const RecommendationPriority({required this.label, required this.color});

  final String label;
  final Color color;
}

/// A personalized lesson recommendation with context for why it was selected.
class LessonRecommendation {
  const LessonRecommendation({
    required this.module,
    required this.lessonIndex,
    required this.priority,
    required this.reason,
  });

  final LearningModule module;
  final int lessonIndex;
  final RecommendationPriority priority;
  final String reason;

  ModuleLesson get lesson => module.lessons[lessonIndex];
}

/// A targeted practice question recommended from missed answers or weak domains.
class PracticeRecommendation {
  const PracticeRecommendation({
    required this.question,
    required this.priority,
    required this.reason,
    required this.wasPreviouslyMissed,
  });

  final QuizQuestion question;
  final RecommendationPriority priority;
  final String reason;
  final bool wasPreviouslyMissed;
}

/// Snapshot of personalized learning & practice recommendations.
class RecommendationReport {
  const RecommendationReport({
    required this.lessons,
    required this.practiceQuestions,
    required this.missedCount,
    required this.weakDomainCount,
    required this.completedLessonCount,
    required this.totalLessonCount,
    required this.averageQuizScore,
  });

  final List<LessonRecommendation> lessons;
  final List<PracticeRecommendation> practiceQuestions;
  final int missedCount;
  final int weakDomainCount;
  final int completedLessonCount;
  final int totalLessonCount;
  final int averageQuizScore;
}

/// Generates personalized lesson and practice question recommendations from
/// quiz scores, completed modules, assessment domains, and incorrect answers.
class RecommendationService {
  RecommendationService._();

  static final RecommendationService instance = RecommendationService._();

  static const String _missedKey = 'licensia_missed_questions_v1';

  Set<String> _missedQuestionIds = <String>{};

  Set<String> get missedQuestionIds => Set.unmodifiable(_missedQuestionIds);

  Future<void> loadMissedQuestions() async {
    await StorageService.instance.init();
    final raw = StorageService.instance.getString(_missedKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _missedQuestionIds = decoded.whereType<String>().toSet();
        return;
      } catch (_) {
        // Fall through to empty set if malformed.
      }
    }
    _missedQuestionIds = <String>{};
  }

  /// Records newly missed questions and clears any previously missed question
  /// that the learner has now answered correctly.
  Future<void> recordQuestionOutcomes({
    required Iterable<String> correctIds,
    required Iterable<String> incorrectIds,
  }) async {
    await loadMissedQuestions();
    for (final id in correctIds) {
      _missedQuestionIds.remove(id);
    }
    for (final id in incorrectIds) {
      _missedQuestionIds.add(id);
    }
    await StorageService.instance.setString(
      _missedKey,
      jsonEncode(_missedQuestionIds.toList()),
    );
  }

  /// Maps every quiz/assessment question ID to its closest learning module ID.
  static String _moduleIdForQuestion(String questionId) {
    if (questionId.startsWith('mcq-4') ||
        questionId.startsWith('tf-2') ||
        questionId.startsWith('pre-1') ||
        questionId.startsWith('pre-2') ||
        questionId.startsWith('post-1') ||
        questionId.startsWith('post-2')) {
      return 'mod-beg-1';
    }
    if (questionId.startsWith('mcq-1') ||
        questionId.startsWith('mcq-2') ||
        questionId.startsWith('mcq-3') ||
        questionId.startsWith('tf-1') ||
        questionId.startsWith('tf-3') ||
        questionId.startsWith('sc-4') ||
        questionId.startsWith('mix-4') ||
        questionId.startsWith('pre-3') ||
        questionId.startsWith('pre-4') ||
        questionId.startsWith('pre-5') ||
        questionId.startsWith('pre-6') ||
        questionId.startsWith('post-3') ||
        questionId.startsWith('post-4') ||
        questionId.startsWith('post-5') ||
        questionId.startsWith('post-6')) {
      return 'mod-beg-2';
    }
    if (questionId.startsWith('sc-2') ||
        questionId.startsWith('mix-1') ||
        questionId.startsWith('mix-2') ||
        questionId.startsWith('pre-7') ||
        questionId.startsWith('pre-8') ||
        questionId.startsWith('post-7') ||
        questionId.startsWith('post-8')) {
      return 'mod-int-1';
    }
    if (questionId.startsWith('sc-1') ||
        questionId.startsWith('sc-5') ||
        questionId.startsWith('tf-4') ||
        questionId.startsWith('mix-3') ||
        questionId.startsWith('post-10')) {
      return 'mod-int-2';
    }
    if (questionId.startsWith('sc-3') || questionId.startsWith('pre-9')) {
      return 'mod-adv-1';
    }
    return 'mod-adv-2';
  }

  static String _moduleIdForDomain(CompetencyDomain domain) {
    return switch (domain) {
      CompetencyDomain.copyrightBasics => 'mod-beg-1',
      CompetencyDomain.ccTerms => 'mod-beg-2',
      CompetencyDomain.attribution => 'mod-beg-2',
      CompetencyDomain.remixing => 'mod-int-1',
      CompetencyDomain.compliance => 'mod-adv-1',
    };
  }

  static QuizQuestion _fromAssessmentQuestion(AssessmentQuestion q) {
    return QuizQuestion(
      id: q.id,
      type: QuizQuestionType.multipleChoice,
      prompt: q.prompt,
      options: q.options,
      correctIndex: q.correctIndex,
      explanation: q.explanation,
    );
  }

  Future<RecommendationReport> generateReport() async {
    await loadMissedQuestions();
    await LearningProgressService.instance.loadProgress();
    await AssessmentService.instance.loadResults();
    final profile = await ProfileService.instance.loadProfile();

    final progress = LearningProgressService.instance;
    final weakDomains = AssessmentService.instance.areasRequiringImprovement;

    // 1. Build prioritized lesson recommendations
    final List<LessonRecommendation> lessonRecs = [];
    final Set<String> addedLessonIds = <String>{};

    void addModuleLessons(
      String moduleId,
      RecommendationPriority priority,
      String reason,
    ) {
      final matches =
          LearningCurriculum.modules.where((m) => m.id == moduleId);
      if (matches.isEmpty) return;
      final module = matches.first;
      for (int i = 0; i < module.lessons.length; i++) {
        final lesson = module.lessons[i];
        if (!addedLessonIds.contains(lesson.id)) {
          addedLessonIds.add(lesson.id);
          lessonRecs.add(
            LessonRecommendation(
              module: module,
              lessonIndex: i,
              priority: priority,
              reason: reason,
            ),
          );
          break; // Recommend the primary lesson for each signal first
        }
      }
    }

    // Priority A: Missed quiz/assessment questions
    final Map<String, int> missedPerModule = <String, int>{};
    for (final qId in _missedQuestionIds) {
      final modId = _moduleIdForQuestion(qId);
      missedPerModule[modId] = (missedPerModule[modId] ?? 0) + 1;
    }
    final sortedMissedModules = missedPerModule.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final entry in sortedMissedModules) {
      addModuleLessons(
        entry.key,
        RecommendationPriority.high,
        'Targeted review: you missed ${entry.value} '
        '${entry.value == 1 ? 'question' : 'questions'} in this topic.',
      );
    }

    // Priority B: Weak Pre-Test / Post-Test domains (< 80%)
    for (final weak in weakDomains) {
      addModuleLessons(
        _moduleIdForDomain(weak.domain),
        RecommendationPriority.medium,
        'Assessment score in ${weak.domain.label} is '
        '${weak.latestPercentage.round()}% (goal: 80%+).',
      );
    }

    // Priority C: Low-scoring quizzes from quiz history (< 70%)
    final hasLowQuiz = profile.quizHistory.any((q) => !q.passed);
    if (hasLowQuiz) {
      addModuleLessons(
        'mod-beg-2',
        RecommendationPriority.medium,
        'Recent quiz scored below 70% — refresh core CC symbols & attribution.',
      );
    }

    // Priority D: Next incomplete lessons in curriculum order
    for (final module in LearningCurriculum.modules) {
      for (int i = 0; i < module.lessons.length; i++) {
        final lesson = module.lessons[i];
        if (!progress.isLessonCompleted(lesson.id) &&
            !addedLessonIds.contains(lesson.id) &&
            lessonRecs.length < 5) {
          addedLessonIds.add(lesson.id);
          lessonRecs.add(
            LessonRecommendation(
              module: module,
              lessonIndex: i,
              priority: RecommendationPriority.nextStep,
              reason:
                  'Next incomplete lesson in your ${module.level.label} track.',
            ),
          );
        }
      }
    }

    // 2. Build personalized practice question deck
    final Map<String, QuizQuestion> allQuestionMap = {
      for (final pack in QuizCatalog.packs)
        for (final q in pack.questions) q.id: q,
      for (final q in AssessmentCatalog.preTestQuestions)
        q.id: _fromAssessmentQuestion(q),
      for (final q in AssessmentCatalog.postTestQuestions)
        q.id: _fromAssessmentQuestion(q),
    };

    final List<PracticeRecommendation> practiceRecs = [];
    final Set<String> addedQuestionIds = <String>{};

    // First include all previously missed questions
    for (final missedId in _missedQuestionIds) {
      final q = allQuestionMap[missedId];
      if (q != null && addedQuestionIds.add(q.id)) {
        practiceRecs.add(
          PracticeRecommendation(
            question: q,
            priority: RecommendationPriority.high,
            reason: 'Previously answered incorrectly — master this concept.',
            wasPreviouslyMissed: true,
          ),
        );
      }
    }

    // Next include questions from weak assessment domains
    for (final weak in weakDomains) {
      for (final aq in AssessmentCatalog.postTestQuestions) {
        if (aq.domain == weak.domain &&
            addedQuestionIds.add(aq.id) &&
            practiceRecs.length < 6) {
          practiceRecs.add(
            PracticeRecommendation(
              question: _fromAssessmentQuestion(aq),
              priority: RecommendationPriority.medium,
              reason: 'Strengthens weak domain: ${weak.domain.label}.',
              wasPreviouslyMissed: false,
            ),
          );
        }
      }
    }

    // Fill up to 5 practice questions with relevant scenario/MCQ questions
    final completedRatio = progress.overallProgress;
    final preferredPack = completedRatio >= 0.5
        ? QuizCatalog.packs[2] // Scenario-Based
        : QuizCatalog.packs[0]; // Fundamentals MCQ

    for (final q in preferredPack.questions) {
      if (practiceRecs.length >= 5) break;
      if (addedQuestionIds.add(q.id)) {
        practiceRecs.add(
          PracticeRecommendation(
            question: q,
            priority: RecommendationPriority.nextStep,
            reason: completedRatio >= 0.5
                ? 'Scenario practice matched to your intermediate/advanced progress.'
                : 'Recommended starter practice for your current learning stage.',
            wasPreviouslyMissed: false,
          ),
        );
      }
    }

    return RecommendationReport(
      lessons: lessonRecs,
      practiceQuestions: practiceRecs,
      missedCount: _missedQuestionIds.length,
      weakDomainCount: weakDomains.length,
      completedLessonCount: progress.completedCount,
      totalLessonCount: progress.totalCount,
      averageQuizScore: profile.averageQuizScore,
    );
  }
}
