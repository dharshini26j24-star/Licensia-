import '../models/assessment_models.dart';
import '../models/user_profile.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Per-domain comparison row between Pre-Test and Post-Test results.
class DomainComparison {
  const DomainComparison({
    required this.domain,
    this.prePercentage,
    this.postPercentage,
  });

  final CompetencyDomain domain;
  final double? prePercentage;
  final double? postPercentage;

  double? get delta =>
      (prePercentage != null && postPercentage != null)
          ? postPercentage! - prePercentage!
          : null;

  double get latestPercentage => postPercentage ?? prePercentage ?? 0.0;

  bool get needsImprovement => latestPercentage < 80.0;
}

/// Manages persistence and comparison analytics for Pre-Test and Post-Test assessments.
class AssessmentService {
  AssessmentService._();

  static final AssessmentService instance = AssessmentService._();

  static const String _preKey = 'licensia_pre_test_result_v1';
  static const String _postKey = 'licensia_post_test_result_v1';

  AssessmentResult? _preResult;
  AssessmentResult? _postResult;

  AssessmentResult? get preTestResult => _preResult;
  AssessmentResult? get postTestResult => _postResult;

  bool get hasComparison => _preResult != null && _postResult != null;

  /// Absolute percentage-point improvement (Post-Test % minus Pre-Test %).
  double? get improvementPoints =>
      hasComparison ? _postResult!.percentage - _preResult!.percentage : null;

  Future<void> loadResults() async {
    await StorageService.instance.init();
    final preRaw = StorageService.instance.getString(_preKey);
    final postRaw = StorageService.instance.getString(_postKey);

    _preResult = _tryParse(preRaw);
    _postResult = _tryParse(postRaw);
  }

  AssessmentResult? _tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return AssessmentResult.fromJsonString(raw);
    } catch (_) {
      return null;
    }
  }

  Future<AssessmentResult> saveResult(AssessmentResult result) async {
    final key =
        result.type == AssessmentType.preTest ? _preKey : _postKey;
    if (result.type == AssessmentType.preTest) {
      _preResult = result;
    } else {
      _postResult = result;
    }

    await StorageService.instance.setString(key, result.toJsonString());
    await ProfileService.instance.addQuizEntry(
      QuizHistoryEntry(
        id: '${result.type.id}-${result.completedAt.millisecondsSinceEpoch}',
        title: result.type.label,
        score: result.score,
        totalQuestions: result.totalQuestions,
        completedAt: result.completedAt,
      ),
    );
    return result;
  }

  List<DomainComparison> buildDomainComparisons() {
    return CompetencyDomain.values.map((domain) {
      final pre = _preResult?.scoreForDomain(domain)?.percentage;
      final post = _postResult?.scoreForDomain(domain)?.percentage;
      return DomainComparison(
        domain: domain,
        prePercentage: pre,
        postPercentage: post,
      );
    }).toList();
  }

  List<DomainComparison> get areasRequiringImprovement {
    if (_preResult == null && _postResult == null) return const [];
    return buildDomainComparisons()
        .where((c) => c.needsImprovement)
        .toList();
  }
}
