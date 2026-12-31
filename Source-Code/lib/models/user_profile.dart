import 'dart:convert';

/// A single completed quiz attempt stored in the user's quiz history.
class QuizHistoryEntry {
  const QuizHistoryEntry({
    required this.id,
    required this.title,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final String id;
  final String title;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  double get percentage =>
      totalQuestions == 0 ? 0.0 : (score / totalQuestions) * 100.0;

  bool get passed => percentage >= 70.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizHistoryEntry.fromJson(Map<String, dynamic> json) {
    return QuizHistoryEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Quiz',
      score: json['score'] as int? ?? 0,
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// A saved legal awareness guide, license, or compliance reference.
class BookmarkItem {
  const BookmarkItem({
    required this.id,
    required this.title,
    required this.category,
    required this.savedAt,
  });

  final String id;
  final String title;
  final String category;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'savedAt': savedAt.toIso8601String(),
      };

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    return BookmarkItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Bookmark',
      category: json['category'] as String? ?? 'General',
      savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Comprehensive user profile model for LICENSIA.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.avatarIndex,
    required this.preferredLanguage,
    required this.completedModules,
    required this.totalModules,
    required this.streakDays,
    required this.notificationsEnabled,
    required this.quizHistory,
    required this.bookmarks,
  });

  final String name;
  final String email;
  final String photoUrl;
  final int avatarIndex;
  final String preferredLanguage;
  final int completedModules;
  final int totalModules;
  final int streakDays;
  final bool notificationsEnabled;
  final List<QuizHistoryEntry> quizHistory;
  final List<BookmarkItem> bookmarks;

  double get learningProgress =>
      totalModules == 0 ? 0.0 : (completedModules / totalModules).clamp(0.0, 1.0);

  int get averageQuizScore {
    if (quizHistory.isEmpty) return 0;
    final total = quizHistory.fold<double>(
      0.0,
      (sum, entry) => sum + entry.percentage,
    );
    return (total / quizHistory.length).round();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? photoUrl,
    int? avatarIndex,
    String? preferredLanguage,
    int? completedModules,
    int? totalModules,
    int? streakDays,
    bool? notificationsEnabled,
    List<QuizHistoryEntry>? quizHistory,
    List<BookmarkItem>? bookmarks,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      completedModules: completedModules ?? this.completedModules,
      totalModules: totalModules ?? this.totalModules,
      streakDays: streakDays ?? this.streakDays,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      quizHistory: quizHistory ?? this.quizHistory,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'avatarIndex': avatarIndex,
        'preferredLanguage': preferredLanguage,
        'completedModules': completedModules,
        'totalModules': totalModules,
        'streakDays': streakDays,
        'notificationsEnabled': notificationsEnabled,
        'quizHistory': quizHistory.map((e) => e.toJson()).toList(),
        'bookmarks': bookmarks.map((e) => e.toJson()).toList(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final historyRaw = json['quizHistory'] as List<dynamic>? ?? const [];
    final bookmarksRaw = json['bookmarks'] as List<dynamic>? ?? const [];

    return UserProfile(
      name: json['name'] as String? ?? 'LICENSIA Learner',
      email: json['email'] as String? ?? 'guest@licensia.app',
      photoUrl: json['photoUrl'] as String? ?? '',
      avatarIndex: json['avatarIndex'] as int? ?? 0,
      preferredLanguage: json['preferredLanguage'] as String? ?? 'English',
      completedModules: json['completedModules'] as int? ?? 0,
      totalModules: json['totalModules'] as int? ?? 12,
      streakDays: json['streakDays'] as int? ?? 0,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      quizHistory: historyRaw
          .whereType<Map<String, dynamic>>()
          .map(QuizHistoryEntry.fromJson)
          .toList(),
      bookmarks: bookmarksRaw
          .whereType<Map<String, dynamic>>()
          .map(BookmarkItem.fromJson)
          .toList(),
    );
  }

  factory UserProfile.fromJsonString(String raw) {
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static UserProfile defaults({String? name, String? email, String? photoUrl}) {
    final now = DateTime.now();
    return UserProfile(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'LICENSIA Learner',
      email: (email != null && email.trim().isNotEmpty) ? email.trim() : 'learner@licensia.app',
      photoUrl: photoUrl ?? '',
      avatarIndex: 0,
      preferredLanguage: 'English',
      completedModules: 5,
      totalModules: 12,
      streakDays: 4,
      notificationsEnabled: true,
      quizHistory: [
        QuizHistoryEntry(
          id: 'q1',
          title: 'Road Safety & Licensing Basics',
          score: 9,
          totalQuestions: 10,
          completedAt: now.subtract(const Duration(days: 1)),
        ),
        QuizHistoryEntry(
          id: 'q2',
          title: 'Traffic Signs & Signals',
          score: 7,
          totalQuestions: 10,
          completedAt: now.subtract(const Duration(days: 3)),
        ),
      ],
      bookmarks: [
        BookmarkItem(
          id: 'b1',
          title: 'Learner License Eligibility Checklist',
          category: 'Licensing',
          savedAt: now.subtract(const Duration(days: 2)),
        ),
        BookmarkItem(
          id: 'b2',
          title: 'Motor Vehicle Act Penalty Overview',
          category: 'Legal Awareness',
          savedAt: now.subtract(const Duration(days: 5)),
        ),
      ],
    );
  }
}
