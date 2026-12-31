import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/firebase_bootstrap.dart';
import 'services/accessibility_service.dart';
import 'services/bookmarks_notes_service.dart';
import 'services/locale_service.dart';
import 'services/notification_service.dart';
import 'services/offline_sync_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  await StorageService.instance.init();
  await LocaleService.instance.init();
  await AccessibilityService.instance.init();
  await OfflineSyncService.instance.init();
  await BookmarksNotesService.instance.loadAll();
  await NotificationService.instance.init();
  runApp(const LicensiaApp());
}
