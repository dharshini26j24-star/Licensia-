import 'package:material_ui/material_ui.dart';

import '../services/admin_service.dart';
import '../services/analytics_service.dart';
import '../widgets/analytics_charts.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_tile.dart';

/// Separate secure Administrator Dashboard protected by Role-Based Access Control (RBAC).
/// Allows authorized administrators to manage users, lessons, licence info,
/// learning materials, and quiz questions.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _emailController = TextEditingController(
    text: AdminService.defaultAdminEmail,
  );
  final _passcodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _loading = true;
  bool _obscurePasscode = true;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passcodeController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await AdminService.instance.init();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _attemptAdminLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await AdminService.instance.authenticateAdmin(
      email: _emailController.text,
      passcode: _passcodeController.text,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _authError = null);
      _passcodeController.clear();
    } else {
      setState(
        () => _authError =
            'Access denied. Authorized administrator email and passcode required.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: AdminService.instance,
      builder: (context, _) {
        if (!AdminService.instance.isAuthorizedAdmin) {
          return _buildRoleGate(context);
        }
        return _buildAuthorizedConsole(context);
      },
    );
  }

  Widget _buildRoleGate(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('LICENSIA Admin Portal')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AnimatedFadeSlide(
                child: LicensiaCard(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.admin_panel_settings_rounded,
                                color: colors.primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Administrator Access',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  Text(
                                    'Role-Based Access Control (RBAC)',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Restricted to authorized administrators. Sign in with your '
                          'administrator email and access key to manage users, lessons, '
                          'licences, learning materials, and quizzes.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        if (_authError != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colors.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _authError!,
                              style: TextStyle(color: colors.onErrorContainer),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Administrator Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid administrator email'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passcodeController,
                          obscureText: _obscurePasscode,
                          onFieldSubmitted: (_) => _attemptAdminLogin(),
                          decoration: InputDecoration(
                            labelText: 'Admin Access Passcode',
                            prefixIcon: const Icon(Icons.key_outlined),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePasscode
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscurePasscode = !_obscurePasscode,
                              ),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Passcode is required'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: _attemptAdminLogin,
                          icon: const Icon(Icons.lock_open_rounded),
                          label: const Text('Verify Administrator Role'),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Authorized Firebase admins with custom claim `admin: true` are granted access automatically.',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthorizedConsole(BuildContext context) {
    final service = AdminService.instance;
    final isWide = !ResponsiveLayout.isMobile(context);

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.admin_panel_settings_rounded),
              const SizedBox(width: 8),
              const Text('Admin Dashboard'),
              const SizedBox(width: 10),
              if (isWide)
                Chip(
                  label: Text(
                    'RBAC: ${service.currentRole.label}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Seed curated catalog to Firestore',
              onPressed: () async {
                final msg = await service.seedFirestoreCatalog();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
              },
              icon: const Icon(Icons.cloud_upload_outlined),
            ),
            TextButton.icon(
              onPressed: service.lockAdminSession,
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: const Text('Lock'),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.analytics_outlined), text: 'Analytics'),
              Tab(icon: Icon(Icons.people_outline), text: 'Users'),
              Tab(icon: Icon(Icons.school_outlined), text: 'Lessons'),
              Tab(icon: Icon(Icons.public_rounded), text: 'Licences'),
              Tab(icon: Icon(Icons.folder_outlined), text: 'Materials'),
              Tab(icon: Icon(Icons.quiz_outlined), text: 'Quizzes'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Compact KPI Strip
            Padding(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 16,
                14,
                isWide ? 32 : 16,
                6,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SizedBox(
                      width: 185,
                      child: StatTile(
                        title: 'Users',
                        value: '${service.users.length}',
                        icon: Icons.people_outline,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 185,
                      child: StatTile(
                        title: 'Lessons',
                        value: '${service.lessons.length}',
                        icon: Icons.school_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 185,
                      child: StatTile(
                        title: 'Licences',
                        value: '${service.licences.length}',
                        icon: Icons.public_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 185,
                      child: StatTile(
                        title: 'Materials',
                        value: '${service.materials.length}',
                        icon: Icons.folder_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 185,
                      child: StatTile(
                        title: 'Quiz Qs',
                        value: '${service.quizQuestions.length}',
                        icon: Icons.quiz_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildAdminAnalyticsTab(context, service, isWide),
                  _buildUsersTab(context, service, isWide),
                  _buildLessonsTab(context, service, isWide),
                  _buildLicencesTab(context, service, isWide),
                  _buildMaterialsTab(context, service, isWide),
                  _buildQuizzesTab(context, service, isWide),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 0. Platform Admin Analytics Tab
  // ---------------------------------------------------------------------------
  Widget _buildAdminAnalyticsTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    final users = service.users;
    final activeCount = users.where((u) => u.active).length;
    final activeRate =
        users.isEmpty ? 0.0 : (activeCount / users.length) * 100.0;
    final publishedMats = service.materials.where((m) => m.published).length;
    final publishRate = service.materials.isEmpty
        ? 0.0
        : (publishedMats / service.materials.length) * 100.0;
    final avgLessons = users.isEmpty
        ? 0.0
        : users.fold<int>(0, (s, u) => s + u.completedLessons) / users.length;

    final roleMetrics = [
      TopicPerformanceMetric(
        topic: 'Active Accounts',
        percentage: activeRate,
        detail: '$activeCount of ${users.length} users active',
      ),
      TopicPerformanceMetric(
        topic: 'Published Learning Materials',
        percentage: publishRate,
        detail: '$publishedMats of ${service.materials.length} materials live',
      ),
      TopicPerformanceMetric(
        topic: 'Average Curriculum Completion',
        percentage: service.lessons.isEmpty
            ? 0
            : (avgLessons / service.lessons.length) * 100.0,
        detail: '${avgLessons.toStringAsFixed(1)} avg lessons per learner',
      ),
    ];

    final leaderboard = [...users]
      ..sort((a, b) => b.completedLessons.compareTo(a.completedLessons));

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Text('Platform Analytics Overview', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        LicensiaCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Engagement & Content Health',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              TopicBarChart(metrics: roleMetrics),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LicensiaCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top Active Learners', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              ...leaderboard.take(5).map(
                    (u) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(
                          u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                        ),
                      ),
                      title: Text(u.name),
                      subtitle: Text('${u.email} • ${u.role.label}'),
                      trailing: Chip(
                        label: Text('${u.completedLessons} lessons'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Users Tab
  // ---------------------------------------------------------------------------
  Widget _buildUsersTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Manage Users (${service.users.length})',
                style: theme.textTheme.titleLarge),
            FilledButton.icon(
              onPressed: () => _showUserDialog(context),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add User'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...service.users.map(
          (user) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LicensiaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: theme.textTheme.titleMedium),
                        Text(
                          '${user.email} • ${user.completedLessons} lessons done',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(user.role.label),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                  Switch(
                    value: user.active,
                    onChanged: (v) =>
                        service.upsertUser(user.copyWith(active: v)),
                  ),
                  IconButton(
                    tooltip: 'Edit user',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _showUserDialog(context, existing: user),
                  ),
                  if (user.email != AdminService.defaultAdminEmail)
                    IconButton(
                      tooltip: 'Delete user',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => service.deleteUser(user.id),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showUserDialog(
    BuildContext context, {
    AdminUserRecord? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    UserRole role = existing?.role ?? UserRole.learner;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add User' : 'Edit User'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<UserRole>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: UserRole.values
                    .map(
                      (r) => DropdownMenuItem(value: r, child: Text(r.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setS(() => role = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await AdminService.instance.upsertUser(
        existing?.copyWith(
              name: nameCtrl.text.trim(),
              email: emailCtrl.text.trim(),
              role: role,
            ) ??
            AdminUserRecord(
              id: 'u-${DateTime.now().millisecondsSinceEpoch}',
              name: nameCtrl.text.trim(),
              email: emailCtrl.text.trim(),
              role: role,
              active: true,
              completedLessons: 0,
            ),
      );
    }
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  // ---------------------------------------------------------------------------
  // 2. Lessons Tab
  // ---------------------------------------------------------------------------
  Widget _buildLessonsTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Manage Lessons (${service.lessons.length})',
                style: theme.textTheme.titleLarge),
            FilledButton.icon(
              onPressed: () => _showLessonDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Lesson'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...service.lessons.map(
          (lesson) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LicensiaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text(lesson.level),
                              visualDensity: VisualDensity.compact,
                            ),
                            Chip(
                              label: Text('${lesson.durationMinutes} min'),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(lesson.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          lesson.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit lesson',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        _showLessonDialog(context, existing: lesson),
                  ),
                  IconButton(
                    tooltip: 'Delete lesson',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => service.deleteLesson(lesson.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showLessonDialog(
    BuildContext context, {
    AdminLessonItem? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final summaryCtrl = TextEditingController(text: existing?.summary ?? '');
    final minsCtrl = TextEditingController(
      text: (existing?.durationMinutes ?? 5).toString(),
    );
    String level = existing?.level ?? 'Beginner';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Lesson' : 'Edit Lesson'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Lesson Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: level,
                  decoration: const InputDecoration(labelText: 'Level'),
                  items: const ['Beginner', 'Intermediate', 'Advanced']
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => level = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: minsCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Duration (minutes)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: summaryCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Summary'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await AdminService.instance.upsertLesson(
        existing?.copyWith(
              title: titleCtrl.text.trim(),
              level: level,
              durationMinutes: int.tryParse(minsCtrl.text) ?? 5,
              summary: summaryCtrl.text.trim(),
            ) ??
            AdminLessonItem(
              id: 'lesson-${DateTime.now().millisecondsSinceEpoch}',
              title: titleCtrl.text.trim(),
              level: level,
              durationMinutes: int.tryParse(minsCtrl.text) ?? 5,
              summary: summaryCtrl.text.trim(),
            ),
      );
    }
    titleCtrl.dispose();
    summaryCtrl.dispose();
    minsCtrl.dispose();
  }

  // ---------------------------------------------------------------------------
  // 3. Licences Tab
  // ---------------------------------------------------------------------------
  Widget _buildLicencesTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Manage Licences (${service.licences.length})',
                style: theme.textTheme.titleLarge),
            FilledButton.icon(
              onPressed: () => _showLicenceDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Licence'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...service.licences.map(
          (lic) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LicensiaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${lic.code} — ${lic.fullName}',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(lic.summary, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text(
                                lic.commercialUse
                                    ? 'Commercial: Yes'
                                    : 'Commercial: No',
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            Chip(
                              label: Text(
                                lic.derivativesAllowed
                                    ? 'Derivatives: Yes'
                                    : 'Derivatives: No',
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit licence',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        _showLicenceDialog(context, existing: lic),
                  ),
                  IconButton(
                    tooltip: 'Delete licence',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => service.deleteLicence(lic.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showLicenceDialog(
    BuildContext context, {
    AdminLicenceItem? existing,
  }) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final summaryCtrl = TextEditingController(text: existing?.summary ?? '');
    bool commercial = existing?.commercialUse ?? true;
    bool derivatives = existing?.derivativesAllowed ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Licence' : 'Edit Licence'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Code (e.g. CC BY)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: summaryCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Summary'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Commercial Use Allowed'),
                  value: commercial,
                  onChanged: (v) => setS(() => commercial = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Derivatives Allowed'),
                  value: derivatives,
                  onChanged: (v) => setS(() => derivatives = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && codeCtrl.text.trim().isNotEmpty) {
      await AdminService.instance.upsertLicence(
        existing?.copyWith(
              code: codeCtrl.text.trim(),
              fullName: nameCtrl.text.trim(),
              summary: summaryCtrl.text.trim(),
              commercialUse: commercial,
              derivativesAllowed: derivatives,
            ) ??
            AdminLicenceItem(
              id: 'lic-${DateTime.now().millisecondsSinceEpoch}',
              code: codeCtrl.text.trim(),
              fullName: nameCtrl.text.trim(),
              summary: summaryCtrl.text.trim(),
              commercialUse: commercial,
              derivativesAllowed: derivatives,
            ),
      );
    }
    codeCtrl.dispose();
    nameCtrl.dispose();
    summaryCtrl.dispose();
  }

  // ---------------------------------------------------------------------------
  // 4. Learning Materials Tab
  // ---------------------------------------------------------------------------
  Widget _buildMaterialsTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Learning Materials (${service.materials.length})',
                style: theme.textTheme.titleLarge),
            FilledButton.icon(
              onPressed: () => _showMaterialDialog(context),
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: const Text('Add Material'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...service.materials.map(
          (mat) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LicensiaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mat.title, style: theme.textTheme.titleMedium),
                        Text(
                          '${mat.type} • ${mat.language} • ${mat.urlOrPath}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: mat.published,
                    onChanged: (v) =>
                        service.upsertMaterial(mat.copyWith(published: v)),
                  ),
                  IconButton(
                    tooltip: 'Edit material',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        _showMaterialDialog(context, existing: mat),
                  ),
                  IconButton(
                    tooltip: 'Delete material',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => service.deleteMaterial(mat.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showMaterialDialog(
    BuildContext context, {
    LearningMaterialItem? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final pathCtrl = TextEditingController(text: existing?.urlOrPath ?? '');
    String type = existing?.type ?? 'PDF Guide';
    String lang = existing?.language ?? 'English';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(existing == null ? 'Add Material' : 'Edit Material'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Material Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const ['PDF Guide', 'Infographic', 'Slide Deck', 'Video']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => type = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: lang,
                  decoration: const InputDecoration(labelText: 'Language'),
                  items: const ['English', 'Tamil', 'English & Tamil']
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => lang = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pathCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Storage Path / URL'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await AdminService.instance.upsertMaterial(
        existing?.copyWith(
              title: titleCtrl.text.trim(),
              type: type,
              language: lang,
              urlOrPath: pathCtrl.text.trim(),
            ) ??
            LearningMaterialItem(
              id: 'mat-${DateTime.now().millisecondsSinceEpoch}',
              title: titleCtrl.text.trim(),
              type: type,
              language: lang,
              urlOrPath: pathCtrl.text.trim(),
              published: true,
            ),
      );
    }
    titleCtrl.dispose();
    pathCtrl.dispose();
  }

  // ---------------------------------------------------------------------------
  // 5. Quiz Questions Tab
  // ---------------------------------------------------------------------------
  Widget _buildQuizzesTab(
    BuildContext context,
    AdminService service,
    bool isWide,
  ) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Quiz Questions (${service.quizQuestions.length})',
                style: theme.textTheme.titleLarge),
            FilledButton.icon(
              onPressed: () => _showQuizQuestionDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Question'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...service.quizQuestions.map(
          (q) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LicensiaCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text(q.typeLabel),
                              visualDensity: VisualDensity.compact,
                            ),
                            Text(
                              q.packTitle,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(q.prompt, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Answer: ${q.correctAnswer}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF16A34A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit question',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        _showQuizQuestionDialog(context, existing: q),
                  ),
                  IconButton(
                    tooltip: 'Delete question',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => service.deleteQuizQuestion(q.id),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showQuizQuestionDialog(
    BuildContext context, {
    AdminQuizQuestionItem? existing,
  }) async {
    final promptCtrl = TextEditingController(text: existing?.prompt ?? '');
    final answerCtrl =
        TextEditingController(text: existing?.correctAnswer ?? '');
    final explanationCtrl =
        TextEditingController(text: existing?.explanation ?? '');
    String typeLabel = existing?.typeLabel ?? 'Multiple Choice';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title:
              Text(existing == null ? 'Add Quiz Question' : 'Edit Question'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: typeLabel,
                  decoration: const InputDecoration(labelText: 'Question Type'),
                  items: const [
                    'Multiple Choice',
                    'True / False',
                    'Scenario-Based',
                  ]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => typeLabel = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: promptCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Question Prompt'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: answerCtrl,
                  decoration: const InputDecoration(labelText: 'Correct Answer'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: explanationCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Explanation'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && promptCtrl.text.trim().isNotEmpty) {
      await AdminService.instance.upsertQuizQuestion(
        existing?.copyWith(
              typeLabel: typeLabel,
              prompt: promptCtrl.text.trim(),
              correctAnswer: answerCtrl.text.trim(),
              explanation: explanationCtrl.text.trim(),
            ) ??
            AdminQuizQuestionItem(
              id: 'q-${DateTime.now().millisecondsSinceEpoch}',
              packTitle: 'Admin Custom Bank',
              typeLabel: typeLabel,
              prompt: promptCtrl.text.trim(),
              correctAnswer: answerCtrl.text.trim(),
              explanation: explanationCtrl.text.trim(),
            ),
      );
    }
    promptCtrl.dispose();
    answerCtrl.dispose();
    explanationCtrl.dispose();
  }
}
