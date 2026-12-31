import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/dashboard_data.dart';
import '../models/learning_module.dart';
import '../models/notification_models.dart';
import '../routes/app_routes.dart';
import 'assessment_service.dart';
import 'learning_progress_service.dart';
import 'locale_service.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Generates and manages daily learning tips, lesson reminders, unfinished
/// learning alerts, and quiz notifications under user-controlled settings.
class NotificationService extends ChangeNotifier {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _settingsKey = 'licensia_notification_settings_v1';
  static const String _readIdsKey = 'licensia_notification_read_ids_v1';
  static const String _dismissedIdsKey = 'licensia_notification_dismissed_v1';

  NotificationSettings _settings = NotificationSettings.defaults;
  Set<String> _readIds = <String>{};
  Set<String> _dismissedIds = <String>{};
  List<AppNotification> _notifications = <AppNotification>[];

  NotificationSettings get settings => _settings;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> init() async {
    await StorageService.instance.init();

    final rawSettings = StorageService.instance.getString(_settingsKey);
    if (rawSettings != null && rawSettings.isNotEmpty) {
      try {
        _settings = NotificationSettings.fromJsonString(rawSettings);
      } catch (_) {
        _settings = NotificationSettings.defaults;
      }
    }

    _readIds = _decodeIdSet(StorageService.instance.getString(_readIdsKey));
    _dismissedIds =
        _decodeIdSet(StorageService.instance.getString(_dismissedIdsKey));

    await refreshNotifications();
  }

