import 'dart:convert';

import '../models/learning_module.dart';
import 'offline_sync_service.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Persists lesson completion state across Android APK and Web Portal,
/// and keeps ProfileService learning progress synchronized.
class LearningProgressService {
  LearningProgressService._();

  static final LearningProgressService instance = LearningProgressService._();

  static const String _storageKey = 'licensia_completed_lessons_v1';

  Set<String> _completedLessonIds = <String>{};
  bool _loaded = false;

  Set<String> get completedLessonIds => Set.unmodifiable(_completedLessonIds);

  int get completedCount => _completedLessonIds.length;

  int get totalCount => LearningCurriculum.totalLessonCount;

  double get overallProgress =>
      totalCount == 0 ? 0.0 : (completedCount / totalCount).clamp(0.0, 1.0);

  Future<Set<String>> loadProgress() async {
    await StorageService.instance.init();
    final raw = StorageService.instance.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final validIds = LearningCurriculum.allLessons.map((l) => l.id).toSet();
        _completedLessonIds = decoded
            .whereType<String>()
            .where(validIds.contains)
            .toSet();
        _loaded = true;
        return completedLessonIds;
      } catch (_) {
        // Fall back to empty set if malformed.
      }
    }

    if (!_loaded) {
      _completedLessonIds = <String>{};
      _loaded = true;
    }
    return completedLessonIds;
  }

  bool isLessonCompleted(String lessonId) =>
      _completedLessonIds.contains(lessonId);

  int completedLessonsInModule(LearningModule module) =>
      module.lessons.where((l) => _completedLessonIds.contains(l.id)).length;

  double moduleProgress(LearningModule module) {
    if (module.lessons.isEmpty) return 0.0;
    return (completedLessonsInModule(module) / module.lessons.length)
        .clamp(0.0, 1.0);
  }

  bool isModuleCompleted(LearningModule module) =>
      module.lessons.isNotEmpty &&
      completedLessonsInModule(module) == module.lessons.length;

  double levelProgress(LearningLevel level) {
    final lessons = LearningCurriculum.modulesForLevel(level)
        .expand((m) => m.lessons)
        .toList();
    if (lessons.isEmpty) return 0.0;
    final done = lessons.where((l) => _completedLessonIds.contains(l.id)).length;
    return (done / lessons.length).clamp(0.0, 1.0);
  }

  Future<void> setLessonCompleted(String lessonId, bool completed) async {
    if (completed) {
      _completedLessonIds.add(lessonId);
    } else {
      _completedLessonIds.remove(lessonId);
    }
    await _persist();
  }

  Future<void> toggleLessonCompleted(String lessonId) async {
    await setLessonCompleted(lessonId, !isLessonCompleted(lessonId));
  }

  Future<void> resetProgress() async {
    _completedLessonIds.clear();
    await _persist();
  }

  Future<void> _persist() async {
    await StorageService.instance.setString(
      _storageKey,
      jsonEncode(_completedLessonIds.toList()),
    );
    await ProfileService.instance.syncModuleProgress(
      completedModules: completedCount,
      totalModules: totalCount,
    );
    await OfflineSyncService.instance.notifyDataChanged();
  }
}
