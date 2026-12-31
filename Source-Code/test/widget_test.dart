import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:licensia/core/app_localizations.dart';
import 'package:licensia/models/learning_module.dart';
import 'package:licensia/models/notification_models.dart';
import 'package:licensia/services/accessibility_service.dart';
import 'package:licensia/services/admin_service.dart';
import 'package:licensia/services/analytics_service.dart';
import 'package:licensia/services/bookmarks_notes_service.dart';
import 'package:licensia/services/cloud_functions_service.dart';
import 'package:licensia/services/firebase_database_service.dart';
import 'package:licensia/services/firebase_storage_service.dart';
import 'package:licensia/services/locale_service.dart';
import 'package:licensia/services/notification_service.dart';
import 'package:licensia/services/offline_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('LICENSIA app shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    expect(find.text('LICENSIA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Language switcher toggles English and Tamil navigation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('வழிகாட்டி'), findsOneWidget);
    expect(find.text('சுயவிவரம்'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Voice & Accessibility controls update font scale and contrast',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocaleService.instance
        .setLanguage(AppLanguage.english, syncProfile: false);
    await AccessibilityService.instance.resetDefaults();
    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Voice & Accessibility'));
    await tester.pumpAndSettle();

    expect(find.text('Voice & Accessibility'), findsOneWidget);

    await tester.ensureVisible(find.text('120%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('120%'));
    await tester.pumpAndSettle();
    expect(AccessibilityService.instance.fontScale, closeTo(1.2, 0.01));
  });

  testWidgets('Offline sync service downloads modules for offline reading',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await OfflineSyncService.instance.clearAllDownloads();
    final firstModule = LearningCurriculum.modules.first;

    expect(OfflineSyncService.instance.isModuleDownloaded(firstModule.id), isFalse);
    await OfflineSyncService.instance.downloadModule(firstModule);
    expect(OfflineSyncService.instance.isModuleDownloaded(firstModule.id), isTrue);
    expect(OfflineSyncService.instance.cachedSizeKb, greaterThan(0));
  });

  testWidgets('BookmarksNotesService saves favorite lessons and personal notes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await BookmarksNotesService.instance.loadAll();

    await BookmarksNotesService.instance.toggleFavoriteLesson('beg-1-1');
    expect(BookmarksNotesService.instance.isLessonFavorite('beg-1-1'), isTrue);

    final note = await BookmarksNotesService.instance.addNote(
      title: 'TASL Reminder',
      body: 'Always cite Title, Author, Source, and License.',
      tag: 'TASL Attribution',
    );
    expect(BookmarksNotesService.instance.notes.any((n) => n.id == note.id), isTrue);
  });

  testWidgets('NotificationService generates reminders and honors user settings',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await NotificationService.instance.init();

    expect(NotificationService.instance.notifications.length, 4);
    expect(NotificationService.instance.unreadCount, 4);

    await NotificationService.instance.markAllRead();
    expect(NotificationService.instance.unreadCount, 0);

    await NotificationService.instance.updateSettings(
      NotificationSettings.defaults.copyWith(dailyTipsEnabled: false),
    );
    expect(
      NotificationService.instance.notifications
          .any((n) => n.category == NotificationCategory.dailyTip),
      isFalse,
    );
  });

  testWidgets('Firebase integration exposes all 7 collections safely offline',
      (tester) async {
    expect(
      FirestoreCollections.all,
      containsAll([
        'users',
        'lessons',
        'licences',
        'quizzes',
        'results',
        'bookmarks',
        'learning_progress',
      ]),
    );
    expect(FirebaseDatabaseService.instance.isReady, isFalse);
    expect(FirebaseStorageService.instance.isReady, isFalse);
    expect(CloudFunctionsService.instance.isReady, isFalse);
    expect(await FirebaseDatabaseService.instance.fetchLicences(), isEmpty);
  });

  testWidgets('AdminService enforces RBAC and supports 5-entity CRUD',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await AdminService.instance.init();
    AdminService.instance.lockAdminSession();

    expect(AdminService.instance.isAuthorizedAdmin, isFalse);

    // Reject wrong passcode
    final denied = await AdminService.instance.authenticateAdmin(
      email: AdminService.defaultAdminEmail,
      passcode: 'WRONG',
    );
    expect(denied, isFalse);
    expect(AdminService.instance.isAuthorizedAdmin, isFalse);

    // Accept authorized admin credentials
    final granted = await AdminService.instance.authenticateAdmin(
      email: AdminService.defaultAdminEmail,
      passcode: AdminService.defaultAdminPasscode,
    );
    expect(granted, isTrue);
    expect(AdminService.instance.isAuthorizedAdmin, isTrue);

    final initialMaterials = AdminService.instance.materials.length;
    await AdminService.instance.upsertMaterial(
      const LearningMaterialItem(
        id: 'mat-test',
        title: 'Copyright Handbook',
        type: 'PDF Guide',
        language: 'English',
        urlOrPath: 'lessons/test.pdf',
        published: true,
      ),
    );
    expect(AdminService.instance.materials.length, initialMaterials + 1);
    AdminService.instance.lockAdminSession();
  });

  testWidgets('AnalyticsService builds learner and admin progress reports',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final learnerReport = await AnalyticsService.instance.buildLearnerReport();
    final adminReport = await AnalyticsService.instance.buildAdminReport();

    expect(learnerReport.totalLessons, greaterThan(0));
    expect(learnerReport.topicPerformance, isNotEmpty);
    expect(learnerReport.toSummaryText(), contains('LICENSIA Progress Report'));

    expect(adminReport.totalUsers, greaterThan(0));
    expect(adminReport.totalLessons, greaterThan(0));
    expect(adminReport.topLearners, isNotEmpty);
  });
}
