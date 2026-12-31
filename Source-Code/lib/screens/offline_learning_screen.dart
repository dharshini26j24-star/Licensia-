import 'package:material_ui/material_ui.dart';

import '../models/learning_module.dart';
import '../services/learning_progress_service.dart';
import '../services/locale_service.dart';
import '../services/offline_sync_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';
import 'learning_modules_screen.dart';

/// Offline Learning & Firebase Sync Centre allowing learners to download
/// modules for offline reading and synchronize progress & quizzes when online.
class OfflineLearningScreen extends StatefulWidget {
  const OfflineLearningScreen({super.key});

  @override
  State<OfflineLearningScreen> createState() => _OfflineLearningScreenState();
}

class _OfflineLearningScreenState extends State<OfflineLearningScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await OfflineSyncService.instance.init();
    await LearningProgressService.instance.loadProgress();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _syncNow() async {
    final result = await OfflineSyncService.instance.syncWithFirebase();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  Future<void> _downloadModule(LearningModule module) async {
    await OfflineSyncService.instance.downloadModule(module);
    if (!mounted) return;
    final l10n = LocaleService.instance.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.isTamil
              ? '"${l10n.moduleTitle(module)}" ஆஃப்லைன் வாசிப்பிற்கு பதிவிறக்கப்பட்டது'
              : 'Downloaded "${l10n.moduleTitle(module)}" for offline reading',
        ),
      ),
    );
  }

  Future<void> _downloadAll() async {
    await OfflineSyncService.instance.downloadAllModules();
    if (!mounted) return;
    final isTamil = LocaleService.instance.isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil
              ? 'அனைத்து பாடத்தொகுப்புகளும் ஆஃப்லைன் வாசிப்பிற்கு பதிவிறக்கப்பட்டன'
              : 'All modules downloaded for offline reading',
        ),
      ),
    );
  }

  Future<void> _removeModule(LearningModule module) async {
    await OfflineSyncService.instance.removeModule(module.id);
    if (!mounted) return;
    final l10n = LocaleService.instance.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.isTamil
              ? '"${l10n.moduleTitle(module)}" ஆஃப்லைன் சேமிப்பிலிருந்து நீக்கப்பட்டது'
              : 'Removed "${l10n.moduleTitle(module)}" from offline cache',
        ),
      ),
    );
  }

  Future<void> _openOfflineModule(LearningModule module) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ModuleLessonScreen(module: module),
      ),
    );
    if (mounted) setState(() {});
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Not synced yet';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Offline Learning & Sync')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        OfflineSyncService.instance,
        LocaleService.instance,
      ]),
      builder: (context, _) {
        final sync = OfflineSyncService.instance;
        final l10n = LocaleService.instance.l10n;
        final isTamil = l10n.isTamil;
        final allDownloaded =
            sync.downloadedModuleCount == LearningCurriculum.modules.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isTamil ? 'ஆஃப்லைன் கற்றல் & ஒத்திசைவு' : 'Offline Learning & Sync',
            ),
            actions: const [LanguageSwitcher()],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Connection & Firebase Sync Hero Card
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: sync.isOnline
                                  ? [colors.primary, colors.secondary]
                                  : [
                                      const Color(0xFF475569),
                                      const Color(0xFF334155),
                                    ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    sync.isOnline
                                        ? Icons.cloud_done_outlined
                                        : Icons.cloud_off_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      sync.isOnline
                                          ? (isTamil
                                              ? 'இணையம் இணைக்கப்பட்டுள்ளது'
                                              : 'ONLINE • AUTO-SYNC READY')
                                          : (isTamil
                                              ? 'ஆஃப்லைன் பயன்முறை'
                                              : 'OFFLINE MODE • SAVING LOCALLY'),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isTamil
                                    ? 'இணையம் இல்லாமலும் தொடர்ந்து கற்றுக்கொள்ளுங்கள்'
                                    : 'Learn Anywhere — Auto-Sync with Firebase',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isTamil
                                    ? 'பாடங்களைப் பதிவிறக்கம் செய்து ஆஃப்லைனில் படிக்கவும். இணையம் திரும்பியவுடன் உங்கள் முன்னேற்றம் மற்றும் தேர்வு முடிவுகள் Firebase-உடன் தானாக ஒத்திசைக்கப்படும்.'
                                    : 'Download lessons for offline reading. Your completed modules and quiz scores queue locally and automatically synchronize with Firebase when internet returns.',
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  FilledButton.icon(
                                    onPressed: sync.isSyncing ? null : _syncNow,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: colors.primary,
                                    ),
                                    icon: sync.isSyncing
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.sync_rounded),
                                    label: Text(
                                      sync.isSyncing
                                          ? (isTamil
                                              ? 'ஒத்திசைக்கிறது...'
                                              : 'Syncing...')
                                          : (isTamil
                                              ? 'இப்போது ஒத்திசை'
                                              : 'Sync with Firebase'),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed:
                                        allDownloaded ? null : _downloadAll,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white70,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.download_for_offline_outlined,
                                    ),
                                    label: Text(
                                      allDownloaded
                                          ? (isTamil
                                              ? 'அனைத்தும் பதிவிறக்கப்பட்டது'
                                              : 'All Modules Downloaded')
                                          : (isTamil
                                              ? 'அனைத்தையும் பதிவிறக்கு'
                                              : 'Download All Lessons'),
                                    ),
                                  ),
                                ],
                              ),
                              if (sync.lastSyncStatus != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  sync.lastSyncStatus!,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Storage & Sync KPI Row
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final tiles = [
                              StatTile(
                                title: isTamil
                                    ? 'ஆஃப்லைன் பாடங்கள்'
                                    : 'Downloaded Lessons',
                                value:
                                    '${sync.downloadedLessonCount}/${LearningCurriculum.totalLessonCount}',
                                subtitle:
                                    '${sync.cachedSizeKb.toStringAsFixed(1)} KB cached',
                                icon: Icons.download_done_rounded,
                              ),
                              StatTile(
                                title: isTamil
                                    ? 'நிலுவை ஒத்திசைவு'
                                    : 'Pending Sync',
                                value: '${sync.pendingSyncCount}',
                                subtitle: sync.pendingSyncCount == 0
                                    ? (isTamil
                                        ? 'அனைத்தும் சேமிக்கப்பட்டது'
                                        : 'Up to date')
                                    : (isTamil
                                        ? 'இணையம் வந்தவுடன் ஒத்திசைக்கப்படும்'
                                        : 'Queued for Firebase'),
                                icon: Icons.cloud_upload_outlined,
                              ),
                              StatTile(
                                title: isTamil
                                    ? 'கடைசி ஒத்திசைவு'
                                    : 'Last Synced',
                                value: sync.lastSyncedAt == null
                                    ? '—'
                                    : '${sync.lastSyncedAt!.hour.toString().padLeft(2, '0')}:${sync.lastSyncedAt!.minute.toString().padLeft(2, '0')}',
                                subtitle: _formatTimestamp(sync.lastSyncedAt),
                                icon: Icons.history_rounded,
                              ),
                            ];

                            if (constraints.maxWidth >= 760) {
                              return Row(
                                children: tiles
                                    .map(
                                      (t) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                          ),
                                          child: t,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            }
                            return Column(
                              children: tiles
                                  .map(
                                    (t) => Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: t,
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 22),

                        // Section Header + Clear Cache
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                isTamil
                                    ? 'பதிவிறக்கக்கூடிய பாடத்தொகுப்புகள்'
                                    : 'Downloadable Learning Modules',
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            if (sync.downloadedModuleCount > 0)
                              TextButton.icon(
                                onPressed: () async {
                                  await sync.clearAllDownloads();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isTamil
                                            ? 'ஆஃப்லைன் சேமிப்பு அழிக்கப்பட்டது'
                                            : 'Offline downloads cleared',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.delete_sweep_outlined),
                                label: Text(isTamil ? 'அனைத்தையும் நீக்கு' : 'Clear All'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Module Download Cards
                        ...LearningCurriculum.modules.map((module) {
                          final downloaded = sync.isModuleDownloaded(module.id);
                          final completedInMod = LearningProgressService
                              .instance
                              .completedLessonsInModule(module);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: LicensiaCard(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: module.level.color
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      module.icon,
                                      color: module.level.color,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Chip(
                                              label: Text(
                                                l10n.levelLabel(module.level),
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ),
                                            if (downloaded)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF16A34A)
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.offline_pin_rounded,
                                                      size: 14,
                                                      color: Color(0xFF16A34A),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      isTamil
                                                          ? 'ஆஃப்லைன் தயார்'
                                                          : 'Available Offline',
                                                      style: const TextStyle(
                                                        color: Color(0xFF16A34A),
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          l10n.moduleTitle(module),
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${module.lessons.length} ${isTamil ? 'பாடங்கள்' : 'lessons'} • '
                                          '$completedInMod/${module.lessons.length} ${isTamil ? 'முடிந்தது' : 'completed'}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            if (downloaded) ...[
                                              FilledButton.tonalIcon(
                                                onPressed: () =>
                                                    _openOfflineModule(module),
                                                icon: const Icon(
                                                  Icons.menu_book_rounded,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  isTamil
                                                      ? 'ஆஃப்லைனில் படி'
                                                      : 'Read Offline',
                                                ),
                                              ),
                                              OutlinedButton.icon(
                                                onPressed: () =>
                                                    _removeModule(module),
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  isTamil ? 'நீக்கு' : 'Remove',
                                                ),
                                              ),
                                            ] else
                                              FilledButton.icon(
                                                onPressed: () =>
                                                    _downloadModule(module),
                                                icon: const Icon(
                                                  Icons.download_rounded,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  isTamil
                                                      ? 'பதிவிறக்கு'
                                                      : 'Download',
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
