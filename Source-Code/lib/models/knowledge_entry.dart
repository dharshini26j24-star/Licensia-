import 'package:material_ui/material_ui.dart';

/// Category of an entry in the LICENSIA Knowledge Centre.
enum KnowledgeCategory {
  legalTerm(
    label: 'Legal Terms',
    icon: Icons.gavel_rounded,
    color: Color(0xFF1565C0),
  ),
  licenseInfo(
    label: 'License Info',
    icon: Icons.public_rounded,
    color: Color(0xFF0284C7),
  ),
  educationalQa(
    label: 'Educational Q&A',
    icon: Icons.help_outline_rounded,
    color: Color(0xFF0D9488),
  );

  const KnowledgeCategory({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

/// A verified knowledge base article answering a legal term, license rule, or question.
class KnowledgeEntry {
  const KnowledgeEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.simpleAnswer,
    required this.keyFacts,
    required this.verifiedSource,
    required this.keywords,
    this.requiresLegalAdvice = false,
    this.legalAdviceNote,
  });

  final String id;
  final String title;
  final KnowledgeCategory category;
  final String simpleAnswer;
  final List<String> keyFacts;
  final String verifiedSource;
  final List<String> keywords;
  final bool requiresLegalAdvice;
  final String? legalAdviceNote;
}

/// Verified offline Knowledge Centre covering legal terms, licenses, and FAQs,
/// with automatic detection of queries that require professional legal counsel.
abstract final class KnowledgeBase {
  static const List<String> suggestedQueries = [
    'TASL attribution',
    'CC BY-NC commercial',
    'Fair use',
    '30-day cure period',
    'Public domain',
    'DMCA takedown / lawsuit',
  ];

  static const List<String> _legalEscalationTerms = [
    'lawsuit',
    'sued',
    'sue',
    'court',
    'dmca',
    'takedown',
    'cease and desist',
    'infringement',
    'penalty',
    'fine',
    'settlement',
    'contract',
    'patent',
    'trademark dispute',
    'legal notice',
    'attorney',
    'lawyer',
  ];

  /// Returns true when the user's query involves disputes, enforcement,
  /// contracts, or high-stakes commercial risk requiring a qualified lawyer.
  static bool needsProfessionalLegalAdvice(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return _legalEscalationTerms.any(normalized.contains);
  }

