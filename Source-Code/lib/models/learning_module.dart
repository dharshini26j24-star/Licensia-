import 'package:material_ui/material_ui.dart';

/// Difficulty tier for LICENSIA learning modules.
enum LearningLevel {
  beginner(
    label: 'Beginner',
    subtitle: 'Core foundations of copyright, ownership & Creative Commons',
    color: Color(0xFF16A34A),
    icon: Icons.eco_outlined,
  ),
  intermediate(
    label: 'Intermediate',
    subtitle: 'Attribution workflows, remix compatibility & license selection',
    color: Color(0xFF1565C0),
    icon: Icons.auto_stories_outlined,
  ),
  advanced(
    label: 'Advanced',
    subtitle: 'Commercial compliance, open-source audits & legal risk management',
    color: Color(0xFF4F46E5),
    icon: Icons.workspace_premium_outlined,
  );

  const LearningLevel({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final Color color;
  final IconData icon;
}

/// An individual lesson inside a learning module with illustration metadata,
/// takeaways, and a real-world practical example.
class ModuleLesson {
  const ModuleLesson({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.summary,
    required this.illustrationFlowFrom,
    required this.illustrationFlowTo,
    required this.illustrationIcon,
    required this.keyTakeaways,
    required this.exampleTitle,
    required this.exampleBody,
    required this.proTip,
  });

  final String id;
  final String title;
  final int durationMinutes;
  final String summary;
  final String illustrationFlowFrom;
  final String illustrationFlowTo;
  final IconData illustrationIcon;
  final List<String> keyTakeaways;
  final String exampleTitle;
  final String exampleBody;
  final String proTip;
}

/// A thematic learning module grouped under Beginner, Intermediate, or Advanced.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.icon,
    required this.lessons,
  });

  final String id;
  final String title;
  final String subtitle;
  final LearningLevel level;
  final IconData icon;
  final List<ModuleLesson> lessons;

  int get totalMinutes =>
      lessons.fold<int>(0, (sum, lesson) => sum + lesson.durationMinutes);
}

