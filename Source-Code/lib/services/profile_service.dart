import '../models/user_profile.dart';
import 'auth_service.dart';
import 'offline_sync_service.dart';
import 'storage_service.dart';

/// Persists and manages the active user profile across Android APK and Web Portal.
class ProfileService {
  ProfileService._();

  static final ProfileService instance = ProfileService._();

  static const String _storageKey = 'licensia_user_profile_v1';

  static const List<String> supportedLanguages = [
    'English',
    'Tamil',
    'Hindi',
    'Spanish',
    'French',
  ];

  UserProfile _profile = UserProfile.defaults();

  UserProfile get currentProfile => _profile;

  Future<UserProfile> loadProfile() async {
    await StorageService.instance.init();
    final raw = StorageService.instance.getString(_storageKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        _profile = UserProfile.fromJsonString(raw);
        return _profile;
      } catch (_) {
        // Fall through to defaults if stored payload is malformed.
      }
    }

    String? authName;
    String? authEmail;
    String? authPhoto;
    try {
      final user = AuthService.instance.currentUser;
      if (user != null) {
        authName = user.displayName;
        authEmail = user.email;
        authPhoto = user.photoURL;
      }
    } catch (_) {
      // Firebase may not be initialized in offline/test sessions.
    }

    _profile = UserProfile.defaults(
      name: authName,
      email: authEmail,
      photoUrl: authPhoto,
    );
    await saveProfile(_profile);
    return _profile;
  }

  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    await StorageService.instance.setString(
      _storageKey,
      profile.toJsonString(),
    );
  }

  Future<UserProfile> updateSettings({
    String? name,
    String? email,
    String? photoUrl,
    int? avatarIndex,
    String? preferredLanguage,
    bool? notificationsEnabled,
  }) async {
    final updated = _profile.copyWith(
      name: name,
      email: email,
      photoUrl: photoUrl,
      avatarIndex: avatarIndex,
      preferredLanguage: preferredLanguage,
      notificationsEnabled: notificationsEnabled,
    );
    await saveProfile(updated);
    return updated;
  }

  Future<UserProfile> removeBookmark(String bookmarkId) async {
    final updated = _profile.copyWith(
      bookmarks:
          _profile.bookmarks.where((item) => item.id != bookmarkId).toList(),
    );
    await saveProfile(updated);
    return updated;
  }

  Future<UserProfile> addBookmark(BookmarkItem item) async {
    if (_profile.bookmarks.any((b) => b.id == item.id)) {
      return _profile;
    }
    final updated = _profile.copyWith(
      bookmarks: [item, ..._profile.bookmarks],
    );
    await saveProfile(updated);
    return updated;
  }

  Future<UserProfile> addQuizEntry(QuizHistoryEntry entry) async {
    await loadProfile();
    final updated = _profile.copyWith(
      quizHistory: [entry, ..._profile.quizHistory],
    );
    await saveProfile(updated);
    await OfflineSyncService.instance.notifyDataChanged();
    return updated;
  }

  Future<UserProfile> syncModuleProgress({
    required int completedModules,
    required int totalModules,
  }) async {
    await loadProfile();
    final updated = _profile.copyWith(
      completedModules: completedModules.clamp(0, totalModules),
      totalModules: totalModules,
    );
    await saveProfile(updated);
    return updated;
  }
}