  Set<String> _decodeIdSet(String? raw) {
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      return (jsonDecode(raw) as List<dynamic>).whereType<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> updateSettings(NotificationSettings updated) async {
    _settings = updated;
    await StorageService.instance.setString(
      _settingsKey,
      updated.toJsonString(),
    );
    await ProfileService.instance.loadProfile();
    await ProfileService.instance.updateSettings(
      notificationsEnabled: updated.masterEnabled,
    );
    await refreshNotifications();
  }

  /// Dynamically rebuilds notifications based on user preferences and live progress.
  Future<void> refreshNotifications() async {
    if (!_settings.masterEnabled) {
      _notifications = <AppNotification>[];
      notifyListeners();
      return;
    }

    await LearningProgressService.instance.loadProgress();
    await AssessmentService.instance.loadResults();
    final profile = await ProfileService.instance.loadProfile();
    final isTamil = LocaleService.instance.isTamil;
    final now = DateTime.now();
    final dayKey = '${now.year}-${now.month}-${now.day}';

    final List<AppNotification> generated = [];

    // 1. Daily Learning Tip
    if (_settings.dailyTipsEnabled) {
      final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
      final tip = DashboardSeedData
          .dailyTips[dayOfYear % DashboardSeedData.dailyTips.length];
      final id = 'notif-daily-tip-$dayKey';
      if (!_dismissedIds.contains(id)) {
        generated.add(
          AppNotification(
            id: id,
            category: NotificationCategory.dailyTip,
            title: isTamil ? 'தினசரி சட்டக் குறிப்பு: ${tip.title}' : 'Daily Tip: ${tip.title}',
            body: tip.body,
            createdAt: now,
            targetRoute: AppRoutes.guide,
            isRead: _readIds.contains(id),
          ),
        );
      }
    }

    // 2. Lesson Reminder (scheduled at user's chosen time)
    if (_settings.lessonRemindersEnabled) {
      final progress = LearningProgressService.instance;
      ModuleLesson? nextLesson;
      for (final lesson in LearningCurriculum.allLessons) {
        if (!progress.isLessonCompleted(lesson.id)) {
          nextLesson = lesson;
          break;
        }
      }
      final id = 'notif-lesson-reminder-$dayKey';
      if (nextLesson != null && !_dismissedIds.contains(id)) {
        final l10n = LocaleService.instance.l10n;
        generated.add(
          AppNotification(
            id: id,
            category: NotificationCategory.lessonReminder,
            title: isTamil
                ? 'இன்றைய பாட நினைவூட்டல் (${_settings.formattedTime})'
                : 'Daily Lesson Reminder (${_settings.formattedTime})',
            body: isTamil
                ? 'அடுத்த பாடம்: "${l10n.lessonTitle(nextLesson)}" (${nextLesson.durationMinutes} நிமிடம்).'
                : 'Up next: "${nextLesson.title}" (${nextLesson.durationMinutes} min read).',
            createdAt: now.subtract(const Duration(minutes: 15)),
            targetRoute: AppRoutes.learningModules,
            isRead: _readIds.contains(id),
          ),
        );
      }
    }

    // 3. Unfinished Learning Reminder
    if (_settings.unfinishedLearningEnabled) {
      final progress = LearningProgressService.instance;
      final remaining = progress.totalCount - progress.completedCount;
      final id = 'notif-unfinished-$remaining';
      if (remaining > 0 && !_dismissedIds.contains(id)) {
        generated.add(
          AppNotification(
            id: id,
            category: NotificationCategory.unfinishedLearning,
            title: isTamil
                ? 'முடியாத பாடங்கள் ($remaining மீதமுள்ளது)'
                : 'Continue Your Learning ($remaining lessons left)',
            body: isTamil
                ? 'நீங்கள் ${progress.completedCount}/${progress.totalCount} பாடங்களை முடித்துள்ளீர்கள். இன்றே தொடருங்கள்!'
                : 'You have completed ${progress.completedCount} of ${progress.totalCount} lessons. Pick up right where you left off!',
            createdAt: now.subtract(const Duration(hours: 1)),
            targetRoute: AppRoutes.learningModules,
            isRead: _readIds.contains(id),
          ),
        );
      }
    }

    // 4. Quiz & Assessment Notification
    if (_settings.quizNotificationsEnabled) {
      final needsPostTest = AssessmentService.instance.preTestResult != null &&
          AssessmentService.instance.postTestResult == null;
      final id = needsPostTest
          ? 'notif-quiz-post-test'
          : 'notif-quiz-check-${profile.quizHistory.length}';

      if (!_dismissedIds.contains(id)) {
        generated.add(
          AppNotification(
            id: id,
            category: NotificationCategory.quizAlert,
            title: needsPostTest
                ? (isTamil
                    ? 'பின்-தேர்வு (Post-Test) தயாராக உள்ளது!'
                    : 'Ready for Your Post-Test Assessment!')
                : (isTamil
                    ? 'வினாடி வினா மூலம் உங்கள் அறிவைச் சோதியுங்கள்'
                    : 'Time for a Quick Legal Awareness Quiz'),
            body: needsPostTest
                ? (isTamil
                    ? 'உங்கள் முன்னேற்ற சதவீதத்தைக் காண பின்-தேர்வை எழுதுங்கள்.'
                    : 'Take your Post-Test now to compare scores and measure your improvement percentage.')
                : (isTamil
                    ? 'தற்போதைய சராசரி: ${profile.averageQuizScore}%. புதிய சூழல் வினாடி வினாவை முயற்சிக்கவும்.'
                    : 'Current quiz average: ${profile.averageQuizScore}%. Try a Scenario-Based or True/False quiz to boost mastery.'),
            createdAt: now.subtract(const Duration(hours: 2)),
            targetRoute:
                needsPostTest ? AppRoutes.assessments : AppRoutes.quiz,
            isRead: _readIds.contains(id),
          ),
        );
      }
    }

    _notifications = generated;
    notifyListeners();
  }

  /// Inserts an immediate preview notification for testing user settings.
  void sendPreviewNotification(NotificationCategory category) {
    final isTamil = LocaleService.instance.isTamil;
    final now = DateTime.now();
    final preview = AppNotification(
      id: 'preview-${category.id}-${now.millisecondsSinceEpoch}',
      category: category,
      title: isTamil
          ? '${category.labelTa} (சோதனை)'
          : '${category.labelEn} (Preview)',
      body: isTamil
          ? 'உங்கள் அறிவிப்பு அமைப்பு ${_settings.formattedTime} மணிக்கு இயக்கப்பட்டுள்ளது.'
          : 'Your ${category.labelEn.toLowerCase()} notifications are active and scheduled for ${_settings.formattedTime}.',
      createdAt: now,
      targetRoute: switch (category) {
        NotificationCategory.dailyTip => AppRoutes.guide,
        NotificationCategory.lessonReminder => AppRoutes.learningModules,
        NotificationCategory.unfinishedLearning => AppRoutes.learningModules,
        NotificationCategory.quizAlert => AppRoutes.quiz,
      },
      isRead: false,
    );

    _notifications = [preview, ..._notifications];
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    _readIds.add(id);
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    await StorageService.instance.setString(
      _readIdsKey,
      jsonEncode(_readIds.toList()),
    );
    notifyListeners();
  }

  Future<void> markAllRead() async {
    for (final n in _notifications) {
      _readIds.add(n.id);
    }
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await StorageService.instance.setString(
      _readIdsKey,
      jsonEncode(_readIds.toList()),
    );
    notifyListeners();
  }

  Future<void> dismiss(String id) async {
    _dismissedIds.add(id);
    _notifications = _notifications.where((n) => n.id != id).toList();
    await StorageService.instance.setString(
      _dismissedIdsKey,
      jsonEncode(_dismissedIds.toList()),
    );
    notifyListeners();
  }

  Future<void> restoreAll() async {
    _dismissedIds.clear();
    _readIds.clear();
    await StorageService.instance.setString(_dismissedIdsKey, '[]');
    await StorageService.instance.setString(_readIdsKey, '[]');
    await refreshNotifications();
  }
}
