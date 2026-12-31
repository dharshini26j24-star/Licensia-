import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Catalog screen presenting all six official Creative Commons 4.0 licenses.
class CcLicensesScreen extends StatelessWidget {
  const CcLicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Six Creative Commons Licenses'),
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
                          const Text(
                            'COMPLETE CC 4.0 GUIDE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Explore All 6 Creative Commons Licenses',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Select any license to study its permissions, restrictions, '
                            'attribution requirements, and real-world examples.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.licenseComparison),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colors.primary,
                            ),
                            icon: const Icon(Icons.table_chart_outlined),
                            label: const Text('Compare All 6 Licenses'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 900
                            ? 3
                            : constraints.maxWidth >= 600
                                ? 2
                                : 1;
                        final width =
                            (constraints.maxWidth - (columns - 1) * 12) / columns;

                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: CcLicenseCatalog.all.asMap().entries.map((entry) {
                            final index = entry.key;
                            final license = entry.value;
                            return SizedBox(
                              width: width,
                              child: LicensiaCard(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => CcLicenseDetailScreen(
                                        initialIndex: index,
                                      ),
                                    ),
                                  );
                                },
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: license.color,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            license.code,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: license.color,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      license.fullName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      license.tagline,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        _PermissionDot(
                                          label: 'Commercial',
                                          allowed: license.commercialUse,
                                        ),
                                        _PermissionDot(
                                          label: 'Remix',
                                          allowed: license.derivativesAllowed,
                                        ),
                                        if (license.shareAlikeRequired)
                                          const _PermissionDot(
                                            label: 'ShareAlike',
                                            allowed: true,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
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
  }
}

/// Detailed learning page for each of the six Creative Commons licenses.
class CcLicenseDetailScreen extends StatefulWidget {
  const CcLicenseDetailScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<CcLicenseDetailScreen> createState() => _CcLicenseDetailScreenState();
}

class _CcLicenseDetailScreenState extends State<CcLicenseDetailScreen> {
  late int _index;
  final Set<String> _bookmarked = <String>{};

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, CcLicenseCatalog.all.length - 1);
  }

  Future<void> _copyAttribution(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Attribution example copied to clipboard')),
    );
  }

  Future<void> _bookmarkLicense(CcLicenseDetail license) async {
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: 'license-${license.id}',
        title: '${license.code} — ${license.fullName}',
        category: 'CC Licenses',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _bookmarked.add(license.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved ${license.code} to bookmarks')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = !ResponsiveLayout.isMobile(context);
    final license = CcLicenseCatalog.all[_index];
    final isBookmarked = _bookmarked.contains(license.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(license.code),
        actions: [
          IconButton(
            tooltip: 'Bookmark license',
            onPressed: () => _bookmarkLicense(license),
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_added_rounded
                  : Icons.bookmark_add_outlined,
            ),
          ),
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
              constraints: const BoxConstraints(maxWidth: 960),
              child: AnimatedFadeSlide(
                key: ValueKey(license.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Switcher chips for all 6 licenses
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(CcLicenseCatalog.all.length, (i) {
                        final item = CcLicenseCatalog.all[i];
                        return ChoiceChip(
                          label: Text(item.code),
                          selected: i == _index,
                          onSelected: (_) => setState(() => _index = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),

                    // Hero Header
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: license.color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: license.elements
                                .map(
                                  (e) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      e,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            license.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            license.fullName,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            license.summary,
                            style: const TextStyle(
                              color: Colors.white,
                              height: 1.45,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Permissions & Restrictions
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final permissionsCard = _BulletCard(
                          title: 'Permissions (What You Can Do)',
                          icon: Icons.check_circle_outline_rounded,
                          accent: const Color(0xFF16A34A),
                          items: license.permissions,
                        );
                        final restrictionsCard = _BulletCard(
                          title: 'Restrictions (Rules to Follow)',
                          icon: Icons.rule_rounded,
                          accent: const Color(0xFFD97706),
                          items: license.restrictions,
                        );

                        if (constraints.maxWidth >= 700) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: permissionsCard),
                              const SizedBox(width: 14),
                              Expanded(child: restrictionsCard),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            permissionsCard,
                            const SizedBox(height: 14),
                            restrictionsCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Attribution Requirement
                    LicensiaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.format_quote_rounded, color: license.color),
                              const SizedBox(width: 8),
                              Text(
                                'Attribution Requirement',
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            license.attributionRequirement,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: license.color.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: license.color.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sample Attribution',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: license.color,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  license.attributionExample,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _copyAttribution(license.attributionExample),
                                  icon: const Icon(Icons.copy_rounded, size: 18),
                                  label: const Text('Copy Example'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Best For & Avoid When
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final bestCard = _BulletCard(
                          title: 'Best For',
                          icon: Icons.thumb_up_outlined,
                          accent: license.color,
                          items: license.bestFor,
                        );
                        final avoidCard = _BulletCard(
                          title: 'Avoid When',
                          icon: Icons.warning_amber_rounded,
                          accent: const Color(0xFFDC2626),
                          items: license.avoidWhen,
                        );

                        if (constraints.maxWidth >= 700) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: bestCard),
                              const SizedBox(width: 14),
                              Expanded(child: avoidCard),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            bestCard,
                            const SizedBox(height: 14),
                            avoidCard,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Previous / Next navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _index > 0
                              ? () => setState(() => _index--)
                              : null,
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: const Text('Previous'),
                        ),
                        FilledButton.icon(
                          onPressed: _index < CcLicenseCatalog.all.length - 1
                              ? () => setState(() => _index++)
                              : null,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next License'),
                        ),
                      ],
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
}

class _BulletCard extends StatelessWidget {
  const _BulletCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LicensiaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 7, color: accent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDot extends StatelessWidget {
  const _PermissionDot({required this.label, required this.allowed});

  final String label;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    final color = allowed ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            allowed ? Icons.check_rounded : Icons.close_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
