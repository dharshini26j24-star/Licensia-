import 'package:material_ui/material_ui.dart';

import '../models/notification_models.dart';
import '../services/locale_service.dart';
import '../services/notification_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Notifications Centre & Settings screen supporting daily learning tips,
/// lesson reminders, unfinished learning alerts, and quiz notifications.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory? _selectedFilter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await NotificationService.instance.init();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _pickReminderTime(NotificationSettings current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.reminderHour,
        minute: current.reminderMinute,
      ),
    );
    if (picked == null) return;
    await NotificationService.instance.updateSettings(
      current.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
    if (!mounted) return;
    final isTamil = LocaleService.instance.isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil
              ? 'நினைவூட்டல் நேரம் ${NotificationService.instance.settings.formattedTime} என அமைக்கப்பட்டது'
              : 'Daily reminder time set to ${NotificationService.instance.settings.formattedTime}',
        ),
      ),
    );
  }

  Future<void> _openNotification(AppNotification item) async {
    await NotificationService.instance.markAsRead(item.id);
    if (!mounted) return;
    await Navigator.of(context).pushNamed(item.targetRoute);
    await NotificationService.instance.refreshNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        NotificationService.instance,
        LocaleService.instance,
      ]),
      builder: (context, _) {
        final service = NotificationService.instance;
        final settings = service.settings;
        final isTamil = LocaleService.instance.isTamil;

        final allNotifs = service.notifications;
        final visibleNotifs = _selectedFilter == null
            ? allNotifs
            : allNotifs.where((n) => n.category == _selectedFilter).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isTamil ? 'அறிவிப்புகள் & அமைப்புகள்' : 'Notifications & Reminders',
            ),
            actions: [
              if (service.unreadCount > 0)
                IconButton(
                  tooltip: isTamil ? 'அனைத்தையும் படித்ததாகக் குறி' : 'Mark all read',
                  onPressed: service.markAllRead,
                  icon: const Icon(Icons.done_all_rounded),
                ),
              const LanguageSwitcher(),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 16,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero Banner
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [colors.primary, colors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTamil
                                    ? 'கற்றல் நினைவூட்டல் மையம்'
                                    : 'SMART LEARNING REMINDERS',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isTamil
                                    ? 'தினசரி குறிப்புகள் & தேர்வு அறிவிப்புகள்'
                                    : 'Stay Consistent With Custom Reminders',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isTamil
                                    ? 'தினசரி சட்டக் குறிப்புகள், பாட நினைவூட்டல்கள், முடியாத பாடங்கள் மற்றும் வினாடி வினா அறிவிப்புகளை உங்கள் விருப்பப்படி கட்டுப்படுத்துங்கள்.'
                                    : 'Manage daily legal tips, scheduled lesson reminders, unfinished learning nudges, and quiz alerts on your own schedule.',
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Responsive Two-Column Layout on Desktop, Stacked on Mobile
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final inboxSection = _buildInboxSection(
                              context,
                              theme,
                              colors,
                              service,
                              visibleNotifs,
                              isTamil,
                            );
                            final settingsSection = _buildSettingsSection(
                              context,
                              theme,
                              colors,
                              service,
                              settings,
                              isTamil,
                            );

                            if (constraints.maxWidth >= 840) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 6, child: inboxSection),
                                  const SizedBox(width: 18),
                                  Expanded(flex: 5, child: settingsSection),
                                ],
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                inboxSection,
                                const SizedBox(height: 20),
                                settingsSection,
                              ],
                            );
                          },
                        ),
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

  Widget _buildInboxSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    NotificationService service,
    List<AppNotification> items,
    bool isTamil,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                isTamil
                    ? 'உங்கள் அறிவிப்புகள் (${service.unreadCount})'
                    : 'Notifications Inbox (${service.unreadCount} unread)',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton.icon(
              onPressed: service.restoreAll,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(isTamil ? 'புதுப்பி' : 'Refresh'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(isTamil ? 'அனைத்தும்' : 'All'),
              selected: _selectedFilter == null,
              onSelected: (_) => setState(() => _selectedFilter = null),
            ),
            ...NotificationCategory.values.map(
              (cat) => ChoiceChip(
                avatar: Icon(cat.icon, size: 16, color: cat.color),
                label: Text(cat.label(isTamil: isTamil)),
                selected: _selectedFilter == cat,
                onSelected: (_) => setState(() => _selectedFilter = cat),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!service.settings.masterEnabled)
          LicensiaCard(
            child: Row(
              children: [
                Icon(Icons.notifications_off_outlined, color: colors.outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isTamil
                        ? 'அறிவிப்புகள் நிறுத்தப்பட்டுள்ளன. அவற்றைப் பெற அமைப்புகளில் இயக்கவும்.'
                        : 'Notifications are paused. Enable them in Notification Settings to receive tips and reminders.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else if (items.isEmpty)
          LicensiaCard(
            child: Text(
              isTamil
                  ? 'தற்போது புதிய அறிவிப்புகள் எதுவும் இல்லை.'
                  : 'You are all caught up! No notifications in this filter.',
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          ...items.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LicensiaCard(
                onTap: () => _openNotification(n),
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: n.category.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        n.category.icon,
                        color: n.category.color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  n.category
                                      .label(isTamil: isTamil)
                                      .toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: n.category.color,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (!n.isRead) ...[
                                const SizedBox(width: 8),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight:
                                  n.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(n.body, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Dismiss',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => service.dismiss(n.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSettingsSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    NotificationService service,
    NotificationSettings settings,
    bool isTamil,
  ) {
    return LicensiaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune_rounded, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isTamil ? 'அறிவிப்பு அமைப்புகள்' : 'Notification Settings',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(
              isTamil ? 'அனைத்து அறிவிப்புகளையும் இயக்கு' : 'Enable Notifications',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            value: settings.masterEnabled,
            onChanged: (v) =>
                service.updateSettings(settings.copyWith(masterEnabled: v)),
          ),
          const Divider(height: 1),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              isTamil ? 'தினசரி சட்டக் குறிப்புகள்' : 'Daily Learning Tips',
            ),
            subtitle: Text(
              isTamil
                  ? 'ஒவ்வொரு நாளும் ஒரு எளிய உரிம விழிப்புணர்வு குறிப்பு.'
                  : 'One bite-sized legal awareness tip every day.',
            ),
            value: settings.dailyTipsEnabled,
            onChanged: settings.masterEnabled
                ? (v) => service.updateSettings(
                      settings.copyWith(dailyTipsEnabled: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(isTamil ? 'பாட நினைவூட்டல்கள்' : 'Lesson Reminders'),
            subtitle: Text(
              isTamil
                  ? 'தேர்ந்தெடுத்த நேரத்தில் அடுத்த பாடத்தை நினைவூட்டும்.'
                  : 'Scheduled reminder for your next curriculum lesson.',
            ),
            value: settings.lessonRemindersEnabled,
            onChanged: settings.masterEnabled
                ? (v) => service.updateSettings(
                      settings.copyWith(lessonRemindersEnabled: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              isTamil ? 'முடியாத பாட நினைவூட்டல்' : 'Unfinished Learning Reminders',
            ),
            subtitle: Text(
              isTamil
                  ? 'நிறைவு செய்யாத பாடங்களைத் தொடர நினைவூட்டும்.'
                  : 'Gentle nudges when modules remain incomplete.',
            ),
            value: settings.unfinishedLearningEnabled,
            onChanged: settings.masterEnabled
                ? (v) => service.updateSettings(
                      settings.copyWith(unfinishedLearningEnabled: v),
                    )
                : null,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              isTamil ? 'வினாடி வினா அறிவிப்புகள்' : 'Quiz & Assessment Alerts',
            ),
            subtitle: Text(
              isTamil
                  ? 'புதிய வினாடி வினா மற்றும் பின்-தேர்வு நினைவூட்டல்கள்.'
                  : 'Reminders to test knowledge and complete your Post-Test.',
            ),
            value: settings.quizNotificationsEnabled,
            onChanged: settings.masterEnabled
                ? (v) => service.updateSettings(
                      settings.copyWith(quizNotificationsEnabled: v),
                    )
                : null,
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_outlined),
            title: Text(isTamil ? 'நினைவூட்டல் நேரம்' : 'Daily Reminder Time'),
            subtitle: Text(settings.formattedTime),
            trailing: OutlinedButton(
              onPressed: settings.masterEnabled
                  ? () => _pickReminderTime(settings)
                  : null,
              child: Text(isTamil ? 'மாற்று' : 'Change'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: settings.masterEnabled
                  ? () {
                      service.sendPreviewNotification(
                        NotificationCategory.dailyTip,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isTamil
                                ? 'சோதனை அறிவிப்பு அனுப்பப்பட்டது!'
                                : 'Test notification delivered to your inbox!',
                          ),
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.send_outlined, size: 18),
              label: Text(
                isTamil ? 'சோதனை அறிவிப்பு அனுப்பு' : 'Send Test Notification',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
