import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/assessment_models.dart';
import '../models/cc_license_detail.dart';
import '../models/learning_module.dart';
import '../models/personal_note.dart';
import '../models/quiz_models.dart';
import '../models/user_profile.dart';

/// Canonical Cloud Firestore collection names for LICENSIA.
abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String lessons = 'lessons';
  static const String licences = 'licences';
  static const String quizzes = 'quizzes';
  static const String results = 'results';
  static const String bookmarks = 'bookmarks';
  static const String learningProgress = 'learning_progress';

  static const List<String> all = [
    users,
    lessons,
    licences,
    quizzes,
    results,
    bookmarks,
    learningProgress,
  ];
}

/// Complete Cloud Firestore database service implementing CRUD operations across
/// all 7 LICENSIA collections: `users`, `lessons`, `licences`, `quizzes`,
/// `results`, `bookmarks`, and `learning_progress`.
class FirebaseDatabaseService {
  FirebaseDatabaseService._();

  static final FirebaseDatabaseService instance = FirebaseDatabaseService._();

  bool get isReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // 1. USERS collection (`users/{uid}`)
  // ---------------------------------------------------------------------------
  Future<void> upsertUser(String uid, UserProfile profile) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.users).doc(uid).set(
      {
        ...profile.toJson(),
        'uid': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<UserProfile?> getUser(String uid) async {
    if (!isReady) return null;
    final snap =
        await _db.collection(FirestoreCollections.users).doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserProfile.fromJson(snap.data()!);
  }

  Future<void> updateUserFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.users).doc(uid).set(
      {
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> deleteUser(String uid) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.users).doc(uid).delete();
  }

  // ---------------------------------------------------------------------------
  // 2. LESSONS collection (`lessons/{lessonId}`)
  // ---------------------------------------------------------------------------
  Future<void> upsertLesson(LearningModule module, ModuleLesson lesson) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.lessons).doc(lesson.id).set(
      {
        'id': lesson.id,
        'moduleId': module.id,
        'moduleTitle': module.title,
        'level': module.level.name,
        'title': lesson.title,
        'durationMinutes': lesson.durationMinutes,
        'summary': lesson.summary,
        'keyTakeaways': lesson.keyTakeaways,
        'exampleTitle': lesson.exampleTitle,
        'exampleBody': lesson.exampleBody,
        'proTip': lesson.proTip,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<Map<String, dynamic>>> fetchLessons({String? level}) async {
    if (!isReady) return const [];
    Query<Map<String, dynamic>> query =
        _db.collection(FirestoreCollections.lessons);
    if (level != null) {
      query = query.where('level', isEqualTo: level);
    }
    final snap = await query.get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ---------------------------------------------------------------------------
  // 3. LICENCES collection (`licences/{licenseId}`)
  // ---------------------------------------------------------------------------
  Future<void> upsertLicence(CcLicenseDetail licence) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.licences).doc(licence.id).set(
      {
        'id': licence.id,
        'code': licence.code,
        'fullName': licence.fullName,
        'tagline': licence.tagline,
        'elements': licence.elements,
        'commercialUse': licence.commercialUse,
        'derivativesAllowed': licence.derivativesAllowed,
        'shareAlikeRequired': licence.shareAlikeRequired,
        'summary': licence.summary,
        'permissions': licence.permissions,
        'restrictions': licence.restrictions,
        'attributionRequirement': licence.attributionRequirement,
        'attributionExample': licence.attributionExample,
        'bestFor': licence.bestFor,
        'avoidWhen': licence.avoidWhen,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<Map<String, dynamic>>> fetchLicences() async {
    if (!isReady) return const [];
    final snap = await _db.collection(FirestoreCollections.licences).get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ---------------------------------------------------------------------------
  // 4. QUIZZES collection (`quizzes/{quizPackId}`)
  // ---------------------------------------------------------------------------
  Future<void> upsertQuizPack(QuizPack pack) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.quizzes).doc(pack.id).set(
      {
        'id': pack.id,
        'title': pack.title,
        'subtitle': pack.subtitle,
        'category': pack.category,
        'difficulty': pack.difficulty,
        'questions': pack.questions
            .map(
              (q) => {
                'id': q.id,
                'type': q.type.name,
                'prompt': q.prompt,
                'scenarioContext': q.scenarioContext,
                'options': q.options,
                'correctIndex': q.correctIndex,
                'explanation': q.explanation,
              },
            )
            .toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<Map<String, dynamic>>> fetchQuizzes({String? category}) async {
    if (!isReady) return const [];
    Query<Map<String, dynamic>> query =
        _db.collection(FirestoreCollections.quizzes);
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    final snap = await query.get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ---------------------------------------------------------------------------
  // 5. RESULTS collection (`results/{resultId}`)
  // ---------------------------------------------------------------------------
  Future<void> saveQuizResult({
    required String uid,
    required QuizHistoryEntry entry,
  }) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.results).doc(entry.id).set(
      {
        ...entry.toJson(),
        'userId': uid,
        'kind': 'quiz',
        'percentage': entry.percentage,
        'passed': entry.passed,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> saveAssessmentResult({
    required String uid,
    required AssessmentResult result,
  }) async {
    if (!isReady) return;
    final docId = '${uid}_${result.type.id}';
    await _db.collection(FirestoreCollections.results).doc(docId).set(
      {
        ...result.toJson(),
        'userId': uid,
        'kind': 'assessment',
        'percentage': result.percentage,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<Map<String, dynamic>>> fetchUserResults(String uid) async {
    if (!isReady) return const [];
    final snap = await _db
        .collection(FirestoreCollections.results)
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  Future<void> deleteResult(String resultId) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.results).doc(resultId).delete();
  }

  // ---------------------------------------------------------------------------
  // 6. BOOKMARKS collection (`bookmarks/{uid}_{bookmarkId}`)
  // ---------------------------------------------------------------------------
  Future<void> saveBookmark({
    required String uid,
    required BookmarkItem item,
  }) async {
    if (!isReady) return;
    final docId = '${uid}_${item.id}';
    await _db.collection(FirestoreCollections.bookmarks).doc(docId).set(
      {
        ...item.toJson(),
        'userId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<BookmarkItem>> fetchBookmarks(String uid) async {
    if (!isReady) return const [];
    final snap = await _db
        .collection(FirestoreCollections.bookmarks)
        .where('userId', isEqualTo: uid)
        .get();
    return snap.docs.map((d) => BookmarkItem.fromJson(d.data())).toList();
  }

  Future<void> deleteBookmark({
    required String uid,
    required String bookmarkId,
  }) async {
    if (!isReady) return;
    await _db
        .collection(FirestoreCollections.bookmarks)
        .doc('${uid}_$bookmarkId')
        .delete();
  }

  // ---------------------------------------------------------------------------
  // 7. LEARNING_PROGRESS collection (`learning_progress/{uid}`)
  // ---------------------------------------------------------------------------
  Future<void> saveLearningProgress({
    required String uid,
    required Set<String> completedLessonIds,
    required Set<String> favoriteLessonIds,
    required List<PersonalNote> notes,
  }) async {
    if (!isReady) return;
    await _db.collection(FirestoreCollections.learningProgress).doc(uid).set(
      {
        'userId': uid,
        'completedLessonIds': completedLessonIds.toList(),
        'completedCount': completedLessonIds.length,
        'totalCount': LearningCurriculum.totalLessonCount,
        'favoriteLessonIds': favoriteLessonIds.toList(),
        'notes': notes.map((n) => n.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<Map<String, dynamic>?> fetchLearningProgress(String uid) async {
    if (!isReady) return null;
    final snap = await _db
        .collection(FirestoreCollections.learningProgress)
        .doc(uid)
        .get();
    return snap.data();
  }

  /// Admin helper to seed curated lessons, licences, and quizzes into Firestore.
  Future<void> seedCuratedCatalog() async {
    if (!isReady) return;
    for (final module in LearningCurriculum.modules) {
      for (final lesson in module.lessons) {
        await upsertLesson(module, lesson);
      }
    }
    for (final licence in CcLicenseCatalog.all) {
      await upsertLicence(licence);
    }
    for (final pack in QuizCatalog.packs) {
      await upsertQuizPack(pack);
    }
  }
}
