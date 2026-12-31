import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Categories of notifications supported in LICENSIA.
enum NotificationCategory {
  dailyTip(
    id: 'daily_tip',
    labelEn: 'Daily Legal Tip',
    labelTa: 'தினசரி சட்டக் குறிப்பு',
    icon: Icons.tips_and_updates_outlined,
    color: Color(0xFF1565C0),
  ),
  lessonReminder(
    id: 'lesson_reminder',
    labelEn: 'Lesson Reminder',
    labelTa: 'பாட நினைவூட்டல்',
    icon: Icons.school_outlined,
    color: Color(0xFF0284C7),
  ),
  unfinishedLearning(
    id: 'unfinished_learning',
    labelEn: 'Unfinished Learning',
    labelTa: 'முடியாத பாடங்கள்',
    icon: Icons.pending_actions_rounded,
    color: Color(0xFFD97706),
  ),
  quizAlert(
    id: 'quiz_alert',
    labelEn: 'Quiz Notification',
    labelTa: 'வினாடி வினா அறிவிப்பு',
    icon: Icons.quiz_outlined,
    color: Color(0xFF4F46E5),
  );

  const NotificationCategory({
    required this.id,
    required this.labelEn,
    required this.labelTa,
    required this.icon,
    required this.color,
  });

  final String id;
  final String labelEn;
  final String labelTa;
  final IconData icon;
  final Color color;

  String label({required bool isTamil}) => isTamil ? labelTa : labelEn;
}

/// User-controlled notification preferences persisted locally.
class NotificationSettings {
  const NotificationSettings({
    required this.masterEnabled,
    required this.dailyTipsEnabled,
    required this.lessonRemindersEnabled,
    required this.unfinishedLearningEnabled,
    required this.quizNotificationsEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final bool masterEnabled;
  final bool dailyTipsEnabled;
  final bool lessonRemindersEnabled;
  final bool unfinishedLearningEnabled;
  final bool quizNotificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  String get formattedTime {
    final h = reminderHour.toString().padLeft(2, '0');
    final m = reminderMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  NotificationSettings copyWith({
    bool? masterEnabled,
    bool? dailyTipsEnabled,
    bool? lessonRemindersEnabled,
    bool? unfinishedLearningEnabled,
    bool? quizNotificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return NotificationSettings(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      dailyTipsEnabled: dailyTipsEnabled ?? this.dailyTipsEnabled,
      lessonRemindersEnabled:
          lessonRemindersEnabled ?? this.lessonRemindersEnabled,
      unfinishedLearningEnabled:
          unfinishedLearningEnabled ?? this.unfinishedLearningEnabled,
      quizNotificationsEnabled:
          quizNotificationsEnabled ?? this.quizNotificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'masterEnabled': masterEnabled,
        'dailyTipsEnabled': dailyTipsEnabled,
        'lessonRemindersEnabled': lessonRemindersEnabled,
        'unfinishedLearningEnabled': unfinishedLearningEnabled,
        'quizNotificationsEnabled': quizNotificationsEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  String toJsonString() => jsonEncode(toJson());

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      masterEnabled: json['masterEnabled'] as bool? ?? true,
      dailyTipsEnabled: json['dailyTipsEnabled'] as bool? ?? true,
      lessonRemindersEnabled: json['lessonRemindersEnabled'] as bool? ?? true,
      unfinishedLearningEnabled:
          json['unfinishedLearningEnabled'] as bool? ?? true,
      quizNotificationsEnabled:
          json['quizNotificationsEnabled'] as bool? ?? true,
      reminderHour: json['reminderHour'] as int? ?? 9,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
    );
  }

  factory NotificationSettings.fromJsonString(String raw) =>
      NotificationSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  static const NotificationSettings defaults = NotificationSettings(
    masterEnabled: true,
    dailyTipsEnabled: true,
    lessonRemindersEnabled: true,
    unfinishedLearningEnabled: true,
    quizNotificationsEnabled: true,
    reminderHour: 9,
    reminderMinute: 0,
  );
}

/// An actionable notification item displayed in the LICENSIA Notification Centre.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.targetRoute,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAt;
  final String targetRoute;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      body: body,
      createdAt: createdAt,
      targetRoute: targetRoute,
      isRead: isRead ?? this.isRead,
    );
  }
}
