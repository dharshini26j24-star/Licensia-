import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_localizations.dart';
import '../models/learning_module.dart';
import 'assessment_service.dart';
import 'auth_service.dart';
import 'bookmarks_notes_service.dart';
import 'firebase_database_service.dart';
import 'learning_progress_service.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Result returned by an explicit or automatic Firebase synchronization run.
class SyncResult {
  const SyncResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

/// Manages offline lesson downloads (full English & Tamil bundles stored locally)
/// and automatic Firebase Firestore synchronization of learning progress & quiz results
/// whenever internet connectivity returns.
class OfflineSyncService extends ChangeNotifier {
  OfflineSyncService._();

  static final OfflineSyncService instance = OfflineSyncService._();

  static const String _downloadsKey = 'licensia_offline_bundles_v1';
  static const String _pendingCountKey = 'licensia_sync_pending_count_v1';
  static const String _lastSyncedKey = 'licensia_last_synced_at_v1';

  final Map<String, Map<String, dynamic>> _downloadedBundles = {};
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  bool _isOnline = true;
  bool _isSyncing = false;
  int _pendingSyncCount = 0;
  DateTime? _lastSyncedAt;
  String? _lastSyncStatus;

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  int get pendingSyncCount => _pendingSyncCount;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get lastSyncStatus => _lastSyncStatus;

  Set<String> get downloadedModuleIds => Set.unmodifiable(_downloadedBundles.keys);

  bool isModuleDownloaded(String moduleId) =>
      _downloadedBundles.containsKey(moduleId);

  int get downloadedModuleCount => _downloadedBundles.length;

  int get downloadedLessonCount {
    int count = 0;
    for (final bundle in _downloadedBundles.values) {
      final lessons = bundle['lessons'] as List<dynamic>? ?? const [];
      count += lessons.length;
    }
    return count;
  }

  double get cachedSizeKb {
    if (_downloadedBundles.isEmpty) return 0.0;
    final bytes = utf8.encode(jsonEncode(_downloadedBundles)).length;
    return bytes / 1024.0;
  }

  Future<void> init() async {
    await StorageService.instance.init();
    _loadLocalState();
    await _initConnectivityWatcher();
    notifyListeners();
  }

  void _loadLocalState() {
    final rawBundles = StorageService.instance.getString(_downloadsKey);
    if (rawBundles != null && rawBundles.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBundles) as Map<String, dynamic>;
        _downloadedBundles
          ..clear()
          ..addEntries(
            decoded.entries.where((e) => e.value is Map<String, dynamic>).map(
                  (e) => MapEntry(e.key, e.value as Map<String, dynamic>),
                ),
          );
      } catch (_) {
        _downloadedBundles.clear();
      }
    }

    _pendingSyncCount = StorageService.instance.getInt(_pendingCountKey) ?? 0;

