import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/locale_service.dart';
import '../services/profile_service.dart';
import '../utils/input_validators.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// User Profile screen displaying name, email, profile picture, preferred language,
/// learning progress, quiz history, bookmarks, and editable account settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<IconData> _avatarIcons = [
    Icons.person_rounded,
    Icons.school_rounded,
    Icons.gavel_rounded,
    Icons.verified_user_rounded,
    Icons.workspace_premium_rounded,
  ];

  static const List<Color> _avatarColors = [
    Color(0xFF1565C0),
    Color(0xFF1E88E5),
    Color(0xFF0284C7),
    Color(0xFF0D9488),
    Color(0xFF4F46E5),
  ];

  UserProfile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await ProfileService.instance.loadProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Widget _buildAvatar(UserProfile profile, {double radius = 34}) {
    final idx = profile.avatarIndex.clamp(0, _avatarIcons.length - 1);
    final url = profile.photoUrl.trim();
    if (url.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _avatarColors[idx],
        backgroundImage: NetworkImage(url),
        onBackgroundImageError: (_, _) {},
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _avatarColors[idx],
      child: Icon(
        _avatarIcons[idx],
        color: Colors.white,
        size: radius * 0.95,
      ),
    );
  }

  Future<void> _openEditDialog(UserProfile profile) async {
    final nameController = TextEditingController(text: profile.name);
    final emailController = TextEditingController(text: profile.email);
    final photoController = TextEditingController(text: profile.photoUrl);
    String selectedLanguage = profile.preferredLanguage;
    int selectedAvatar = profile.avatarIndex.clamp(0, _avatarIcons.length - 1);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Account Settings'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Profile Avatar',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: List.generate(_avatarIcons.length, (i) {
                      final isSelected = selectedAvatar == i;
                      return InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => setDialogState(() => selectedAvatar = i),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(ctx).colorScheme.primary
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: _avatarColors[i],
                            child: Icon(_avatarIcons[i], color: Colors.white),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: AuthService.validateEmail,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: photoController,
                    decoration: const InputDecoration(
                      labelText: 'Profile Picture URL (optional)',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                    validator: InputValidators.validateOptionalUrl,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: ProfileService.supportedLanguages
                            .contains(selectedLanguage)
                        ? selectedLanguage
                        : ProfileService.supportedLanguages.first,
                    decoration: const InputDecoration(
                      labelText: 'Preferred Language',
                      prefixIcon: Icon(Icons.language_outlined),
                    ),
                    items: ProfileService.supportedLanguages
                        .map(
                          (lang) => DropdownMenuItem<String>(
                            value: lang,
                            child: Text(lang),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedLanguage = value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final updated = await ProfileService.instance.updateSettings(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        photoUrl: photoController.text.trim(),
        avatarIndex: selectedAvatar,
        preferredLanguage: selectedLanguage,
      );
      await LocaleService.instance
          .setLanguageByName(selectedLanguage, syncProfile: false);
      if (mounted) {
        setState(() => _profile = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              LocaleService.instance.l10n.t('profile_updated_notice'),
            ),
          ),
        );
      }
    }

    nameController.dispose();
    emailController.dispose();
    photoController.dispose();
  }

  Future<void> _removeBookmark(String id) async {
    final updated = await ProfileService.instance.removeBookmark(id);
    if (!mounted) return;
    setState(() => _profile = updated);
  }

  Future<void> _toggleNotifications(bool value) async {
    final updated = await ProfileService.instance.updateSettings(
      notificationsEnabled: value,
    );
    if (!mounted) return;
    setState(() => _profile = updated);
  }

  Future<void> _changeLanguage(String value) async {
    final updated = await ProfileService.instance.updateSettings(
      preferredLanguage: value,
    );
    await LocaleService.instance.setLanguageByName(value, syncProfile: false);
    if (!mounted) return;
    setState(() => _profile = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(LocaleService.instance.l10n.languageSwitchedNotice()),
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await AuthService.instance.signOut();
    } catch (_) {
      // Ignore if Firebase is not initialized in local/guest mode.
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading || _profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final profile = _profile!;
    final progressPercent = (profile.learningProgress * 100).round();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: AnimatedFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Header
                    LicensiaCard(
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 16,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAvatar(profile),
                              const SizedBox(width: 16),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profile.name,
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      profile.email,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Chip(
                                      avatar: Icon(
                                        Icons.language_rounded,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                      label: Text(profile.preferredLanguage),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: () => _openEditDialog(profile),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit Profile'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // KPI Row
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final tiles = [
                          StatTile(
                            title: 'Avg Quiz Score',
                            value: '${profile.averageQuizScore}%',
                            subtitle: '${profile.quizHistory.length} quizzes taken',
                            icon: Icons.quiz_outlined,
                          ),
                          StatTile(
                            title: 'Learning Streak',
                            value: '${profile.streakDays} days',
                            subtitle: 'Keep it going',
                            icon: Icons.local_fire_department_outlined,
                          ),
                          StatTile(
                            title: 'Bookmarks',
                            value: '${profile.bookmarks.length}',
                            subtitle: 'Saved guides',
                            icon: Icons.bookmark_outline_rounded,
                          ),
                        ];

                        if (constraints.maxWidth >= 700) {
                          return Row(
                            children: tiles
                                .map(
                                  (tile) => Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: tile,
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        }

                        return Column(
                          children: tiles
                              .map(
                                (tile) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: tile,
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Learning Progress
                    LicensiaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Learning Progress',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              Text(
                                '$progressPercent%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: profile.learningProgress,
                              minHeight: 10,
                              backgroundColor: colors.primaryContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${profile.completedModules} of ${profile.totalModules} legal awareness modules completed',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quiz History & Bookmarks
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final quizCard = _buildQuizHistoryCard(profile, theme);
                        final bookmarksCard = _buildBookmarksCard(profile, theme);

                        if (constraints.maxWidth >= 760) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: quizCard),
                              const SizedBox(width: 16),
                              Expanded(child: bookmarksCard),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            quizCard,
                            const SizedBox(height: 16),
                            bookmarksCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Editable Account Settings
                    LicensiaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Account Settings',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.language_outlined),
                            title: const Text('Preferred Language'),
                            trailing: DropdownButton<String>(
                              value: ProfileService.supportedLanguages
                                      .contains(profile.preferredLanguage)
                                  ? profile.preferredLanguage
                                  : ProfileService.supportedLanguages.first,
                              underline: const SizedBox.shrink(),
                              items: ProfileService.supportedLanguages
                                  .map(
                                    (lang) => DropdownMenuItem<String>(
                                      value: lang,
                                      child: Text(lang),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) _changeLanguage(value);
                              },
                            ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: const Icon(Icons.notifications_outlined),
                            title: const Text('Learning & Renewal Reminders'),
                            subtitle: const Text(
                              'Receive updates on compliance deadlines and quizzes',
                            ),
                            value: profile.notificationsEnabled,
                            onChanged: _toggleNotifications,
                          ),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _openEditDialog(profile),
                                icon: const Icon(Icons.manage_accounts_outlined),
                                label: const Text('Manage Profile Details'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.notifications),
                                icon: const Icon(Icons.notifications_outlined),
                                label: const Text('Notification Settings'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.admin),
                                icon: const Icon(
                                  Icons.admin_panel_settings_outlined,
                                ),
                                label: const Text('Admin Portal'),
                              ),
                              TextButton.icon(
                                onPressed: _signOut,
                                icon: Icon(Icons.logout_rounded, color: colors.error),
                                label: Text(
                                  'Sign Out',
                                  style: TextStyle(color: colors.error),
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizHistoryCard(UserProfile profile, ThemeData theme) {
    final colors = theme.colorScheme;

    return LicensiaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_edu_rounded, color: colors.primary),
              const SizedBox(width: 8),
              Text('Quiz History', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          if (profile.quizHistory.isEmpty)
            Text(
              'No quiz attempts yet. Complete a quiz to see your history here.',
              style: theme.textTheme.bodyMedium,
            )
          else
            ...profile.quizHistory.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Score: ${entry.score}/${entry.totalQuestions} • ${_formatDate(entry.completedAt)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(
                          '${entry.percentage.round()}% ${entry.passed ? 'Pass' : 'Review'}',
                        ),
                        backgroundColor: entry.passed
                            ? colors.primaryContainer
                            : colors.errorContainer,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBookmarksCard(UserProfile profile, ThemeData theme) {
    final colors = theme.colorScheme;

    return LicensiaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmarks_outlined, color: colors.primary),
                  const SizedBox(width: 8),
                  Text('Bookmarks', style: theme.textTheme.titleMedium),
                ],
              ),
              TextButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.bookmarksNotes),
                icon: const Icon(Icons.sticky_note_2_outlined, size: 18),
                label: const Text('Notes & Favorites'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (profile.bookmarks.isEmpty)
            Text(
              'No bookmarks saved yet. Save legal guides to access them quickly.',
              style: theme.textTheme.bodyMedium,
            )
          else
            ...profile.bookmarks.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bookmark_rounded, color: colors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${item.category} • Saved ${_formatDate(item.savedAt)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove bookmark',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _removeBookmark(item.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
