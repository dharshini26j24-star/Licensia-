import 'dart:convert';
import 'package:material_ui/material_ui.dart';

/// Whether an assessment is taken before or after completing learning modules.
enum AssessmentType {
  preTest(
    id: 'pre_test',
    label: 'Pre-Test Assessment',
    shortLabel: 'Pre-Test',
    subtitle: 'Measure your baseline legal & licensing knowledge before learning.',
    icon: Icons.assignment_outlined,
    color: Color(0xFF0284C7),
  ),
  postTest(
    id: 'post_test',
    label: 'Post-Test Assessment',
    shortLabel: 'Post-Test',
    subtitle: 'Evaluate your mastery after learning and measure your improvement.',
    icon: Icons.assignment_turned_in_outlined,
    color: Color(0xFF16A34A),
  );

  const AssessmentType({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String subtitle;
  final IconData icon;
  final Color color;
}

/// Competency domains tracked across both Pre-Test and Post-Test for direct comparison.
enum CompetencyDomain {
  copyrightBasics(
    id: 'copyright_basics',
    label: 'Copyright & Public Domain',
    studyTip: 'Review Beginner Module 1: Copyright & Ownership Basics.',
    icon: Icons.copyright_rounded,
  ),
  ccTerms(
    id: 'cc_terms',
    label: 'CC License Conditions',
    studyTip: 'Study the Six Creative Commons Licenses & Comparison Matrix.',
    icon: Icons.public_rounded,
  ),
  attribution(
    id: 'attribution',
    label: 'TASL Attribution',
    studyTip: 'Practice Real-Life Examples to master Title, Author, Source & License.',
    icon: Icons.format_quote_rounded,
  ),
  remixing(
    id: 'remixing',
    label: 'Remixing & Compatibility',
    studyTip: 'Review Intermediate Module 1: Remixing & License Compatibility.',
    icon: Icons.compare_arrows_rounded,
  ),
  compliance(
    id: 'compliance',
    label: 'Commercial & Legal Compliance',
    studyTip: 'Review Advanced Modules on NC Compliance, Cure Periods & Privacy.',
    icon: Icons.gavel_rounded,
  );

  const CompetencyDomain({
    required this.id,
    required this.label,
    required this.studyTip,
    required this.icon,
  });

  final String id;
  final String label;
  final String studyTip;
  final IconData icon;

  static CompetencyDomain fromId(String id) =>
      CompetencyDomain.values.firstWhere(
        (d) => d.id == id,
        orElse: () => CompetencyDomain.copyrightBasics,
      );
}

/// Single assessment question mapped to a competency domain.
class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.domain,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final CompetencyDomain domain;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Per-domain score breakdown stored inside an AssessmentResult.
class DomainScore {
  const DomainScore({
    required this.domain,
    required this.correct,
    required this.total,
  });

  final CompetencyDomain domain;
  final int correct;
  final int total;

  double get percentage => total == 0 ? 0.0 : (correct / total) * 100.0;

  Map<String, dynamic> toJson() => {
        'domain': domain.id,
        'correct': correct,
        'total': total,
      };

  factory DomainScore.fromJson(Map<String, dynamic> json) {
    return DomainScore(
      domain: CompetencyDomain.fromId(json['domain'] as String? ?? ''),
      correct: json['correct'] as int? ?? 0,
      total: json['total'] as int? ?? 0,
    );
  }
}

/// Persisted result of a completed Pre-Test or Post-Test.
class AssessmentResult {
  const AssessmentResult({
    required this.type,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.domainScores,
  });

  final AssessmentType type;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final List<DomainScore> domainScores;

  double get percentage =>
      totalQuestions == 0 ? 0.0 : (score / totalQuestions) * 100.0;

  DomainScore? scoreForDomain(CompetencyDomain domain) {
    for (final ds in domainScores) {
      if (ds.domain == domain) return ds;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'type': type.id,
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': completedAt.toIso8601String(),
        'domainScores': domainScores.map((d) => d.toJson()).toList(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    final typeId = json['type'] as String? ?? AssessmentType.preTest.id;
    final type = typeId == AssessmentType.postTest.id
        ? AssessmentType.postTest
        : AssessmentType.preTest;
    final rawDomains = json['domainScores'] as List<dynamic>? ?? const [];

    return AssessmentResult(
      type: type,
      score: json['score'] as int? ?? 0,
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      domainScores: rawDomains
          .whereType<Map<String, dynamic>>()
          .map(DomainScore.fromJson)
          .toList(),
    );
  }

  factory AssessmentResult.fromJsonString(String raw) =>
      AssessmentResult.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

/// Parallel 10-question Pre-Test and Post-Test banks covering all 5 domains (2 questions each).
abstract final class AssessmentCatalog {
  static List<AssessmentQuestion> questionsFor(AssessmentType type) =>
      type == AssessmentType.preTest ? preTestQuestions : postTestQuestions;

  static const List<AssessmentQuestion> preTestQuestions = [
    // Copyright & Public Domain
    AssessmentQuestion(
      id: 'pre-1',
      domain: CompetencyDomain.copyrightBasics,
      prompt: 'When does copyright protection begin for an original photograph or essay?',
      options: [
        'Only after paying for government registration',
        'Automatically the moment it is created and fixed in tangible/digital form',
        'Only when the creator adds a © watermark',
        'After it is published in a newspaper or journal',
      ],
      correctIndex: 1,
      explanation:
          'Copyright is automatic upon creation and fixation in most countries under the Berne Convention.',
    ),
    AssessmentQuestion(
      id: 'pre-2',
      domain: CompetencyDomain.copyrightBasics,
      prompt: 'What does it mean when a work is in the Public Domain?',
      options: [
        'It is posted publicly on social media',
        'It has no copyright restrictions and anyone may use, modify, or share it freely',
        'Only students and teachers can use it',
        'It requires paying a small royalty fee',
      ],
      correctIndex: 1,
      explanation:
          'Public Domain works are free from copyright restrictions—either due to expiration or a CC0 waiver.',
    ),

    // CC License Conditions
    AssessmentQuestion(
      id: 'pre-3',
      domain: CompetencyDomain.ccTerms,
      prompt: 'What does the "ND" condition in CC BY-ND mean?',
      options: [
        'No Downloads allowed',
        'No Derivatives—you may not distribute edited or remixed versions',
        'Non-Digital use only',
        'No Distribution on websites',
      ],
      correctIndex: 1,
      explanation:
          'ND stands for NoDerivatives: you can share the exact original work, but not adapted versions.',
    ),
    AssessmentQuestion(
      id: 'pre-4',
      domain: CompetencyDomain.ccTerms,
      prompt: 'Which Creative Commons license allows commercial use and remixes with only credit required?',
      options: ['CC BY-NC-ND', 'CC BY-NC', 'CC BY', 'CC BY-ND'],
      correctIndex: 2,
      explanation:
          'CC BY is the most permissive standard CC license—commercial use and adaptations are allowed with attribution.',
    ),

    // TASL Attribution
    AssessmentQuestion(
      id: 'pre-5',
      domain: CompetencyDomain.attribution,
      prompt: 'Which four elements form the recommended TASL attribution standard?',
      options: [
        'Title, Author, Source, License',
        'Time, App, Size, Link',
        'Type, Account, Share, Logo',
        'Terms, Agreement, Signature, Law',
      ],
      correctIndex: 0,
      explanation:
          'TASL = Title, Author, Source, and License.',
    ),
    AssessmentQuestion(
      id: 'pre-6',
      domain: CompetencyDomain.attribution,
      prompt: 'Is writing "Image from Google / Internet" valid Creative Commons attribution?',
      options: [
        'Yes, if the image was free to download',
        'No—you must identify the creator, source, and specific CC license',
        'Yes, for non-profit blogs',
        'Only if you also write "No copyright intended"',
      ],
      correctIndex: 1,
      explanation:
          'Crediting a search engine or generic platform does not satisfy CC attribution requirements.',
    ),

    // Remixing & Compatibility
    AssessmentQuestion(
      id: 'pre-7',
      domain: CompetencyDomain.remixing,
      prompt: 'If you remix a CC BY-SA 4.0 textbook chapter, under what license must you release your remix?',
      options: [
        'All Rights Reserved',
        'CC BY-NC-ND 4.0',
        'CC BY-SA 4.0 (or compatible ShareAlike license)',
        'Any license you prefer',
      ],
      correctIndex: 2,
      explanation:
          'ShareAlike (SA) requires derivative works to be licensed under identical terms.',
    ),
    AssessmentQuestion(
      id: 'pre-8',
      domain: CompetencyDomain.remixing,
      prompt: 'Can an unaltered CC BY-ND essay appear inside a larger magazine anthology alongside CC BY photos?',
      options: [
        'Yes, as a collection where each separate work keeps its own license notice',
        'No, ND works can never appear next to other works',
        'Only if you rewrite the essay first',
        'Only if the magazine is non-commercial',
      ],
      correctIndex: 0,
      explanation:
          'A collection keeps works separate and unaltered, so unaltered ND works may be included.',
    ),

    // Commercial & Legal Compliance
    AssessmentQuestion(
      id: 'pre-9',
      domain: CompetencyDomain.compliance,
      prompt: 'Can a paid commercial mobile app bundle icons licensed under CC BY-NC 4.0 without extra permission?',
      options: [
        'Yes, if the icons are credited in Settings',
        'No—NonCommercial (NC) prohibits commercial usage without separate permission',
        'Yes, if the app has a free trial',
        'Yes, if the developer changes the icon color',
      ],
      correctIndex: 1,
      explanation:
          'NC restricts commercial use; commercial apps need CC BY, CC0, MIT, or direct permission.',
    ),
    AssessmentQuestion(
      id: 'pre-10',
      domain: CompetencyDomain.compliance,
      prompt: 'Does a CC BY 4.0 license automatically give you trademark rights to a company logo appearing in a photo?',
      options: [
        'Yes, all rights in the image are waived',
        'No—trademark, patent, and privacy rights are separate from CC copyright licenses',
        'Yes, for educational apps',
        'Only if you crop out half the logo',
      ],
      correctIndex: 1,
      explanation:
          'Creative Commons licenses cover copyright only, never trademarks or personality/publicity rights.',
    ),
  ];

  static const List<AssessmentQuestion> postTestQuestions = [
    // Copyright & Public Domain
    AssessmentQuestion(
      id: 'post-1',
      domain: CompetencyDomain.copyrightBasics,
      prompt: 'Which tool allows a creator to intentionally dedicate a brand-new dataset to the Public Domain?',
      options: ['CC BY-ND 4.0', 'CC0 1.0', 'CC BY-NC-SA 4.0', 'All Rights Reserved'],
      correctIndex: 1,
      explanation:
          'CC0 waives copyright to the fullest extent permitted by law, placing the work in the public domain.',
    ),
    AssessmentQuestion(
      id: 'post-2',
      domain: CompetencyDomain.copyrightBasics,
      prompt: 'What does copyright legally protect in an original book or app tutorial?',
      options: [
        'Raw facts and underlying mathematical formulas',
        'The specific creative expression, text, and original visuals',
        'Every general idea mentioned in the text',
        'The title of the book only',
      ],
      correctIndex: 1,
      explanation:
          'Copyright protects original creative expression—not raw facts, ideas, or procedures.',
    ),

    // CC License Conditions
    AssessmentQuestion(
      id: 'post-3',
      domain: CompetencyDomain.ccTerms,
      prompt: 'Which of the six standard CC licenses is the MOST restrictive?',
      options: ['CC BY-SA', 'CC BY-ND', 'CC BY-NC-SA', 'CC BY-NC-ND'],
      correctIndex: 3,
      explanation:
          'CC BY-NC-ND allows only verbatim, non-commercial downloading and sharing with credit.',
    ),
    AssessmentQuestion(
      id: 'post-4',
      domain: CompetencyDomain.ccTerms,
      prompt: 'Why do ShareAlike (SA) and NoDerivatives (ND) never appear together in the same CC license?',
      options: [
        'Because SA applies to adaptations, whereas ND forbids distributing adaptations',
        'Because ND is only for music files',
        'Because SA requires paying a license fee',
        'Because they mean the exact same thing',
      ],
      correctIndex: 0,
      explanation:
          'ND prohibits sharing remixes, so a ShareAlike rule for remixes would never trigger.',
    ),

    // TASL Attribution
    AssessmentQuestion(
      id: 'post-5',
      domain: CompetencyDomain.attribution,
      prompt: 'When you crop and recolor a CC BY 4.0 photograph for a blog header, what extra detail must your attribution include?',
      options: [
        'The camera model used by the photographer',
        'An indication that modifications (cropping/recoloring) were made',
        'Your personal phone number',
        'Nothing beyond the file name',
      ],
      correctIndex: 1,
      explanation:
          'CC 4.0 requires indicating whether you modified the licensed material alongside TASL credit.',
    ),
    AssessmentQuestion(
      id: 'post-6',
      domain: CompetencyDomain.attribution,
      prompt: 'A researcher reproduces a chart from a CC BY 4.0 journal article in a thesis. What makes the caption compliant?',
      options: [
        'Listing only the author’s surname and year',
        'Including chart title, authors, journal/DOI source, and CC BY 4.0 license link',
        'Adding "Fair use claimed" without naming the license',
        'Omitting the source URL to keep the caption brief',
      ],
      correctIndex: 1,
      explanation:
          'Full TASL credit—including the CC BY 4.0 license notice—ensures legal compliance.',
    ),

    // Remixing & Compatibility
    AssessmentQuestion(
      id: 'post-7',
      domain: CompetencyDomain.remixing,
      prompt: 'Which combination is INCOMPATIBLE when merging two works into a single remixed adaptation?',
      options: [
        'CC0 + CC BY 4.0',
        'CC BY 4.0 + CC BY-SA 4.0',
        'CC BY-SA 4.0 + CC BY-NC-SA 4.0',
        'CC0 + CC BY-NC 4.0',
      ],
      correctIndex: 2,
      explanation:
          'CC BY-SA requires commercial-friendly ShareAlike output, conflicting with CC BY-NC-SA’s NonCommercial clause.',
    ),
    AssessmentQuestion(
      id: 'post-8',
      domain: CompetencyDomain.remixing,
      prompt: 'You translate a CC BY-NC-SA 4.0 study guide into Hindi for free student distribution. How must you license the translation?',
      options: [
        'CC BY-NC-SA 4.0',
        'CC BY 4.0',
        'All Rights Reserved',
        'CC0 Public Domain',
      ],
      correctIndex: 0,
      explanation:
          'A translation is a derivative work; CC BY-NC-SA requires the derivative to carry the same CC BY-NC-SA 4.0 license.',
    ),

    // Commercial & Legal Compliance
    AssessmentQuestion(
      id: 'post-9',
      domain: CompetencyDomain.compliance,
      prompt: 'Under CC 4.0, if you accidentally omit attribution on a CC BY photo and fix it within 30 days of discovery, what happens?',
      options: [
        'Your rights are permanently revoked forever',
        'Your license rights are automatically reinstated under the 30-day cure period',
        'You must delete your entire website',
        'The work enters the public domain',
      ],
      correctIndex: 1,
      explanation:
          'CC 4.0 includes an automatic 30-day cure provision that restores rights once the error is promptly fixed.',
    ),
    AssessmentQuestion(
      id: 'post-10',
      domain: CompetencyDomain.compliance,
      prompt: 'Which license category does Creative Commons recommend for releasing open-source software code?',
      options: [
        'CC BY-NC-ND 4.0',
        'Dedicated software licenses such as MIT, Apache 2.0, or GPL',
        'CC BY-ND 4.0',
        'No license file at all',
      ],
      correctIndex: 1,
      explanation:
          'Software should use open-source code licenses (MIT, Apache 2.0, GPL) rather than Creative Commons licenses.',
    ),
  ];
}
