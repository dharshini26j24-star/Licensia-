import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/real_life_example.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Interactive screen showcasing practical real-life licensing and attribution
/// examples across Photographs, Videos, Music, Educational Resources,
/// Research Papers, Social Media, and Digital Artwork.
class RealLifeExamplesScreen extends StatefulWidget {
  const RealLifeExamplesScreen({super.key});

  @override
  State<RealLifeExamplesScreen> createState() => _RealLifeExamplesScreenState();
}

class _RealLifeExamplesScreenState extends State<RealLifeExamplesScreen> {
  String _selectedCategory = 'All';
  final Set<String> _bookmarkedIds = <String>{};

  List<RealLifeExample> get _visibleExamples {
    if (_selectedCategory == 'All') return RealLifeExamplesCatalog.all;
    return RealLifeExamplesCatalog.all
        .where((e) => e.category == _selectedCategory)
        .toList();
  }

  Future<void> _copyAttribution(RealLifeExample example) async {
    await Clipboard.setData(ClipboardData(text: example.correctAttribution));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied attribution for "${example.taslTitle}"'),
      ),
    );
  }

  Future<void> _bookmarkExample(RealLifeExample example) async {
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: example.id,
        title: '${example.category}: ${example.title}',
        category: 'Real-Life Examples',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _bookmarkedIds.add(example.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${example.title}" to bookmarks')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final examples = _visibleExamples;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-Life Licensing Examples'),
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
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRACTICAL CASE STUDIES',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Licensing & Correct Attribution in Practice',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Learn how to apply Creative Commons licenses and TASL '
                            'attribution across photos, videos, music, education, '
                            'research, social media, and digital art.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // TASL Quick Reference Strip
                    LicensiaCard(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_outlined, color: colors.primary),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'TASL Attribution Formula:',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const Chip(label: Text('T — Title')),
                          const Chip(label: Text('A — Author')),
                          const Chip(label: Text('S — Source')),
                          const Chip(label: Text('L — License')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category Filter Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RealLifeExamplesCatalog.categories.map((cat) {
                        return ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // Examples List
                    ...examples.map(
                      (example) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ExampleCard(
                          example: example,
                          isBookmarked: _bookmarkedIds.contains(example.id),
                          onCopy: () => _copyAttribution(example),
                          onBookmark: () => _bookmarkExample(example),
                        ),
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
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.example,
    required this.isBookmarked,
    required this.onCopy,
    required this.onBookmark,
  });

  final RealLifeExample example;
  final bool isBookmarked;
  final VoidCallback onCopy;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LicensiaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: example.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(example.icon, color: example.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          example.category.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: example.accent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: example.accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            example.licenseCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(example.title, style: theme.textTheme.titleLarge),
                  ],
                ),
              ),
              IconButton(
                tooltip: isBookmarked ? 'Bookmarked' : 'Save bookmark',
                onPressed: onBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  color: example.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Scenario
          Text(example.scenario, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 14),

          // License Requirements
          Text(
            'License Requirements',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...example.requirements.map(
            (req) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: example.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(req, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Correct vs Incorrect Attribution
          LayoutBuilder(
            builder: (context, constraints) {
              final goodBox = _AttributionBox(
                title: 'Correct Attribution (TASL)',
                text: example.correctAttribution,
                color: const Color(0xFF16A34A),
                icon: Icons.check_circle_rounded,
                action: OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Attribution'),
                ),
              );

              final badBox = _AttributionBox(
                title: 'Avoid This Mistake',
                text:
                    '"${example.incorrectAttribution}"\n\nWhy: ${example.commonMistake}',
                color: const Color(0xFFDC2626),
                icon: Icons.cancel_rounded,
              );

              if (constraints.maxWidth >= 700) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: goodBox),
                    const SizedBox(width: 12),
                    Expanded(child: badBox),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  goodBox,
                  const SizedBox(height: 10),
                  badBox,
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // TASL Breakdown chips
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _TaslPill(label: 'Title', value: example.taslTitle),
              _TaslPill(label: 'Author', value: example.taslAuthor),
              _TaslPill(label: 'Source', value: example.taslSource),
              _TaslPill(label: 'License', value: example.taslLicense),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttributionBox extends StatelessWidget {
  const _AttributionBox({
    required this.title,
    required this.text,
    required this.color,
    required this.icon,
    this.action,
  });

  final String title;
  final String text;
  final Color color;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: theme.textTheme.bodyMedium),
          if (action != null) ...[
            const SizedBox(height: 10),
            action!,
          ],
        ],
      ),
    );
  }
}

class _TaslPill extends StatelessWidget {
  const _TaslPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