  static const List<KnowledgeEntry> entries = [
    // LEGAL TERMS
    KnowledgeEntry(
      id: 'kb-copyright',
      title: 'What is Copyright?',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'Copyright is automatic legal protection given to original creative works '
          '(such as text, photos, music, videos, artwork, and software) as soon as '
          'they are created and fixed in a tangible or digital form.',
      keyFacts: [
        'Protection starts automatically—registration or © is not required in Berne Convention countries.',
        'It protects creative expression, not raw facts, ideas, or general methods.',
        'By default, copyright reserves all rights unless the creator grants permission or a license.',
      ],
      verifiedSource: 'Berne Convention & WIPO Copyright Basics',
      keywords: ['copyright', 'all rights reserved', 'automatic', 'ownership', 'symbol'],
    ),
    KnowledgeEntry(
      id: 'kb-fair-use',
      title: 'Fair Use / Fair Dealing',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'Fair Use (and Fair Dealing in countries like India and the UK) is a legal '
          'exception allowing limited reuse of copyrighted material without permission '
          'for purposes like criticism, teaching, research, or news reporting.',
      keyFacts: [
        'Courts weigh factors such as purpose (commercial vs. educational), amount used, and market impact.',
        'Rules vary significantly by country—what is Fair Use in the US may differ elsewhere.',
        'Using a properly attributed CC-licensed work is usually safer than relying on Fair Use.',
      ],
      verifiedSource: 'Statutory Copyright Exceptions Overview',
      keywords: ['fair use', 'fair dealing', 'quote', 'education', 'exception', 'criticism'],
      requiresLegalAdvice: true,
      legalAdviceNote:
          'Fair Use / Fair Dealing is decided case-by-case by courts. Consult a qualified IP attorney before relying on Fair Use for commercial releases or high-visibility publications.',
    ),
    KnowledgeEntry(
      id: 'kb-public-domain',
      title: 'Public Domain & CC0',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'Public Domain works have no copyright restrictions—either because copyright '
          'has expired or because the creator waived their rights using CC0 (Creative Commons Zero).',
      keyFacts: [
        'Anyone may copy, modify, publish, and sell Public Domain works without asking permission.',
        'Attribution is still good ethical practice, even when not legally mandated.',
        'Check whether trademarks, privacy rights, or modern translations still apply.',
      ],
      verifiedSource: 'Creative Commons CC0 1.0 Universal Deed',
      keywords: ['public domain', 'cc0', 'expired', 'free', 'no copyright', 'waiver'],
    ),
    KnowledgeEntry(
      id: 'kb-derivative',
      title: 'Derivative Work (Adaptation) vs. Collection',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'A derivative work transforms, translates, crops, or remixes an original creation '
          'into a new adapted work. A collection simply groups separate, unaltered works together.',
      keyFacts: [
        'Translations, remixes, and cropped graphics are derivatives (restricted under ND licenses).',
        'Magazines, playlists, and anthologies are collections where each piece keeps its own license.',
        'Under ShareAlike (SA), derivatives must be released under the same license.',
      ],
      verifiedSource: 'Creative Commons 4.0 Legal Code (Section 1)',
      keywords: ['derivative', 'adaptation', 'remix', 'collection', 'translation', 'crop'],
    ),
    KnowledgeEntry(
      id: 'kb-work-for-hire',
      title: 'Work for Hire & Employment Ownership',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'Normally the creator owns copyright, but when work is created as part of formal '
          'employment or under a written assignment contract, the employer or client may own it.',
      keyFacts: [
        'Always review employment agreements and freelance contracts before releasing work under CC.',
        'You can only apply a Creative Commons license to material you legally own or have rights to license.',
      ],
      verifiedSource: 'LICENSIA Ownership & Licensing Guide',
      keywords: ['work for hire', 'employer', 'freelance', 'ownership', 'contract', 'client'],
      requiresLegalAdvice: true,
      legalAdviceNote:
          'Ownership clauses in employment and freelance contracts vary by jurisdiction. Have a lawyer review contracts before transferring or licensing commercial IP.',
    ),
    KnowledgeEntry(
      id: 'kb-trademark-privacy',
      title: 'Trademarks, Patents & Personality Rights',
      category: KnowledgeCategory.legalTerm,
      simpleAnswer:
          'Creative Commons licenses cover copyright only—they never grant trademark rights, '
          'patent licenses, or permission to use a recognizable person’s photo in advertisements.',
      keyFacts: [
        'Do not imply endorsement by the creator or any brand appearing in a CC-licensed photo.',
        'Commercial ads featuring identifiable people may require a separate model release.',
      ],
      verifiedSource: 'Creative Commons 4.0 Legal Code (Section 2(b))',
      keywords: ['trademark', 'logo', 'patent', 'privacy', 'model release', 'endorsement'],
      requiresLegalAdvice: true,
      legalAdviceNote:
          'If your commercial product involves third-party logos, patents, or identifiable people, consult an IP attorney for clearance.',
    ),

    // LICENSE INFO
    KnowledgeEntry(
      id: 'kb-tasl',
      title: 'How to Write Correct TASL Attribution',
      category: KnowledgeCategory.licenseInfo,
      simpleAnswer:
          'Use TASL—Title, Author, Source, and License—to give complete Creative Commons '
          'credit, and note any changes if you edited or cropped the work.',
      keyFacts: [
        'Title: Name of the work (if supplied by the creator).',
        'Author: Creator’s name or handle.',
        'Source: Direct URL or platform where you found the work.',
        'License: Exact license code and link (e.g., CC BY 4.0).',
      ],
      verifiedSource: 'Creative Commons Best Practices for Attribution',
      keywords: ['tasl', 'attribution', 'credit', 'cite', 'by', 'how to credit'],
    ),
    KnowledgeEntry(
      id: 'kb-six-licenses',
      title: 'Summary of All Six CC 4.0 Licenses',
      category: KnowledgeCategory.licenseInfo,
      simpleAnswer:
          'From most open to most restrictive, the six licenses are: CC BY, CC BY-SA, '
          'CC BY-ND, CC BY-NC, CC BY-NC-SA, and CC BY-NC-ND. All six require attribution (BY).',
      keyFacts: [
        'Commercial use allowed: CC BY, CC BY-SA, CC BY-ND.',
        'Adaptations/remixes allowed: CC BY, CC BY-SA, CC BY-NC, CC BY-NC-SA.',
        'ShareAlike (SA) requires remixes to keep the exact same license.',
      ],
      verifiedSource: 'Creative Commons 4.0 International License Suite',
      keywords: ['cc by', 'cc by-sa', 'cc by-nd', 'cc by-nc', 'cc by-nc-sa', 'cc by-nc-nd', 'six licenses'],
    ),
    KnowledgeEntry(
      id: 'kb-cure-period',
      title: 'CC 4.0 30-Day Cure Period for Accidental Errors',
      category: KnowledgeCategory.licenseInfo,
      simpleAnswer:
          'If you accidentally forget attribution or make a license mistake under CC 4.0, '
          'your rights are automatically reinstated if you fix the error within 30 days of discovering it.',
      keyFacts: [
        'Applies to Creative Commons 4.0 licenses (earlier 3.0 versions did not have automatic cure).',
        'Promptly updating the credit line or removing an unauthorized edit resolves most accidental issues.',
      ],
      verifiedSource: 'Creative Commons 4.0 Legal Code (Section 6(b))',
      keywords: ['cure', '30 days', 'violation', 'mistake', 'forgot credit', 'termination', 'reinstated'],
    ),
    KnowledgeEntry(
      id: 'kb-software-licenses',
      title: 'Open-Source Licenses for Software Code (MIT, Apache, GPL)',
      category: KnowledgeCategory.licenseInfo,
      simpleAnswer:
          'Creative Commons recommends using dedicated software licenses—such as MIT, '
          'Apache 2.0, or GPL—for source code instead of CC licenses.',
      keyFacts: [
        'MIT & Apache 2.0 are permissive and allow proprietary reuse with copyright/notice preserved.',
        'GPL is copyleft and requires distributed derivative software to remain open source.',
        'CC licenses are ideal for docs, images, videos, slides, and educational content.',
      ],
      verifiedSource: 'Creative Commons FAQ & OSI Approved Licenses',
      keywords: ['software', 'code', 'mit', 'apache', 'gpl', 'open source', 'github'],
    ),

    // EDUCATIONAL Q&A
    KnowledgeEntry(
      id: 'kb-qa-nc-commercial',
      title: 'Can I use a CC BY-NC image on a monetized blog, YouTube channel, or paid app?',
      category: KnowledgeCategory.educationalQa,
      simpleAnswer:
          'Usually no. NonCommercial (NC) means the material cannot be used primarily for '
          'commercial advantage or monetary compensation—so ad-funded sites and paid apps '
          'should either get written permission from the creator or pick a CC BY / CC0 asset.',
      keyFacts: [
        'NC depends on the use itself, not just whether you are an individual or a company.',
        'Dual licensing is always possible: contact the creator to request commercial rights.',
      ],
      verifiedSource: 'Creative Commons NonCommercial Interpretation Guide',
      keywords: ['noncommercial', 'nc', 'monetized', 'youtube', 'blog', 'ads', 'paid app', 'commercial'],
      requiresLegalAdvice: true,
      legalAdviceNote:
          'Borderline commercial vs. non-commercial scenarios (such as nonprofits with sponsorships or freemium products) should be reviewed by a legal professional.',
    ),
    KnowledgeEntry(
      id: 'kb-qa-remix-compat',
      title: 'Can I combine a CC BY-SA work and a CC BY-NC-SA work in one remix?',
      category: KnowledgeCategory.educationalQa,
      simpleAnswer:
          'No. CC BY-SA requires remixes to remain commercially usable under CC BY-SA, '
          'while CC BY-NC-SA forbids commercial use—making them incompatible inside a single derivative.',
      keyFacts: [
        'CC0 and CC BY 4.0 are broadly compatible with almost every other CC license.',
        'You can still place unaltered works side-by-side inside a collection if each keeps its own notice.',
      ],
      verifiedSource: 'Creative Commons License Compatibility Chart',
      keywords: ['combine', 'remix', 'compatible', 'incompatible', 'by-sa', 'by-nc-sa'],
    ),
    KnowledgeEntry(
      id: 'kb-qa-no-copyright',
      title: 'Does writing "No copyright intended" protect me legally?',
      category: KnowledgeCategory.educationalQa,
      simpleAnswer:
          'No. Disclaimers like "No copyright intended" or "All rights go to the owner" '
          'have zero legal effect and do not replace a license or creator permission.',
      keyFacts: [
        'Always verify the asset’s license (e.g., CC BY, CC0) before uploading.',
        'If no license is stated, assume "All Rights Reserved" and ask the owner first.',
      ],
      verifiedSource: 'LICENSIA Legal Awareness Curriculum',
      keywords: ['no copyright intended', 'disclaimer', 'youtube', 'instagram', 'permission'],
    ),
    KnowledgeEntry(
      id: 'kb-qa-dispute',
      title: 'What should I do if I receive a DMCA Takedown or Legal Notice?',
      category: KnowledgeCategory.educationalQa,
      simpleAnswer:
          'Pause and inspect the notice carefully: check whether you have a valid license '
          'or attribution error (which may qualify for the CC 4.0 30-day cure period), '
          'document your evidence, and consult a qualified intellectual property attorney before filing a legal counter-notice.',
      keyFacts: [
        'Never ignore formal legal notices or court correspondence.',
        'If it is an accidental CC 4.0 attribution mistake, correct it immediately and document the fix.',
        'Filing a formal DMCA counter-notice carries legal consequences and requires professional advice.',
      ],
      verifiedSource: 'LICENSIA Compliance & Escalation Guidance',
      keywords: ['dmca', 'takedown', 'lawsuit', 'legal notice', 'cease and desist', 'infringement', 'dispute'],
      requiresLegalAdvice: true,
      legalAdviceNote:
          'Active disputes, DMCA counter-notices, cease-and-desist letters, and infringement claims ALWAYS require advice from a licensed intellectual property attorney in your jurisdiction.',
    ),
  ];