    final lastSyncedRaw = StorageService.instance.getString(_lastSyncedKey);
    if (lastSyncedRaw != null && lastSyncedRaw.isNotEmpty) {
      _lastSyncedAt = DateTime.tryParse(lastSyncedRaw);
    }
  }

  Future<void> _initConnectivityWatcher() async {
    try {
      final connectivity = Connectivity();
      final current = await connectivity
          .checkConnectivity()
          .timeout(const Duration(milliseconds: 500));
      _isOnline = _hasConnection(current);

      await _connectivitySub?.cancel();
      _connectivitySub = connectivity.onConnectivityChanged.listen((results) {
        final wasOffline = !_isOnline;
        _isOnline = _hasConnection(results);
        notifyListeners();

        // Automatically synchronize pending progress & quiz results when internet returns.
        if (wasOffline && _isOnline && _pendingSyncCount > 0) {
          syncWithFirebase();
        }
      });
    } catch (_) {
      // Fallback gracefully in test/headless environments without connectivity plugin.
      _isOnline = true;
    }
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Downloads a module's full English and Tamil lessons for offline reading.
  Future<void> downloadModule(LearningModule module) async {
    const enL10n = AppLocalizations(AppLanguage.english);
    const taL10n = AppLocalizations(AppLanguage.tamil);

    final bundle = <String, dynamic>{
      'moduleId': module.id,
      'titleEn': enL10n.moduleTitle(module),
      'titleTa': taL10n.moduleTitle(module),
      'level': module.level.name,
      'downloadedAt': DateTime.now().toIso8601String(),
      'lessons': module.lessons
          .map(
            (lesson) => {
              'id': lesson.id,
              'titleEn': enL10n.lessonTitle(lesson),
              'titleTa': taL10n.lessonTitle(lesson),
              'summaryEn': enL10n.lessonSummary(lesson),
              'summaryTa': taL10n.lessonSummary(lesson),
              'takeawaysEn': enL10n.lessonTakeaways(lesson),
              'takeawaysTa': taL10n.lessonTakeaways(lesson),
              'exampleEn': enL10n.lessonExampleBody(lesson),
              'exampleTa': taL10n.lessonExampleBody(lesson),
              'proTipEn': enL10n.lessonProTip(lesson),
              'proTipTa': taL10n.lessonProTip(lesson),
            },
          )
          .toList(),
    };

    _downloadedBundles[module.id] = bundle;
    await _saveBundles();
    notifyListeners();
  }

  Future<void> downloadAllModules() async {
    for (final module in LearningCurriculum.modules) {
      await downloadModule(module);
    }
  }

  Future<void> removeModule(String moduleId) async {
    _downloadedBundles.remove(moduleId);
    await _saveBundles();
    notifyListeners();
  }

  Future<void> clearAllDownloads() async {
    _downloadedBundles.clear();
    await _saveBundles();
    notifyListeners();
  }

  Future<void> _saveBundles() async {
    await StorageService.instance.setString(
      _downloadsKey,
      jsonEncode(_downloadedBundles),
    );
  }

  /// Called whenever lesson progress, quiz results, or assessments change.
  /// Queues the change locally and triggers background Firebase sync if online.
  Future<void> notifyDataChanged() async {
    _pendingSyncCount++;
    await StorageService.instance.setInt(_pendingCountKey, _pendingSyncCount);
    notifyListeners();

    if (_isOnline && !_isSyncing && Firebase.apps.isNotEmpty) {
      unawaited(syncWithFirebase());
    }
  }

  /// Synchronizes learning progress, quiz history, and assessment scores to Cloud Firestore.
  Future<SyncResult> syncWithFirebase() async {
    if (_isSyncing) {
      return const SyncResult(success: false, message: 'Sync already in progress.');
    }

    if (!_isOnline) {
      _lastSyncStatus = 'Offline — changes queued for automatic sync when online.';
      notifyListeners();
      return SyncResult(success: false, message: _lastSyncStatus!);
    }

    _isSyncing = true;
    notifyListeners();

    try {
      await LearningProgressService.instance.loadProgress();
      await AssessmentService.instance.loadResults();
      final profile = await ProfileService.instance.loadProfile();

      if (Firebase.apps.isEmpty) {
        _lastSyncStatus =
            'Saved locally. Configure Firebase project credentials to enable cloud sync.';
        _isSyncing = false;
        notifyListeners();
        return SyncResult(success: false, message: _lastSyncStatus!);
      }

      final uid = AuthService.instance.currentUser?.uid ?? 'guest_local_user';
      final payload = <String, dynamic>{
        'uid': uid,
        'completedLessonIds':
            LearningProgressService.instance.completedLessonIds.toList(),
        'completedModules': profile.completedModules,
        'totalModules': profile.totalModules,
        'averageQuizScore': profile.averageQuizScore,
        'quizHistory': profile.quizHistory.map((q) => q.toJson()).toList(),
        'preTest': AssessmentService.instance.preTestResult?.toJson(),
        'postTest': AssessmentService.instance.postTestResult?.toJson(),
        'downloadedModuleIds': _downloadedBundles.keys.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('licensia_sync')
          .doc('progress')
          .set(payload, SetOptions(merge: true));

      // Mirror into canonical top-level Firestore collections
      final db = FirebaseDatabaseService.instance;
      await db.upsertUser(uid, profile);
      await db.saveLearningProgress(
        uid: uid,
        completedLessonIds: LearningProgressService.instance.completedLessonIds,
        favoriteLessonIds: BookmarksNotesService.instance.favoriteLessonIds,
        notes: BookmarksNotesService.instance.notes,
      );
      for (final bookmark in profile.bookmarks) {
        await db.saveBookmark(uid: uid, item: bookmark);
      }
      for (final quiz in profile.quizHistory) {
        await db.saveQuizResult(uid: uid, entry: quiz);
      }
      if (AssessmentService.instance.preTestResult != null) {
        await db.saveAssessmentResult(
          uid: uid,
          result: AssessmentService.instance.preTestResult!,
        );
      }
      if (AssessmentService.instance.postTestResult != null) {
        await db.saveAssessmentResult(
          uid: uid,
          result: AssessmentService.instance.postTestResult!,
        );
      }

      await BookmarksNotesService.instance.syncAcrossDevices();

      _pendingSyncCount = 0;
      _lastSyncedAt = DateTime.now();
      _lastSyncStatus = 'Synced learning progress & quiz results to Firebase.';

      await StorageService.instance.setInt(_pendingCountKey, 0);
      await StorageService.instance.setString(
        _lastSyncedKey,
        _lastSyncedAt!.toIso8601String(),
      );

      _isSyncing = false;
      notifyListeners();
      return SyncResult(success: true, message: _lastSyncStatus!);
    } catch (e) {
      _lastSyncStatus =
          'Local progress saved. Cloud sync deferred until Firebase is reachable.';
      _isSyncing = false;
      notifyListeners();
      return SyncResult(success: false, message: _lastSyncStatus!);
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}
