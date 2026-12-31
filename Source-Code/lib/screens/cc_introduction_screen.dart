import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Topic data for the Creative Commons Introduction module.
class _IntroSection {
  const _IntroSection({
    required this.id,
    required this.title,
    required this.badge,
    required this.summary,
    required this.keyPoints,
    required this.exampleTitle,
    required this.exampleBody,
    required this.icon,
    required this.accent,
    required this.illustration,
  });

  final String id;
  final String title;
  final String badge;
  final String summary;
  final List<String> keyPoints;
  final String exampleTitle;
  final String exampleBody;
  final IconData icon;
  final Color accent;
  final _IllustrationType illustration;
}

enum _IllustrationType {
  copyright,
  creativeCommons,
  ownership,
  permissions,
  restrictions,
  licensing,
  publicDomain,
}

/// Interactive, illustrated introduction explaining Copyright, Creative Commons,
/// Ownership, Permissions, Restrictions, Licensing, and Public Domain in simple language.
class CreativeCommonsIntroScreen extends StatefulWidget {
  const CreativeCommonsIntroScreen({super.key});

  @override
  State<CreativeCommonsIntroScreen> createState() =>
      _CreativeCommonsIntroScreenState();
}

class _CreativeCommonsIntroScreenState
    extends State<CreativeCommonsIntroScreen> {
  static const List<_IntroSection> _sections = [
    _IntroSection(
      id: 'copyright',
      title: 'Copyright',
      badge: 'Automatic Protection',
      summary:
          'Copyright is a legal shield that protects original creations—like photos, '
          'songs, stories, videos, and code—the moment they are created.',
      keyPoints: [
        'Happens automatically—no registration or © symbol needed in most countries.',
        'Default rule: "All Rights Reserved." Others must ask permission before copying or sharing.',
        'Protects the expression of an idea, not the raw idea itself.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'You take a sunset photo with your phone. Immediately, you own the copyright. '
          'A blog cannot republish it in an article without your permission.',
      icon: Icons.copyright_rounded,
      accent: Color(0xFF1565C0),
      illustration: _IllustrationType.copyright,
    ),
    _IntroSection(
      id: 'creative-commons',
      title: 'Creative Commons (CC)',
      badge: 'Flexible Sharing',
      summary:
          'Creative Commons is a free set of licenses that lets creators move from '
          '"All Rights Reserved" to "Some Rights Reserved" so others can reuse work legally.',
      keyPoints: [
        'Works on top of copyright—creators do not lose ownership.',
        'Clear symbols (BY, SA, NC, ND) make rules easy to read at a glance.',
        'Used globally by Wikipedia, educators, photographers, and open-access journals.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'A teacher publishes a biology slide deck under CC BY. Students and other schools '
          'can reuse, translate, and improve it as long as they credit the teacher.',
      icon: Icons.public_rounded,
      accent: Color(0xFF0284C7),
      illustration: _IllustrationType.creativeCommons,
    ),
    _IntroSection(
      id: 'ownership',
      title: 'Ownership',
      badge: 'Who Holds the Rights?',
      summary:
          'Ownership tells you who legally controls a creative work. Usually it is the '
          'person who made it, though employment contracts can transfer ownership.',
      keyPoints: [
        'Independent creators normally own what they make from day one.',
        'Under "work for hire," an employer may own work created as part of a job.',
        'Always verify ownership before buying, remixing, or publishing a work.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'A freelancer designs a logo for a café. Unless the contract transfers copyright '
          'to the café, the designer may still retain underlying rights.',
      icon: Icons.badge_outlined,
      accent: Color(0xFF0D9488),
      illustration: _IllustrationType.ownership,
    ),
    _IntroSection(
      id: 'permissions',
      title: 'Permissions',
      badge: 'What You Are Allowed to Do',
      summary:
          'Permissions are the green lights given by a creator or license—telling you '
          'how you may legally share, adapt, or build on a work.',
      keyPoints: [
        'Copy & Share: Distribute the work in classrooms, blogs, or apps.',
        'Adapt & Remix: Translate, crop, edit, or combine it with new material.',
        'Commercial Use: Use it in a paid product, ad, or business project (when allowed).',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'A musician uploads a track under CC BY 4.0. A YouTuber can legally use it as '
          'background music in a monetized video by putting the credit line in the description.',
      icon: Icons.check_circle_outline_rounded,
      accent: Color(0xFF16A34A),
      illustration: _IllustrationType.permissions,
    ),
    _IntroSection(
      id: 'restrictions',
      title: 'Restrictions',
      badge: 'Rules You Must Follow',
      summary:
          'Restrictions are the guardrails attached to a license. Breaking even one '
          'restriction cancels your permission to use the work.',
      keyPoints: [
        'BY (Attribution): You must give proper credit (Title, Author, Source, License).',
        'NC (NonCommercial): No commercial or profit-making use allowed.',
        'ND (NoDerivatives): You can share the original, but cannot edit or remix it.',
        'SA (ShareAlike): Any remix must be released under the exact same license.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'You find an illustration marked CC BY-NC-ND. You can share it unchanged on a '
          'free school poster with credit, but you cannot sell T-shirts with it or change its colors.',
      icon: Icons.rule_rounded,
      accent: Color(0xFFD97706),
      illustration: _IllustrationType.restrictions,
    ),
    _IntroSection(
      id: 'licensing',
      title: 'Licensing',
      badge: 'The Permission Contract',
      summary:
          'A license is the written agreement explaining what others can and cannot do '
          'with a copyrighted work—without giving away ownership.',
      keyPoints: [
        'Standard licenses (like CC, MIT, or Apache) save time and avoid custom legal drafting.',
        'Always read the license version (e.g., CC BY 4.0) before reusing assets.',
        'If a license does not fit your need, ask the creator for a separate permission.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'A mobile app developer includes an open-source icon pack under the MIT License. '
          'The developer keeps their app private, as long as the MIT copyright notice is included.',
      icon: Icons.description_outlined,
      accent: Color(0xFF4F46E5),
      illustration: _IllustrationType.licensing,
    ),
    _IntroSection(
      id: 'public-domain',
      title: 'Public Domain',
      badge: 'Free for Everyone',
      summary:
          'Works in the Public Domain have no copyright restrictions left—either because '
          'the copyright expired or the creator waived it using CC0.',
      keyPoints: [
        'Anyone can copy, modify, publish, or sell the work without asking permission.',
        'Attribution is still good practice, even when not legally required.',
        'Watch out for trademarks or modern editions that might still carry rights.',
      ],
      exampleTitle: 'Practical Example',
      exampleBody:
          'Classic novels like "Pride and Prejudice" or photos released under CC0 can be '
          'remixed into a modern comic book, app, or commercial movie poster freely.',
      icon: Icons.lock_open_rounded,
      accent: Color(0xFF0369A1),
      illustration: _IllustrationType.publicDomain,
    ),
  ];

  final Set<String> _bookmarkedIds = <String>{};
  int _selectedIndex = 0;

  Future<void> _toggleBookmark(_IntroSection section) async {
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: 'cc-intro-${section.id}',
        title: section.title,
        category: 'Creative Commons Intro',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _bookmarkedIds.add(section.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${section.title}" to bookmarks')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Creative Commons Introduction'),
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
                    // Hero intro banner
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
                            'SIMPLE VISUAL GUIDE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Understand Copyright & Creative Commons in Minutes',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap any topic below to see plain-language explanations, '
                            'visual illustrations, and real-world examples.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.ccLicenses),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: colors.primary,
                                ),
                                icon: const Icon(Icons.layers_outlined),
                                label: const Text('Explore All 6 CC Licenses'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.realLifeExamples),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                icon: const Icon(Icons.cases_outlined),
                                label: const Text('Real-Life Examples'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.learningModules),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                icon: const Icon(Icons.school_outlined),
                                label: const Text('Learning Modules'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.knowledgeSearch),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                icon: const Icon(Icons.manage_search_rounded),
                                label: const Text('Knowledge Search'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Topic selector chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(_sections.length, (i) {
                        final section = _sections[i];
                        return ChoiceChip(
                          avatar: Icon(section.icon, size: 18),
                          label: Text(section.title),
                          selected: _selectedIndex == i,
                          onSelected: (_) => setState(() => _selectedIndex = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    // Active illustrated topic card
                    _buildFeaturedSection(theme, _sections[_selectedIndex]),
                    const SizedBox(height: 24),

                    // All topics quick overview
                    Text(
                      'All 7 Core Concepts',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ..._sections.asMap().entries.map((entry) {
                      final i = entry.key;
                      final section = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LicensiaCard(
                          onTap: () => setState(() => _selectedIndex = i),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: section.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  section.icon,
                                  color: section.accent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      section.title,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      section.summary,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _selectedIndex == i
                                    ? Icons.visibility_rounded
                                    : Icons.chevron_right_rounded,
                                color: section.accent,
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
  }

  Widget _buildFeaturedSection(ThemeData theme, _IntroSection section) {
    final isBookmarked = _bookmarkedIds.contains(section.id);

    return LicensiaCard(
      padding: const EdgeInsets.all(22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide = constraints.maxWidth >= 700;

          final illustrationBox = _ConceptIllustration(
            type: section.illustration,
            accent: section.accent,
          );

          final contentColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    avatar: Icon(section.icon, size: 16, color: section.accent),
                    label: Text(section.badge),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(section.title, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(section.summary, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 14),
              ...section.keyPoints.map(
                (point) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle, size: 18, color: section.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(point, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: section.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: section.accent.withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 18,
                          color: section.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            section.exampleTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: section.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(section.exampleBody, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _toggleBookmark(section),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_added_rounded
                          : Icons.bookmark_add_outlined,
                    ),
                    label: Text(isBookmarked ? 'Bookmarked' : 'Save Bookmark'),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedIndex = (_selectedIndex + 1) % _sections.length;
                      });
                    },
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Next Concept'),
                  ),
                ],
              ),
            ],
          );

          if (sideBySide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 240, child: illustrationBox),
                const SizedBox(width: 24),
                Expanded(child: contentColumn),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              illustrationBox,
              const SizedBox(height: 18),
              contentColumn,
            ],
          );
        },
      ),
    );
  }
}

/// Offline visual illustration widget representing each core concept clearly.
class _ConceptIllustration extends StatelessWidget {
  const _ConceptIllustration({
    required this.type,
    required this.accent,
  });

  final _IllustrationType type;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final labels = switch (type) {
      _IllustrationType.copyright => ('Idea Fixed', '© Shield', Icons.lock_rounded),
      _IllustrationType.creativeCommons => ('Creator', 'CC License', Icons.public_rounded),
      _IllustrationType.ownership => ('Maker', 'Rights Holder', Icons.badge_rounded),
      _IllustrationType.permissions => ('Green Light', 'Share • Remix', Icons.check_circle_rounded),
      _IllustrationType.restrictions => ('BY • NC • ND • SA', 'Follow Rules', Icons.rule_rounded),
      _IllustrationType.licensing => ('Creator + User', 'Written Terms', Icons.handshake_rounded),
      _IllustrationType.publicDomain => ('Expired / CC0', 'Free For All', Icons.lock_open_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.14),
            accent.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(labels.$3, color: Colors.white, size: 42),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
            child: Text(
              labels.$1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Icon(Icons.arrow_downward_rounded, color: accent, size: 20),
          const SizedBox(height: 6),
          Text(
            labels.$2,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
