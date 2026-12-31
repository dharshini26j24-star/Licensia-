import 'package:material_ui/material_ui.dart';

/// A learning category displayed on the LICENSIA dashboard.
class LearningCategory {
  const LearningCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.moduleCount,
    required this.completedCount,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final int moduleCount;
  final int completedCount;

  double get progress =>
      moduleCount == 0 ? 0.0 : (completedCount / moduleCount).clamp(0.0, 1.0);
}

/// Summary card data for a Creative Commons license type.
class CreativeCommonsInfo {
  const CreativeCommonsInfo({
    required this.code,
    required this.name,
    required this.summary,
    required this.commercialUse,
    required this.derivativesAllowed,
  });

  final String code;
  final String name;
  final String summary;
  final bool commercialUse;
  final bool derivativesAllowed;
}

/// Trending legal awareness topic shown in the dashboard feed.
class PopularTopic {
  const PopularTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.readTime,
    required this.summary,
  });

  final String id;
  final String title;
  final String category;
  final String readTime;
  final String summary;
}

/// A daily legal awareness tip displayed dynamically on the dashboard.
class LegalTip {
  const LegalTip({
    required this.title,
    required this.body,
    required this.tag,
  });

  final String title;
  final String body;
  final String tag;
}

/// Curated dashboard seed data for LICENSIA.
abstract final class DashboardSeedData {
  static const List<LearningCategory> categories = [
    LearningCategory(
      id: 'copyright',
      title: 'Copyright Law',
      subtitle: 'Authorship, duration & fair use',
      icon: Icons.copyright_rounded,
      moduleCount: 5,
      completedCount: 3,
    ),
    LearningCategory(
      id: 'cc',
      title: 'Creative Commons',
      subtitle: 'CC licenses, attribution & sharing',
      icon: Icons.public_rounded,
      moduleCount: 4,
      completedCount: 2,
    ),
    LearningCategory(
      id: 'oss',
      title: 'Open Source',
      subtitle: 'MIT, Apache 2.0 & GPL duties',
      icon: Icons.code_rounded,
      moduleCount: 4,
      completedCount: 1,
    ),
    LearningCategory(
      id: 'trademark',
      title: 'Trademarks',
      subtitle: 'Brand marks & infringement rules',
      icon: Icons.verified_outlined,
      moduleCount: 3,
      completedCount: 0,
    ),
    LearningCategory(
      id: 'patent',
      title: 'Patents & IP',
      subtitle: 'Invention rights & filing basics',
      icon: Icons.lightbulb_outline_rounded,
      moduleCount: 3,
      completedCount: 0,
    ),
    LearningCategory(
      id: 'privacy',
      title: 'Privacy & Data',
      subtitle: 'Consent, data rights & compliance',
      icon: Icons.shield_outlined,
      moduleCount: 3,
      completedCount: 1,
    ),
  ];

  static const List<CreativeCommonsInfo> creativeCommons = [
    CreativeCommonsInfo(
      code: 'CC BY',
      name: 'Attribution',
      summary: 'Share and adapt for any purpose, even commercially, with credit.',
      commercialUse: true,
      derivativesAllowed: true,
    ),
    CreativeCommonsInfo(
      code: 'CC BY-SA',
      name: 'Attribution-ShareAlike',
      summary: 'Adapt freely with credit, but license remixes under identical terms.',
      commercialUse: true,
      derivativesAllowed: true,
    ),
    CreativeCommonsInfo(
      code: 'CC BY-NC',
      name: 'Attribution-NonCommercial',
      summary: 'Share and adapt with credit for non-commercial purposes only.',
      commercialUse: false,
      derivativesAllowed: true,
    ),
    CreativeCommonsInfo(
      code: 'CC BY-ND',
      name: 'Attribution-NoDerivatives',
      summary: 'Share unedited copies with credit, including commercially.',
      commercialUse: true,
      derivativesAllowed: false,
    ),
    CreativeCommonsInfo(
      code: 'CC0',
      name: 'Public Domain Dedication',
      summary: 'Waives copyright so anyone can use, modify, and share without restriction.',
      commercialUse: true,
      derivativesAllowed: true,
    ),
  ];

  static const List<PopularTopic> popularTopics = [
    PopularTopic(
      id: 't1',
      title: 'How to Write Proper CC Attribution (TASL)',
      category: 'Creative Commons',
      readTime: '4 min read',
      summary:
          'Follow the TASL framework—Title, Author, Source, and License—to give accurate credit when reusing Creative Commons works.',
    ),
    PopularTopic(
      id: 't2',
      title: 'MIT vs GPL: Choosing the Right Open-Source License',
      category: 'Open Source',
      readTime: '6 min read',
      summary:
          'MIT is permissive and allows proprietary reuse with notice, while GPL is copyleft and requires derivative works to stay open source.',
    ),
    PopularTopic(
      id: 't3',
      title: 'Fair Use vs Copyright Infringement Explained',
      category: 'Copyright Law',
      readTime: '5 min read',
      summary:
          'Evaluate purpose, nature of the work, amount used, and market impact before assuming a reuse qualifies as fair use.',
    ),
    PopularTopic(
      id: 't4',
      title: 'Using Public Domain Assets Safely in Commercial Apps',
      category: 'Licensing',
      readTime: '3 min read',
      summary:
          'Verify the source jurisdiction and confirm no trademark or personality rights restrict how a public domain asset is used.',
    ),
  ];

  static const List<LegalTip> dailyTips = [
    LegalTip(
      tag: 'Attribution Tip',
      title: 'Always Credit Using TASL',
      body:
          'When reusing Creative Commons content, include Title, Author, Source link, and License name to stay compliant.',
    ),
    LegalTip(
      tag: 'Open Source Tip',
      title: 'Check License Compatibility Before Merging',
      body:
          'Mixing incompatible licenses (for example, GPLv2-only with Apache 2.0) can block distribution of your project.',
    ),
    LegalTip(
      tag: 'Copyright Tip',
      title: 'No Copyright Symbol Required',
      body:
          'In most countries, original work is protected by copyright automatically as soon as it is fixed in a tangible form.',
    ),
    LegalTip(
      tag: 'Compliance Tip',
      title: 'Keep a Third-Party Notices File',
      body:
          'Maintain a NOTICE or licenses screen inside your app to document every external library, font, and media asset.',
    ),
  ];
}
