import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../models/learning_module.dart';
import '../models/personal_note.dart';
import '../services/bookmarks_notes_service.dart';
import '../services/locale_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import 'learning_modules_screen.dart';

/// Unified hub for Bookmarked Licenses, Favorite Lessons, and Personal Study Notes
/// with cross-device Firebase synchronization.
class BookmarksNotesScreen extends StatefulWidget {
  const BookmarksNotesScreen({super.key});

  @override
  State<BookmarksNotesScreen> createState() => _BookmarksNotesScreenState();
}

class _BookmarksNotesScreenState extends State<BookmarksNotesScreen> {
  final TextEditingController _noteSearchController = TextEditingController();
  String _noteSearch = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteSearchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await BookmarksNotesService.instance.loadAll();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _syncAcrossDevices() async {
    final msg = await BookmarksNotesService.instance.syncAcrossDevices();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _openNoteEditor({PersonalNote? existing}) async {
    final isTamil = LocaleService.instance.isTamil;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final bodyController = TextEditingController(text: existing?.body ?? '');
    String selectedTag = existing?.tag ?? 'CC Licenses';
    final formKey = GlobalKey<FormState>();

    const tags = [
      'CC Licenses',
      'Copyright Basics',
      'TASL Attribution',
      'Real-Life Examples',
      'Quiz Notes',
      'General',
    ];

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? (isTamil ? 'புதிய குறிப்பு எழுதுக' : 'New Personal Note')
                : (isTamil ? 'குறிப்பைத் திருத்து' : 'Edit Personal Note'),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: isTamil ? 'தலைப்பு' : 'Note Title',
                      prefixIcon: const Icon(Icons.title_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: tags.contains(selectedTag)
                        ? selectedTag
                        : tags.first,
                    decoration: InputDecoration(
                      labelText: isTamil ? 'தலைப்பு பிரிவு' : 'Topic Tag',
                      prefixIcon: const Icon(Icons.label_outline_rounded),
                    ),
                    items: tags
                        .map(
                          (tag) => DropdownMenuItem<String>(
                            value: tag,
                            child: Text(tag),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedTag = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: bodyController,
                    minLines: 4,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: isTamil ? 'உங்கள் குறிப்புகள்' : 'Your Notes',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Write some note content'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(isTamil ? 'ரத்து' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: Text(isTamil ? 'சேமி' : 'Save Note'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      if (existing == null) {
        await BookmarksNotesService.instance.addNote(
          title: titleController.text,
          body: bodyController.text,
          tag: selectedTag,
        );
      } else {
        await BookmarksNotesService.instance.updateNote(
          existing.copyWith(
            title: titleController.text.trim(),
            body: bodyController.text.trim(),
            tag: selectedTag,
            updatedAt: DateTime.now(),
          ),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isTamil ? 'குறிப்பு சேமிக்கப்பட்டது' : 'Personal note saved',
            ),
          ),
        );
      }
    }

    titleController.dispose();
    bodyController.dispose();
  }