/// Structured 3-tier curriculum (Beginner, Intermediate, Advanced) with 6 modules and 12 lessons.
abstract final class LearningCurriculum {
  static const List<LearningModule> modules = [
    // BEGINNER
    LearningModule(
      id: 'mod-beg-1',
      title: 'Copyright & Ownership Basics',
      subtitle: 'How automatic protection works and who owns creative work.',
      level: LearningLevel.beginner,
      icon: Icons.copyright_rounded,
      lessons: [
        ModuleLesson(
          id: 'beg-1-1',
          title: 'How Copyright Starts Automatically',
          durationMinutes: 4,
          summary:
              'Original creative works—photos, essays, music, illustrations, and code—receive '
              'copyright protection the moment they are fixed in a tangible or digital form.',
          illustrationFlowFrom: 'Original Idea Fixed',
          illustrationFlowTo: 'Automatic © Rights',
          illustrationIcon: Icons.shield_outlined,
          keyTakeaways: [
            'You do not need to register or display © for copyright to exist.',
            'Copyright protects your unique expression, not general facts or raw ideas.',
            'By default, copyright reserves all rights to the creator.',
          ],
          exampleTitle: 'Classroom Sketch Example',
          exampleBody:
              'When a student draws an original mascot in a tablet app, copyright protects '
              'that artwork immediately. Other clubs must ask before printing it on posters.',
          proTip: 'Always save original source files with timestamps to prove authorship.',
        ),
        ModuleLesson(
          id: 'beg-1-2',
          title: 'Public Domain vs. All Rights Reserved',
          durationMinutes: 5,
          summary:
              'Learn the spectrum between fully restricted works ("All Rights Reserved"), '
              'Creative Commons ("Some Rights Reserved"), and Public Domain ("No Rights Reserved").',
          illustrationFlowFrom: 'All Rights → CC',
          illustrationFlowTo: 'Public Domain (CC0)',
          illustrationIcon: Icons.lock_open_rounded,
          keyTakeaways: [
            'Public Domain works can be used, modified, and sold freely by anyone.',
            'Creators can voluntarily dedicate work to the public domain using CC0.',
            'Creative Commons bridges the gap by granting clear advance permissions.',
          ],
          exampleTitle: 'Classic Literature Remix',
          exampleBody:
              'A 19th-century novel whose copyright has expired is in the Public Domain, '
              'so an indie developer can adapt it into an interactive mobile game freely.',
          proTip: 'Verify whether a modern translation or cover illustration is still copyrighted.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod-beg-2',
      title: 'Reading Creative Commons Symbols',
      subtitle: 'Decode BY, SA, NC, and ND badges quickly and accurately.',
      level: LearningLevel.beginner,
      icon: Icons.public_rounded,
      lessons: [
        ModuleLesson(
          id: 'beg-2-1',
          title: 'The Four CC Building Blocks',
          durationMinutes: 5,
          summary:
              'Every Creative Commons license is assembled from four simple conditions: '
              'Attribution (BY), ShareAlike (SA), NonCommercial (NC), and NoDerivatives (ND).',
          illustrationFlowFrom: 'BY • SA • NC • ND',
          illustrationFlowTo: '6 Standard Licenses',
          illustrationIcon: Icons.extension_outlined,
          keyTakeaways: [
            'BY (Attribution) is required in all six standard CC licenses.',
            'NC restricts commercial gain; ND forbids distributing modified versions.',
            'SA requires any remix to be shared under the exact same license.',
          ],
          exampleTitle: 'Decoding CC BY-NC-SA',
          exampleBody:
              'Seeing "CC BY-NC-SA" on a study worksheet means you can edit and share it '
              'for free non-commercial study groups, provided you give credit and keep the CC BY-NC-SA license.',
          proTip: 'Remember that ND and SA never appear together because ND disallows remixes.',
        ),
        ModuleLesson(
          id: 'beg-2-2',
          title: 'Writing Clean TASL Attribution',
          durationMinutes: 4,
          summary:
              'Use the TASL checklist—Title, Author, Source, and License—to make sure every '
              'credit line you publish is legally compliant.',
          illustrationFlowFrom: 'T • A • S • L',
          illustrationFlowTo: 'Compliant Credit Line',
          illustrationIcon: Icons.format_quote_rounded,
          keyTakeaways: [
            'Title: Include the exact title of the work if one is provided.',
            'Author: Credit the creator or organization accurately.',
            'Source & License: Link back to the source page and the CC license deed.',
          ],
          exampleTitle: 'Slide Deck Attribution',
          exampleBody:
              '"City Skyline" by N. Rao (OpenPhotos.org), licensed under CC BY 4.0. '
              'Cropped for slide background.',
          proTip: 'Always state if you cropped, translated, or modified the original work.',
        ),
      ],
    ),

    // INTERMEDIATE
    LearningModule(
      id: 'mod-int-1',
      title: 'Remixing & License Compatibility',
      subtitle: 'Combine multiple licensed assets without breaking legal rules.',
      level: LearningLevel.intermediate,
      icon: Icons.compare_arrows_rounded,
      lessons: [
        ModuleLesson(
          id: 'int-1-1',
          title: 'Adapter’s License & ShareAlike Chains',
          durationMinutes: 6,
          summary:
              'When you adapt a CC-licensed work, you create a derivative with its own '
              'adapter’s license—subject to the original license’s compatibility constraints.',
          illustrationFlowFrom: 'Original + Remix',
          illustrationFlowTo: 'Compatible Output License',
          illustrationIcon: Icons.merge_type_rounded,
          keyTakeaways: [
            'Works under CC BY can be remixed into almost any other license (including CC BY-SA).',
            'Works under CC BY-SA must stay CC BY-SA when adapted and distributed.',
            'Never mix CC BY-SA with CC BY-NC-SA in a single remixed work—they are incompatible.',
          ],
          exampleTitle: 'Combining a CC BY Photo with a CC BY-SA Article',
          exampleBody:
              'You can illustrate a CC BY-SA wiki article with a CC BY photograph because CC BY '
              'is compatible with CC BY-SA. Credit both creators clearly.',
          proTip: 'Check compatibility before investing hours editing multiple third-party assets.',
        ),
        ModuleLesson(
          id: 'int-1-2',
          title: 'Collections vs. Adaptations',
          durationMinutes: 6,
          summary:
              'Distinguish between assembling separate works into a collection (like an anthology) '
              'versus blending them into a single adapted remix.',
          illustrationFlowFrom: 'Separate Assets',
          illustrationFlowTo: 'Collection vs. Remix',
          illustrationIcon: Icons.collections_bookmark_outlined,
          keyTakeaways: [
            'A collection (e.g., an album or magazine) keeps each work separate under its own license.',
            'An adaptation transforms or merges works into a new unified creation.',
            'Even CC BY-ND works can appear unaltered inside a larger collection.',
          ],
          exampleTitle: 'Curated Student Magazine',
          exampleBody:
              'A digital magazine can publish an unaltered CC BY-ND essay alongside CC BY photos, '
              'provided each piece carries its own individual license notice.',
          proTip: 'Label individual asset licenses clearly inside collections to avoid confusion.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod-int-2',
      title: 'Choosing the Right License',
      subtitle: 'Match your project goals—education, media, or apps—to the right terms.',
      level: LearningLevel.intermediate,
      icon: Icons.tune_rounded,
      lessons: [
        ModuleLesson(
          id: 'int-2-1',
          title: 'Evaluating Commercial & Derivative Goals',
          durationMinutes: 5,
          summary:
              'Decide whether you want maximum reach (CC BY), reciprocal openness (CC BY-SA), '
              'or commercial/editorial boundaries (NC / ND) before publishing.',
          illustrationFlowFrom: 'Creator Goals',
          illustrationFlowTo: 'Best-Fit CC License',
          illustrationIcon: Icons.alt_route_rounded,
          keyTakeaways: [
            'CC licenses are irrevocable once granted—choose carefully before publishing.',
            'Confirm you hold all underlying rights before applying a CC license.',
            'Consider whether educators, startups, or translators are your target audience.',
          ],
          exampleTitle: 'Open Dataset Release',
          exampleBody:
              'A university lab publishing climate measurements chooses CC0 or CC BY 4.0 '
              'so researchers and civic apps worldwide can merge the data without friction.',
          proTip: 'Creative Commons recommends against CC licenses for software—use MIT, Apache 2.0, or GPL for code.',
        ),
        ModuleLesson(
          id: 'int-2-2',
          title: 'Fair Use, Exceptions & Limitations',
          durationMinutes: 6,
          summary:
              'Understand how statutory exceptions like Fair Use or Fair Dealing interact '
              'with Creative Commons licenses.',
          illustrationFlowFrom: 'Statutory Law',
          illustrationFlowTo: 'Exceptions & CC Rights',
          illustrationIcon: Icons.balance_rounded,
          keyTakeaways: [
            'CC licenses never reduce rights you already have under Fair Use or local exceptions.',
            'Quoting short passages for criticism, news reporting, or research may qualify under statutory rules.',
            'Fair Use varies by country—relying on a clear CC license is safer for global sharing.',
          ],
          exampleTitle: 'Book Review Excerpt',
          exampleBody:
              'Quoting two sentences from a CC BY-ND report in a critical review is protected '
              'by quotation exceptions even though ND restricts full derivative works.',
          proTip: 'When in doubt across borders, prefer properly attributed CC-licensed material.',
        ),
      ],
    ),

    // ADVANCED
    LearningModule(
      id: 'mod-adv-1',
      title: 'Commercial Compliance & Audits',
      subtitle: 'Navigate non-commercial clauses, notices, and third-party asset audits.',
      level: LearningLevel.advanced,
      icon: Icons.gavel_rounded,
      lessons: [
        ModuleLesson(
          id: 'adv-1-1',
          title: 'Interpreting NonCommercial (NC) in Practice',
          durationMinutes: 7,
          summary:
              'Explore how "primarily intended for commercial advantage or monetary compensation" '
              'applies to ad-supported websites, nonprofits, and freemium apps.',
          illustrationFlowFrom: 'Use Context',
          illustrationFlowTo: 'NC Compliance Check',
          illustrationIcon: Icons.monetization_on_outlined,
          keyTakeaways: [
            'NC focuses on the nature of the use, not solely whether the user is a company or individual.',
            'Monetized YouTube channels, paid apps, and ad-funded blogs generally count as commercial.',
            'If you need commercial rights to an NC work, contact the author for a direct dual license.',
          ],
          exampleTitle: 'Freemium App Marketing',
          exampleBody:
              'A startup offering a free app with paid pro upgrades should avoid CC BY-NC icons '
              'and choose CC BY, CC0, or MIT-licensed icon packs instead.',
          proTip: 'Keep written permission emails archived whenever a creator grants an NC exception.',
        ),
        ModuleLesson(
          id: 'adv-1-2',
          title: 'Building an App Third-Party License Audit',
          durationMinutes: 7,
          summary:
              'Establish a repeatable workflow to track every image, font, audio clip, and '
              'open-source package bundled inside Android APKs and Web Portals.',
          illustrationFlowFrom: 'Asset Inventory',
          illustrationFlowTo: 'NOTICE & Compliance',
          illustrationIcon: Icons.fact_check_outlined,
          keyTakeaways: [
            'Log asset name, author, source URL, license type, and modification notes during development.',
            'Include an in-app Licenses / Attributions screen plus a repository NOTICE file.',
            'Audit dependencies before every public release to prevent accidental copyleft conflicts.',
          ],
          exampleTitle: 'Release Checklist for LICENSIA',
          exampleBody:
              'Before publishing a release build, the team verifies every icon, font, and package '
              'license in pubspec.yaml and updates the in-app attribution ledger.',
          proTip: 'Automate dependency license checks in CI so new packages are reviewed early.',
        ),
      ],
    ),
    LearningModule(
      id: 'mod-adv-2',
      title: 'License Violations, Cure & AI/Modern IP',
      subtitle: 'Handle attribution fixes, 30-day cure periods, and modern digital rights.',
      level: LearningLevel.advanced,
      icon: Icons.security_rounded,
      lessons: [
        ModuleLesson(
          id: 'adv-2-1',
          title: 'CC 4.0 Termination & the 30-Day Cure Period',
          durationMinutes: 6,
          summary:
              'Learn what happens if someone accidentally omits attribution under CC 4.0 '
              'and how automatic reinstatement works.',
          illustrationFlowFrom: 'Accidental Error',
          illustrationFlowTo: '30-Day Fix → Reinstated',
          illustrationIcon: Icons.restore_rounded,
          keyTakeaways: [
            'Violating license terms automatically terminates your permission to use the work.',
            'Under CC 4.0, fixing the violation within 30 days of discovery automatically restores your rights.',
            'Earlier CC 3.0 licenses did not include an automatic cure period—always check the version.',
          ],
          exampleTitle: 'Fixing a Missing Credit Line',
          exampleBody:
              'A blogger accidentally forgets the author link on a CC BY 4.0 photo. Upon notice, '
              'they add full TASL credit within 48 hours, restoring their license under CC 4.0.',
          proTip: 'Respond politely and promptly to attribution notices to resolve issues smoothly.',
        ),
        ModuleLesson(
          id: 'adv-2-2',
          title: 'Trademarks, Privacy & Personality Rights',
          durationMinutes: 6,
          summary:
              'Understand what Creative Commons licenses do NOT cover—including brand logos, '
              'patents, and identifiable people in photographs.',
          illustrationFlowFrom: 'CC Copyright Scope',
          illustrationFlowTo: 'Separate Rights Check',
          illustrationIcon: Icons.verified_user_outlined,
          keyTakeaways: [
            'CC licenses grant copyright permissions only—not trademark, patent, or publicity rights.',
            'A CC BY photo of a recognizable person may still require model consent for commercial ads.',
            'Never imply the original creator endorses your product or opinion.',
          ],
          exampleTitle: 'Event Photo in an Ad Campaign',
          exampleBody:
              'Even though a street photo is CC BY 4.0, using a close-up of an identifiable '
              'person in a paid product billboard can violate personality/publicity rights.',
          proTip: 'Separate copyright clearance from trademark and privacy clearance on commercial projects.',
        ),
      ],
    ),
  ];

  static List<ModuleLesson> get allLessons =>
      modules.expand((m) => m.lessons).toList(growable: false);

  static int get totalLessonCount => allLessons.length;

  static List<LearningModule> modulesForLevel(LearningLevel level) =>
      modules.where((m) => m.level == level).toList(growable: false);
}