  /// Searches verified entries by relevance across title, keywords, and answer text.
  static List<KnowledgeEntry> search(
    String query, {
    KnowledgeCategory? category,
  }) {
    final trimmed = query.trim().toLowerCase();
    final filteredByCat = category == null
        ? entries
        : entries.where((e) => e.category == category).toList();

    if (trimmed.isEmpty) return filteredByCat;

    final tokens = trimmed.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    final scored = <(KnowledgeEntry, int)>[];

    for (final entry in filteredByCat) {
      int score = 0;
      final titleLower = entry.title.toLowerCase();
      final answerLower = entry.simpleAnswer.toLowerCase();
      final kwJoined = entry.keywords.join(' ').toLowerCase();

      if (titleLower.contains(trimmed)) score += 10;
      if (kwJoined.contains(trimmed)) score += 8;
      if (answerLower.contains(trimmed)) score += 4;

      for (final token in tokens) {
        if (titleLower.contains(token)) score += 4;
        if (kwJoined.contains(token)) score += 3;
        if (answerLower.contains(token)) score += 2;
        if (entry.keyFacts.any((f) => f.toLowerCase().contains(token))) {
          score += 1;
        }
      }

      if (score > 0) {
        scored.add((entry, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.map((e) => e.$1).toList();
  }
}
