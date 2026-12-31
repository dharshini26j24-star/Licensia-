import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/models/assessment_models.dart';
import 'package:licensia/models/knowledge_entry.dart';
import 'package:licensia/services/admin_service.dart';
import 'package:licensia/services/assessment_service.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/recommendation_service.dart';
import 'package:licensia/utils/input_validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('InputValidators & Security Sanitization', () {
    test('validates emails strictly', () {
      expect(InputValidators.validateEmail('user@licensia.app'), isNull);
      expect(InputValidators.validateEmail(''), isNotNull);
      expect(InputValidators.validateEmail('not-an-email'), isNotNull);
      expect(InputValidators.validateEmail('a@b'), isNotNull);
    });

    test('enforces strong password rules', () {
      expect(InputValidators.validatePassword('StrongPass1'), isNull);
      expect(InputValidators.validatePassword('short1A'), isNotNull);
      expect(InputValidators.validatePassword('alllowercase1'), isNotNull);
      expect(InputValidators.validatePassword('ALLUPPERCASE1'), isNotNull);
      expect(InputValidators.validatePassword('NoDigitsHere'), isNotNull);
    });

    test('blocks unsafe URL schemes and accepts http/https', () {
      expect(InputValidators.validateOptionalUrl(''), isNull);
      expect(
        InputValidators.validateOptionalUrl('https://licensia.app/avatar.png'),
        isNull,
      );
      expect(
        InputValidators.validateOptionalUrl('javascript:alert(1)'),
        isNotNull,
      );
      expect(
        InputValidators.validateOptionalUrl('data:text/html,<script>'),
        isNotNull,
      );
    });

    test('strips HTML/script tags during sanitization', () {
      expect(
        InputValidators.sanitize('  <b>Hello</b> <script>x</script>  '),
        'Hello x',
      );
    });
  });

  group('AuthService offline safety', () {
    test('does not throw when Firebase is not initialized', () async {
      expect(AuthService.instance.isFirebaseReady, isFalse);
      expect(AuthService.instance.currentUser, isNull);
      expect(AuthService.instance.isGuest, isFalse);
      expect(AuthService.instance.isEmailVerified, isFalse);
      expect(await AuthService.instance.authStateChanges.first, isNull);
      await AuthService.instance.signOut();
    });
  });

  group('KnowledgeBase legal escalation detection', () {
    test('flags high-risk legal terms for professional counsel', () {
      expect(KnowledgeBase.needsProfessionalLegalAdvice('DMCA takedown'), isTrue);
      expect(KnowledgeBase.needsProfessionalLegalAdvice('copyright lawsuit'), isTrue);
      expect(KnowledgeBase.needsProfessionalLegalAdvice('TASL attribution'), isFalse);
    });
  });

  group('AdminService RBAC enforcement', () {
    test('blocks unauthorized mutations with StateError', () async {
      SharedPreferences.setMockInitialValues({});
      await AdminService.instance.init();
      AdminService.instance.lockAdminSession();

      expect(
        () => AdminService.instance.deleteLesson('beg-1-1'),
        throwsStateError,
      );
      expect(
        () => AdminService.instance.deleteUser('u-1'),
        throwsStateError,
      );
    });
  });

  group('AssessmentService & RecommendationService analytics', () {
    test('computes Pre/Post improvement and tracks missed questions', () async {
      SharedPreferences.setMockInitialValues({});
      await AssessmentService.instance.loadResults();

      await AssessmentService.instance.saveResult(
        AssessmentResult(
          type: AssessmentType.preTest,
          score: 5,
          totalQuestions: 10,
          completedAt: DateTime.now(),
          domainScores: const [
            DomainScore(
              domain: CompetencyDomain.attribution,
              correct: 1,
              total: 2,
            ),
          ],
        ),
      );
      await AssessmentService.instance.saveResult(
        AssessmentResult(
          type: AssessmentType.postTest,
          score: 9,
          totalQuestions: 10,
          completedAt: DateTime.now(),
          domainScores: const [
            DomainScore(
              domain: CompetencyDomain.attribution,
              correct: 2,
              total: 2,
            ),
          ],
        ),
      );

      expect(AssessmentService.instance.improvementPoints, closeTo(40.0, 0.01));

      await RecommendationService.instance.recordQuestionOutcomes(
        correctIds: const [],
        incorrectIds: const ['mcq-1', 'sc-2'],
      );
      var report = await RecommendationService.instance.generateReport();
      expect(report.missedCount, 2);
      expect(report.lessons, isNotEmpty);

      // Answering missed questions correctly clears them from missed queue
      await RecommendationService.instance.recordQuestionOutcomes(
        correctIds: const ['mcq-1', 'sc-2'],
        incorrectIds: const [],
      );
      report = await RecommendationService.instance.generateReport();
      expect(report.missedCount, 0);
    });
  });
}
