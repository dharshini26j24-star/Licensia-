import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../models/learning_module.dart';
import '../models/quiz_models.dart';
import 'auth_service.dart';
import 'firebase_database_service.dart';
import 'storage_service.dart';

/// User role for role-based access control (RBAC).
enum UserRole {
  learner('Learner'),
  moderator('Moderator'),
  admin('Administrator');

  const UserRole(this.label);
  final String label;

  static UserRole fromName(String? value) => UserRole.values.firstWhere(
        (r) => r.name == value,
        orElse: () => UserRole.learner,
      );
}

/// Managed user record displayed in the Admin Dashboard.
class AdminUserRecord {
  const AdminUserRecord({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
    required this.completedLessons,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool active;
  final int completedLessons;

  AdminUserRecord copyWith({
    String? name,
    String? email,
    UserRole? role,
    bool? active,
    int? completedLessons,
  }) {
    return AdminUserRecord(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      active: active ?? this.active,
      completedLessons: completedLessons ?? this.completedLessons,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'active': active,
        'completedLessons': completedLessons,
      };

  factory AdminUserRecord.fromJson(Map<String, dynamic> json) {
    return AdminUserRecord(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      role: UserRole.fromName(json['role'] as String?),
      active: json['active'] as bool? ?? true,
      completedLessons: json['completedLessons'] as int? ?? 0,
    );
  }
}

/// Managed lesson item editable by administrators.
class AdminLessonItem {
  const AdminLessonItem({
    required this.id,
    required this.title,
    required this.level,
    required this.durationMinutes,
    required this.summary,
  });

  final String id;
  final String title;
  final String level;
  final int durationMinutes;
  final String summary;

  AdminLessonItem copyWith({
    String? title,
    String? level,
    int? durationMinutes,
    String? summary,
  }) {
    return AdminLessonItem(
      id: id,
      title: title ?? this.title,
      level: level ?? this.level,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      summary: summary ?? this.summary,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'level': level,
        'durationMinutes': durationMinutes,
        'summary': summary,
      };

  factory AdminLessonItem.fromJson(Map<String, dynamic> json) {
    return AdminLessonItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      level: json['level'] as String? ?? 'Beginner',
      durationMinutes: json['durationMinutes'] as int? ?? 5,
      summary: json['summary'] as String? ?? '',
    );
  }
}

/// Managed licence information entry editable by administrators.
class AdminLicenceItem {
  const AdminLicenceItem({
    required this.id,
    required this.code,
    required this.fullName,
    required this.summary,
    required this.commercialUse,
    required this.derivativesAllowed,
  });

  final String id;
  final String code;
  final String fullName;
  final String summary;
  final bool commercialUse;
  final bool derivativesAllowed;

  AdminLicenceItem copyWith({
    String? code,
    String? fullName,
    String? summary,
    bool? commercialUse,
    bool? derivativesAllowed,
  }) {
    return AdminLicenceItem(
      id: id,
      code: code ?? this.code,
      fullName: fullName ?? this.fullName,
      summary: summary ?? this.summary,
      commercialUse: commercialUse ?? this.commercialUse,
      derivativesAllowed: derivativesAllowed ?? this.derivativesAllowed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'fullName': fullName,
        'summary': summary,
        'commercialUse': commercialUse,
        'derivativesAllowed': derivativesAllowed,
      };

  factory AdminLicenceItem.fromJson(Map<String, dynamic> json) {
    return AdminLicenceItem(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      commercialUse: json['commercialUse'] as bool? ?? false,
      derivativesAllowed: json['derivativesAllowed'] as bool? ?? false,
    );
  }
}

/// Managed supplementary learning material (handouts, guides, videos, infographics).
class LearningMaterialItem {
  const LearningMaterialItem({
    required this.id,
    required this.title,
    required this.type,
    required this.language,
    required this.urlOrPath,
    required this.published,
  });

  final String id;
  final String title;
  final String type;
  final String language;
  final String urlOrPath;
  final bool published;

  LearningMaterialItem copyWith({
    String? title,
    String? type,
    String? language,
    String? urlOrPath,
    bool? published,
  }) {
    return LearningMaterialItem(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      language: language ?? this.language,
      urlOrPath: urlOrPath ?? this.urlOrPath,
      published: published ?? this.published,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'language': language,
        'urlOrPath': urlOrPath,
        'published': published,
      };

  factory LearningMaterialItem.fromJson(Map<String, dynamic> json) {
    return LearningMaterialItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? 'PDF Guide',
      language: json['language'] as String? ?? 'English',
      urlOrPath: json['urlOrPath'] as String? ?? '',
      published: json['published'] as bool? ?? true,
    );
  }
}

/// Managed quiz question editable by administrators.
class AdminQuizQuestionItem {
  const AdminQuizQuestionItem({
    required this.id,
    required this.packTitle,
    required this.typeLabel,
    required this.prompt,
    required this.correctAnswer,
    required this.explanation,
  });

  final String id;
  final String packTitle;
  final String typeLabel;
  final String prompt;
  final String correctAnswer;
  final String explanation;

  AdminQuizQuestionItem copyWith({
    String? packTitle,
    String? typeLabel,
    String? prompt,
    String? correctAnswer,
    String? explanation,
  }) {
    return AdminQuizQuestionItem(
      id: id,
      packTitle: packTitle ?? this.packTitle,
      typeLabel: typeLabel ?? this.typeLabel,
      prompt: prompt ?? this.prompt,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'packTitle': packTitle,
        'typeLabel': typeLabel,
        'prompt': prompt,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
      };

  factory AdminQuizQuestionItem.fromJson(Map<String, dynamic> json) {
    return AdminQuizQuestionItem(
      id: json['id'] as String? ?? '',
      packTitle: json['packTitle'] as String? ?? '',
      typeLabel: json['typeLabel'] as String? ?? 'Multiple Choice',
      prompt: json['prompt'] as String? ?? '',
      correctAnswer: json['correctAnswer'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

/// Role-based access control and administrative content management service.
class AdminService extends ChangeNotifier {
  AdminService._();

  static final AdminService instance = AdminService._();

  static const String _storageKey = 'licensia_admin_state_v1';
  static const String defaultAdminEmail = 'admin@licensia.app';
  static const String defaultAdminPasscode = 'LICENSIA-ADMIN-2026';

  UserRole _currentRole = UserRole.learner;
  String? _authenticatedAdminEmail;
  bool _loaded = false;

  List<AdminUserRecord> _users = [];
  List<AdminLessonItem> _lessons = [];
  List<AdminLicenceItem> _licences = [];
  List<LearningMaterialItem> _materials = [];
  List<AdminQuizQuestionItem> _quizQuestions = [];

  UserRole get currentRole => _currentRole;
  bool get isAuthorizedAdmin => _currentRole == UserRole.admin;
  String? get authenticatedAdminEmail => _authenticatedAdminEmail;

  List<AdminUserRecord> get users => List.unmodifiable(_users);
  List<AdminLessonItem> get lessons => List.unmodifiable(_lessons);
  List<AdminLicenceItem> get licences => List.unmodifiable(_licences);
  List<LearningMaterialItem> get materials => List.unmodifiable(_materials);
  List<AdminQuizQuestionItem> get quizQuestions =>
      List.unmodifiable(_quizQuestions);

  Future<void> init() async {
    await StorageService.instance.init();
    if (!_loaded) {
      _loadFromStorageOrSeed();
      _loaded = true;
    }
    await _checkFirebaseAdminClaim();
    notifyListeners();
  }

  Future<void> _checkFirebaseAdminClaim() async {
    try {
      final user = AuthService.instance.currentUser;
      if (user != null) {
        final tokenResult = await user.getIdTokenResult();
        if (tokenResult.claims?['admin'] == true) {
          _currentRole = UserRole.admin;
          _authenticatedAdminEmail = user.email ?? defaultAdminEmail;
        }
      }
    } catch (_) {
      // Firebase may not be initialized in offline/test mode.
    }
  }

  /// Verifies administrator credentials for role-based access to the Admin Dashboard.
  Future<bool> authenticateAdmin({
    required String email,
    required String passcode,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final matchedAdminUser = _users.any(
      (u) =>
          u.email.toLowerCase() == normalizedEmail &&
          u.role == UserRole.admin &&
          u.active,
    );

    if ((normalizedEmail == defaultAdminEmail || matchedAdminUser) &&
        passcode.trim() == defaultAdminPasscode) {
      _currentRole = UserRole.admin;
      _authenticatedAdminEmail = normalizedEmail;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockAdminSession() {
    _currentRole = UserRole.learner;
    _authenticatedAdminEmail = null;
    notifyListeners();
  }

  void _requireAdmin() {
    if (!isAuthorizedAdmin) {
      throw StateError('Unauthorized: Administrator role required.');
    }
  }

  void _loadFromStorageOrSeed() {
    final raw = StorageService.instance.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _users = (map['users'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AdminUserRecord.fromJson)
            .toList();
        _lessons = (map['lessons'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AdminLessonItem.fromJson)
            .toList();
        _licences = (map['licences'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AdminLicenceItem.fromJson)
            .toList();
        _materials = (map['materials'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(LearningMaterialItem.fromJson)
            .toList();
        _quizQuestions = (map['quizQuestions'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AdminQuizQuestionItem.fromJson)
            .toList();
        return;
      } catch (_) {
        // Fall through to default seed data if malformed.
      }
    }

    _users = [
      const AdminUserRecord(
        id: 'u-admin',
        name: 'LICENSIA Chief Admin',
        email: defaultAdminEmail,
        role: UserRole.admin,
        active: true,
        completedLessons: 12,
      ),
      const AdminUserRecord(
        id: 'u-mod',
        name: 'Kavya Subramanian',
        email: 'moderator@licensia.app',
        role: UserRole.moderator,
        active: true,
        completedLessons: 9,
      ),
      const AdminUserRecord(
        id: 'u-1',
        name: 'Arjun Nair',
        email: 'arjun.learner@licensia.app',
        role: UserRole.learner,
        active: true,
        completedLessons: 5,
      ),
    ];

    _lessons = [
      for (final module in LearningCurriculum.modules)
        for (final lesson in module.lessons)
          AdminLessonItem(
            id: lesson.id,
            title: lesson.title,
            level: module.level.label,
            durationMinutes: lesson.durationMinutes,
            summary: lesson.summary,
          ),
    ];

    _licences = CcLicenseCatalog.all
        .map(
          (l) => AdminLicenceItem(
            id: l.id,
            code: l.code,
            fullName: l.fullName,
            summary: l.summary,
            commercialUse: l.commercialUse,
            derivativesAllowed: l.derivativesAllowed,
          ),
        )
        .toList();

    _materials = [
      const LearningMaterialItem(
        id: 'mat-1',
        title: 'TASL Attribution Pocket Reference (PDF)',
        type: 'PDF Guide',
        language: 'English & Tamil',
        urlOrPath: 'lessons/beg-2-2/tasl_guide.pdf',
        published: true,
      ),
      const LearningMaterialItem(
        id: 'mat-2',
        title: 'Six Creative Commons Licenses Infographic',
        type: 'Infographic',
        language: 'English',
        urlOrPath: 'licences/cc_matrix_poster.png',
        published: true,
      ),
      const LearningMaterialItem(
        id: 'mat-3',
        title: 'Open-Source Software vs CC Licensing Deck',
        type: 'Slide Deck',
        language: 'Tamil',
        urlOrPath: 'lessons/int-2-1/oss_vs_cc_ta.pdf',
        published: false,
      ),
    ];

    _quizQuestions = [
      for (final pack in QuizCatalog.packs)
        for (final q in pack.questions)
          AdminQuizQuestionItem(
            id: q.id,
            packTitle: pack.title,
            typeLabel: q.type.label,
            prompt: q.prompt,
            correctAnswer: q.options[q.correctIndex],
            explanation: q.explanation,
          ),
    ];
  }

  Future<void> _persist() async {
    await StorageService.instance.setString(
      _storageKey,
      jsonEncode({
        'users': _users.map((e) => e.toJson()).toList(),
        'lessons': _lessons.map((e) => e.toJson()).toList(),
        'licences': _licences.map((e) => e.toJson()).toList(),
        'materials': _materials.map((e) => e.toJson()).toList(),
        'quizQuestions': _quizQuestions.map((e) => e.toJson()).toList(),
      }),
    );
    notifyListeners();
  }

  // --- Users CRUD ---
  Future<void> upsertUser(AdminUserRecord user) async {
    _requireAdmin();
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      _users[idx] = user;
    } else {
      _users = [user, ..._users];
    }
    await _persist();
  }

  Future<void> deleteUser(String id) async {
    _requireAdmin();
    _users = _users.where((u) => u.id != id).toList();
    await _persist();
  }

  // --- Lessons CRUD ---
  Future<void> upsertLesson(AdminLessonItem lesson) async {
    _requireAdmin();
    final idx = _lessons.indexWhere((l) => l.id == lesson.id);
    if (idx >= 0) {
      _lessons[idx] = lesson;
    } else {
      _lessons = [lesson, ..._lessons];
    }
    await _persist();
  }

  Future<void> deleteLesson(String id) async {
    _requireAdmin();
    _lessons = _lessons.where((l) => l.id != id).toList();
    await _persist();
  }

  // --- Licences CRUD ---
  Future<void> upsertLicence(AdminLicenceItem licence) async {
    _requireAdmin();
    final idx = _licences.indexWhere((l) => l.id == licence.id);
    if (idx >= 0) {
      _licences[idx] = licence;
    } else {
      _licences = [licence, ..._licences];
    }
    await _persist();
  }

  Future<void> deleteLicence(String id) async {
    _requireAdmin();
    _licences = _licences.where((l) => l.id != id).toList();
    await _persist();
  }

  // --- Learning Materials CRUD ---
  Future<void> upsertMaterial(LearningMaterialItem material) async {
    _requireAdmin();
    final idx = _materials.indexWhere((m) => m.id == material.id);
    if (idx >= 0) {
      _materials[idx] = material;
    } else {
      _materials = [material, ..._materials];
    }
    await _persist();
  }

  Future<void> deleteMaterial(String id) async {
    _requireAdmin();
    _materials = _materials.where((m) => m.id != id).toList();
    await _persist();
  }

  // --- Quiz Questions CRUD ---
  Future<void> upsertQuizQuestion(AdminQuizQuestionItem question) async {
    _requireAdmin();
    final idx = _quizQuestions.indexWhere((q) => q.id == question.id);
    if (idx >= 0) {
      _quizQuestions[idx] = question;
    } else {
      _quizQuestions = [question, ..._quizQuestions];
    }
    await _persist();
  }

  Future<void> deleteQuizQuestion(String id) async {
    _requireAdmin();
    _quizQuestions = _quizQuestions.where((q) => q.id != id).toList();
    await _persist();
  }

  /// Pushes the curated catalog to Firestore collections (`lessons`, `licences`, `quizzes`).
  Future<String> seedFirestoreCatalog() async {
    _requireAdmin();
    if (!FirebaseDatabaseService.instance.isReady) {
      return 'Saved locally. Connect Firebase project credentials to seed Cloud Firestore.';
    }
    await FirebaseDatabaseService.instance.seedCuratedCatalog();
    return 'Curated lessons, licences, and quizzes seeded to Cloud Firestore.';
  }
}