  Future<void> _openLesson(LearningModule module, int lessonIndex) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ModuleLessonScreen(
          module: module,
          initialLessonIndex: lessonIndex,
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bookmarks & Notes')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        BookmarksNotesService.instance,
        LocaleService.instance,
      ]),
      builder: (context, _) {
        final service = BookmarksNotesService.instance;
        final isTamil = LocaleService.instance.isTamil;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                isTamil ? 'புக்மார்க் & குறிப்புகள்' : 'Bookmarks & Notes',
              ),
              actions: [
                IconButton(
                  tooltip: isTamil
                      ? 'சாதனங்களுக்கிடையே ஒத்திசை'
                      : 'Sync across devices',
                  onPressed: service.isSyncing ? null : _syncAcrossDevices,
                  icon: service.isSyncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_sync_outlined),
                ),
                const LanguageSwitcher(),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(
                    icon: const Icon(Icons.bookmarks_outlined),
                    text: isTamil
                        ? 'புக்மார்க் (${service.bookmarks.length})'
                        : 'Bookmarks (${service.bookmarks.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.star_outline_rounded),
                    text: isTamil
                        ? 'பிடித்த பாடங்கள் (${service.favoriteLessonIds.length})'
                        : 'Favorites (${service.favoriteLessonIds.length})',
                  ),
                  Tab(
                    icon: const Icon(Icons.sticky_note_2_outlined),
                    text: isTamil
                        ? 'குறிப்புகள் (${service.notes.length})'
                        : 'Notes (${service.notes.length})',
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openNoteEditor(),
              icon: const Icon(Icons.note_add_outlined),
              label: Text(isTamil ? 'புதிய குறிப்பு' : 'Write Note'),
            ),
            body: TabBarView(
              children: [
                _buildBookmarksTab(context, service, isWide, isTamil),
                _buildFavoritesTab(context, service, isWide, isTamil),
                _buildNotesTab(context, service, isWide, isTamil),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookmarksTab(
    BuildContext context,
    BookmarksNotesService service,
    bool isWide,
    bool isTamil,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bookmarks = service.bookmarks;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: AnimatedFadeSlide(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quick License Bookmark Picker
                LicensiaCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTamil
                            ? 'உரிமங்களை விரைவாக புக்மார்க் செய்க'
                            : 'Quick Bookmark Creative Commons Licenses',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: CcLicenseCatalog.all.map((lic) {
                          final alreadySaved = bookmarks
                              .any((b) => b.id == 'license-${lic.id}');
                          return FilterChip(
                            label: Text(lic.code),
                            selected: alreadySaved,
                            onSelected: (selected) async {
                              if (selected) {
                                await service.bookmarkLicense(lic);
                              } else {
                                await service.removeBookmark('license-${lic.id}');
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  isTamil ? 'சேமிக்கப்பட்ட புக்மார்க்குகள்' : 'Saved Bookmarks',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (bookmarks.isEmpty)
                  LicensiaCard(
                    child: Text(
                      isTamil
                          ? 'புக்மார்க்குகள் இல்லை. மேலே உள்ள உரிமங்களைத் தட்டி சேமிக்கவும்.'
                          : 'No bookmarks yet. Tap any license above or bookmark topics while studying.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                else
                  ...bookmarks.map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LicensiaCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(Icons.bookmark_rounded, color: colors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${b.category} • ${_formatDate(b.savedAt)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove bookmark',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => service.removeBookmark(b.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFavoritesTab(
    BuildContext context,
    BookmarksNotesService service,
    bool isWide,
    bool isTamil,
  ) {
    final theme = Theme.of(context);
    final l10n = LocaleService.instance.l10n;

    final List<(LearningModule, int, ModuleLesson)> allEntries = [
      for (final module in LearningCurriculum.modules)
        for (int i = 0; i < module.lessons.length; i++)
          (module, i, module.lessons[i]),
    ];

    final favorites = allEntries
        .where((e) => service.isLessonFavorite(e.$3.id))
        .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: AnimatedFadeSlide(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isTamil ? 'பிடித்த பாடங்கள்' : 'Your Favorite Lessons',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (favorites.isEmpty)
                  LicensiaCard(
                    child: Text(
                      isTamil
                          ? 'இன்னும் பிடித்த பாடங்கள் இல்லை. கீழே உள்ள நட்சத்திரத்தைத் தட்டி சேமிக்கவும்.'
                          : 'No favorite lessons saved yet. Tap the star beside any lesson below to save it.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                else
                  ...favorites.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LicensiaCard(
                        onTap: () => _openLesson(entry.$1, entry.$2),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.lessonTitle(entry.$3),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${l10n.moduleTitle(entry.$1)} • ${l10n.levelLabel(entry.$1.level)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove from favorites',
                              icon: const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFD97706),
                              ),
                              onPressed: () =>
                                  service.toggleFavoriteLesson(entry.$3.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  isTamil ? 'அனைத்து பாடங்கள் (பிடித்தவை சேர்)' : 'All Lessons (Tap Star to Favorite)',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ...allEntries.map((entry) {
                  final fav = service.isLessonFavorite(entry.$3.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LicensiaCard(
                      onTap: () => _openLesson(entry.$1, entry.$2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: fav ? 'Unfavorite' : 'Save as favorite',
                            icon: Icon(
                              fav
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: fav ? const Color(0xFFD97706) : null,
                            ),
                            onPressed: () =>
                                service.toggleFavoriteLesson(entry.$3.id),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.lessonTitle(entry.$3),
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  l10n.moduleTitle(entry.$1),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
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
    );
  }

  Widget _buildNotesTab(
    BuildContext context,
    BookmarksNotesService service,
    bool isWide,
    bool isTamil,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _noteSearch.trim().toLowerCase();
    final visibleNotes = query.isEmpty
        ? service.notes
        : service.notes
            .where(
              (n) =>
                  n.title.toLowerCase().contains(query) ||
                  n.body.toLowerCase().contains(query) ||
                  n.tag.toLowerCase().contains(query),
            )
            .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 32 : 16,
        20,
        isWide ? 32 : 16,
        96,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: AnimatedFadeSlide(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _noteSearchController,
                  onChanged: (v) => setState(() => _noteSearch = v),
                  decoration: InputDecoration(
                    hintText: isTamil
                        ? 'உங்கள் குறிப்புகளைத் தேடுங்கள்...'
                        : 'Search your personal notes...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _noteSearch.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _noteSearchController.clear();
                              setState(() => _noteSearch = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                if (visibleNotes.isEmpty)
                  LicensiaCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 40,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isTamil
                              ? 'இன்னும் தனிப்பட்ட குறிப்புகள் இல்லை'
                              : 'No personal notes yet',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isTamil
                              ? 'உரிம விதிகள் மற்றும் முக்கிய சட்டக் குறிப்புகளைச் சேமிக்க "புதிய குறிப்பு" பொத்தானை அழுத்தவும்.'
                              : 'Tap "Write Note" below to jot down licensing rules, attribution reminders, or exam notes.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                else
                  ...visibleNotes.map(
                    (note) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LicensiaCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Chip(
                                            label: Text(note.tag),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                          Text(
                                            _formatDate(note.updatedAt),
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.title,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy note',
                                  icon: const Icon(Icons.copy_rounded, size: 20),
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(
                                        text: '${note.title}\n\n${note.body}',
                                      ),
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Note copied to clipboard'),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Edit note',
                                  icon: const Icon(Icons.edit_outlined, size: 20),
                                  onPressed: () =>
                                      _openNoteEditor(existing: note),
                                ),
                                IconButton(
                                  tooltip: 'Delete note',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                  ),
                                  onPressed: () => service.deleteNote(note.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(note.body, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
