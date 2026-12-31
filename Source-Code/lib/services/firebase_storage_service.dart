import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage service for profile avatars, lesson media resources,
/// and exported personal study notes across Android APK and Web Portal.
class FirebaseStorageService {
  FirebaseStorageService._();

  static final FirebaseStorageService instance = FirebaseStorageService._();

  bool get isReady => Firebase.apps.isNotEmpty;

  FirebaseStorage get _storage => FirebaseStorage.instance;

  /// Uploads a user's profile avatar image and returns its public download URL.
  Future<String?> uploadProfileAvatar({
    required String uid,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    if (!isReady) return null;
    final ref = _storage.ref('users/$uid/avatar.jpg');
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  /// Deletes a user's stored profile avatar.
  Future<void> deleteProfileAvatar(String uid) async {
    if (!isReady) return;
    await _storage.ref('users/$uid/avatar.jpg').delete();
  }

  /// Exports a user's notes backup JSON to Cloud Storage and returns its download URL.
  Future<String?> uploadNotesBackup({
    required String uid,
    required String jsonPayload,
  }) async {
    if (!isReady) return null;
    final ref = _storage.ref('users/$uid/exports/notes_backup.json');
    final bytes = Uint8List.fromList(utf8.encode(jsonPayload));
    await ref.putData(
      bytes,
      SettableMetadata(contentType: 'application/json'),
    );
    return ref.getDownloadURL();
  }

  /// Retrieves a download URL for a curated lesson illustration or PDF handout.
  Future<String?> getLessonResourceUrl({
    required String lessonId,
    required String fileName,
  }) async {
    if (!isReady) return null;
    return _storage.ref('lessons/$lessonId/$fileName').getDownloadURL();
  }
}
