import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../models/personal_note.dart';
import '../models/user_profile.dart';
import 'auth_service.dart';
import 'offline_sync_service.dart';
import 'profile_service.dart';
import 'storage_service.dart';

/// Manages favorite lessons, license bookmarks, and personal study notes with
/// local persistence and cross-device Cloud Firestore synchronization.
class BookmarksNotesService extends ChangeNotifier {
  BookmarksNotesService._();

  static final BookmarksNotesService instance = BookmarksNotesService._();

  static const String _notesKey = 'licensia_personal_notes_v1';
  static const String _favoritesKey = 'licensia_favorite_lessons_v1';

  List<PersonalNote> _notes = <PersonalNote>[];
  Set<String> _favoriteLessonIds = <String>{};
  bool _syncing = false;
  String? _syncMessage;

  List<PersonalNote> get notes => List.unmodifiable(_notes);
  Set<String> get favoriteLessonIds => Set.unmodifiable(_favoriteLessonIds);
  bool get isSyncing => _syncing;
  String? get syncMessage => _syncMessage;

  List<BookmarkItem> get bookmarks =>
      ProfileService.instance.currentProfile.bookmarks;

  bool isLessonFavorite(String lessonId) =>
      _favoriteLessonIds.contains(lessonId);

  Future<void> loadAll() async {
    await StorageService.instance.init();
    await ProfileService.instance.loadProfile();

    final rawNotes = StorageService.instance.getString(_notesKey);
    if (rawNotes != null && rawNotes.isNotEmpty) {
      try {
        _notes = PersonalNote.decodeList(rawNotes);
      } catch (_) {
        _notes = <PersonalNote>[];
      }
    }

    final rawFavs = StorageService.instance.getString(_favoritesKey);
    if (rawFavs != null && rawFavs.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawFavs) as List<dynamic>;
        _favoriteLessonIds = decoded.whereType<String>().toSet();
      } catch (_) {
        _favoriteLessonIds = <String>{};
      }
    }

    notifyListeners();
  }

  Future<void> toggleFavoriteLesson(String lessonId) async {
    if (_favoriteLessonIds.contains(lessonId)) {
      _favoriteLessonIds.remove(lessonId);
    } else {
      _favoriteLessonIds.add(lessonId);
    }
    await StorageService.instance.setString(
      _favoritesKey,
      jsonEncode(_favoriteLessonIds.toList()),
    );
    notifyListeners();
    await OfflineSyncService.instance.notifyDataChanged();
  }

  Future<void> bookmarkLicense(CcLicenseDetail license) async {
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: 'license-${license.id}',
        title: '${license.code} — ${license.fullName}',
        category: 'CC Licenses',
        savedAt: DateTime.now(),
      ),
    );
    notifyListeners();
    await OfflineSyncService.instance.notifyDataChanged();
  }

  Future<void> removeBookmark(String bookmarkId) async {
    await ProfileService.instance.removeBookmark(bookmarkId);
    notifyListeners();
    await OfflineSyncService.instance.notifyDataChanged();
  }

  Future<PersonalNote> addNote({
    required String title,
    required String body,
    required String tag,
  }) async {
    final note = PersonalNote(
      id: 'note-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      tag: tag.trim().isEmpty ? 'General' : tag.trim(),
      updatedAt: DateTime.now(),
    );
    _notes = [note, ..._notes];
    await _saveNotes();
    return note;
  }

  Future<void> updateNote(PersonalNote updatedNote) async {
    _notes = _notes
        .map((n) => n.id == updatedNote.id ? updatedNote : n)
        .toList();
    await _saveNotes();
  }

  Future<void> deleteNote(String noteId) async {
    _notes = _notes.where((n) => n.id != noteId).toList();
    await _saveNotes();
  }

  Future<void> _saveNotes() async {
    await StorageService.instance.setString(
      _notesKey,
      PersonalNote.encodeList(_notes),
    );
    notifyListeners();
    await OfflineSyncService.instance.notifyDataChanged();
  }

  /// Synchronizes bookmarks, favorite lessons, and personal notes across devices
  /// via Cloud Firestore (pull-merge + push).
  Future<String> syncAcrossDevices() async {
    _syncing = true;
    notifyListeners();

    try {
      if (Firebase.apps.isEmpty) {
        _syncMessage =
            'Saved locally on this device. Connect Firebase to sync across Android & Web.';
        _syncing = false;
        notifyListeners();
        return _syncMessage!;
      }

      final uid = AuthService.instance.currentUser?.uid ?? 'guest_local_user';
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('licensia_sync')
          .doc('saved_content');

      // Pull & merge remote notes/favorites if present
      final snapshot = await docRef.get();
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        final remoteFavs = (data['favoriteLessonIds'] as List<dynamic>? ?? const [])
            .whereType<String>();
        _favoriteLessonIds.addAll(remoteFavs);

        final remoteNotesRaw = data['personalNotes'] as List<dynamic>? ?? const [];
        final localIds = _notes.map((n) => n.id).toSet();
        for (final item in remoteNotesRaw.whereType<Map<String, dynamic>>()) {
          final parsed = PersonalNote.fromJson(item);
          if (!localIds.contains(parsed.id)) {
            _notes = [..._notes, parsed];
          }
        }
      }

      // Push unified state
      await docRef.set(
        {
          'uid': uid,
          'favoriteLessonIds': _favoriteLessonIds.toList(),
          'bookmarks': bookmarks.map((b) => b.toJson()).toList(),
          'personalNotes': _notes.map((n) => n.toJson()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await StorageService.instance.setString(
        _favoritesKey,
        jsonEncode(_favoriteLessonIds.toList()),
      );
      await StorageService.instance.setString(
        _notesKey,
        PersonalNote.encodeList(_notes),
      );

      _syncMessage = 'Bookmarks, favorite lessons & notes synced across devices.';
      _syncing = false;
      notifyListeners();
      return _syncMessage!;
    } catch (_) {
      _syncMessage =
          'Saved locally. Cross-device sync will retry when Firebase is reachable.';
      _syncing = false;
      notifyListeners();
      return _syncMessage!;
    }
  }
}
