import 'package:material_ui/material_ui.dart';

/// Type of interactive quiz question supported in LICENSIA.
enum QuizQuestionType {
  multipleChoice(
    label: 'Multiple Choice',
    icon: Icons.list_alt_rounded,
    color: Color(0xFF1565C0),
  ),
  trueFalse(
    label: 'True / False',
    icon: Icons.flaky_rounded,
    color: Color(0xFF0D9488),
  ),
  scenario(
    label: 'Scenario-Based',
    icon: Icons.cases_outlined,
    color: Color(0xFF4F46E5),
  );

  const QuizQuestionType({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

/// A single quiz question with options, correct answer index, and explanation.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.scenarioContext,
  });

  final String id;
  final QuizQuestionType type;
  final String prompt;
  final String? scenarioContext;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// A themed collection of quiz questions.
class QuizPack {
  const QuizPack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.accent,
    required this.icon,
    required this.questions,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String difficulty;
  final Color accent;
  final IconData icon;
  final List<QuizQuestion> questions;
}

/// Curated Multiple-Choice, True/False, Scenario-Based, and Mixed quiz packs.
abstract final class QuizCatalog {
  static const List<String> filterCategories = [
    'All',
    'Multiple Choice',
    'True / False',
    'Scenario-Based',
    'Mixed',
  ];

  static const List<QuizPack> packs = [
    QuizPack(
      id: 'quiz-mcq',
      title: 'Creative Commons Fundamentals',
      subtitle: 'Test your knowledge of CC badges, TASL credit, and permissions.',
      category: 'Multiple Choice',
      difficulty: 'Beginner',
      accent: Color(0xFF1565C0),
      icon: Icons.list_alt_rounded,
      questions: [
        QuizQuestion(
          id: 'mcq-1',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which element is required in ALL six standard Creative Commons 4.0 licenses?',
          options: [
            'NonCommercial (NC)',
            'Attribution (BY)',
            'ShareAlike (SA)',
            'NoDerivatives (ND)',
          ],
          correctIndex: 1,
          explanation:
              'Every one of the six standard CC licenses includes Attribution (BY), meaning you must credit the creator.',
        ),
        QuizQuestion(
          id: 'mcq-2',
          type: QuizQuestionType.multipleChoice,
          prompt: 'What does the acronym TASL stand for in Creative Commons attribution?',
          options: [
            'Terms, Access, Sharing, Law',
            'Title, Author, Source, License',
            'Text, Audio, Software, Links',
            'Time, Attribution, Status, Legal',
          ],
          correctIndex: 1,
          explanation:
              'TASL stands for Title, Author, Source, and License—the gold-standard checklist for writing compliant CC attribution.',
        ),
        QuizQuestion(
          id: 'mcq-3',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which Creative Commons license is the MOST permissive of the six standard licenses?',
          options: [
            'CC BY-NC-ND',
            'CC BY-SA',
            'CC BY',
            'CC BY-ND',
          ],
          correctIndex: 2,
          explanation:
              'CC BY allows sharing, remixing, and commercial reuse with only attribution required.',
        ),
        QuizQuestion(
          id: 'mcq-4',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which tool allows a creator to waive all copyright and dedicate a work to the Public Domain?',
          options: [
            'CC0',
            'CC BY-ND',
            'CC BY-NC',
            'GPLv3',
          ],
          correctIndex: 0,
          explanation:
              'CC0 (Creative Commons Zero) is a public domain dedication tool that waives copyright restrictions worldwide to the fullest extent allowed by law.',
        ),
        QuizQuestion(
          id: 'mcq-5',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Under CC 4.0, how long do you have to fix an accidental attribution violation after discovering it for your rights to reinstate automatically?',
          options: [
            '7 days',
            '14 days',
            '30 days',
            '90 days',
          ],
          correctIndex: 2,
          explanation:
              'Creative Commons 4.0 introduced an automatic 30-day cure period—if you correct the violation within 30 days of discovery, your license is reinstated.',
        ),
      ],
    ),
    QuizPack(
      id: 'quiz-tf',
      title: 'Copyright & CC Myths: True or False',
      subtitle: 'Quickly separate legal facts from common online misconceptions.',
      category: 'True / False',
      difficulty: 'Beginner',
      accent: Color(0xFF0D9488),
      icon: Icons.flaky_rounded,
      questions: [
        QuizQuestion(
          id: 'tf-1',
          type: QuizQuestionType.trueFalse,
          prompt: 'Writing "No copyright intended" in a YouTube description protects you from copyright infringement.',
          options: ['True', 'False'],
          correctIndex: 1,
          explanation:
              'False. Disclaimers like "No copyright intended" have zero legal effect; you still need permission, a valid license, or a statutory exception.',
        ),
        QuizQuestion(
          id: 'tf-2',
          type: QuizQuestionType.trueFalse,
          prompt: 'Copyright protection begins automatically as soon as an original work is fixed in tangible or digital form.',
          options: ['True', 'False'],
          correctIndex: 0,
          explanation:
              'True. Under international copyright treaties (Berne Convention), registration or a © symbol is not required for copyright to exist.',
        ),
        QuizQuestion(
          id: 'tf-3',
          type: QuizQuestionType.trueFalse,
          prompt: 'A Creative Commons license can include both ShareAlike (SA) and NoDerivatives (ND) at the same time.',
          options: ['True', 'False'],
          correctIndex: 1,
          explanation:
              'False. ND prohibits distributing adaptations, while SA only applies to adaptations—so they are mutually exclusive.',
        ),
        QuizQuestion(
          id: 'tf-4',
          type: QuizQuestionType.trueFalse,
          prompt: 'Once you release a work under a Creative Commons license, you can still stop distributing it yourself, though existing users keep their license.',
          options: ['True', 'False'],
          correctIndex: 0,
          explanation:
              'True. CC licenses are irrevocable for anyone who already received the work under that license, though the author may stop offering it to new recipients.',
        ),
        QuizQuestion(
          id: 'tf-5',
          type: QuizQuestionType.trueFalse,
          prompt: 'Creative Commons licenses also automatically grant you permission to use company trademarks and people’s likenesses in ads.',
          options: ['True', 'False'],
          correctIndex: 1,
          explanation:
              'False. CC licenses only cover copyright (and related database rights)—they do not cover trademarks, patents, or privacy/publicity rights.',
        ),
      ],
    ),
    QuizPack(
      id: 'quiz-scenario',
      title: 'Real-World Licensing Scenarios',
      subtitle: 'Apply legal rules to realistic creator, student, and startup cases.',
      category: 'Scenario-Based',
      difficulty: 'Intermediate',
      accent: Color(0xFF4F46E5),
      icon: Icons.cases_outlined,
      questions: [
        QuizQuestion(
          id: 'sc-1',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'You find an infographic licensed under CC BY-ND 4.0 and want to repost it on your civic Instagram page.',
          prompt: 'Which action is legally compliant under CC BY-ND 4.0?',
          options: [
            'Crop out the bottom footer and add your page watermark before posting',
            'Translate the text into another language and post the edited version',
            'Repost the exact unaltered infographic and credit the creator with TASL',
            'Sell printed posters of an edited version with credit',
          ],
          correctIndex: 2,
          explanation:
              'ND (NoDerivatives) forbids sharing modified, cropped, or translated versions. You may only share the verbatim original with full credit.',
        ),
        QuizQuestion(
          id: 'sc-2',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'A university lecturer translates two chapters of a CC BY-SA 4.0 open textbook into Tamil and adds local case studies.',
          prompt: 'What license must the lecturer apply to the translated chapters?',
          options: [
            'All Rights Reserved',
            'CC BY-NC-ND 4.0',
            'CC BY-SA 4.0 (or a compatible ShareAlike version)',
            'No license is needed for translations',
          ],
          correctIndex: 2,
          explanation:
              'A translation is a derivative work. Because the source uses ShareAlike (SA), the adapted version must also be licensed under CC BY-SA 4.0.',
        ),
        QuizQuestion(
          id: 'sc-3',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'A startup is launching a paid mobile app and wants to use an icon pack licensed under CC BY-NC 4.0.',
          prompt: 'What should the startup do?',
          options: [
            'Use the icons freely as long as they credit the designer',
            'Do not use them unless the designer grants separate commercial permission—or choose a CC BY / MIT / CC0 icon pack',
            'Recolor the icons so the NC clause no longer applies',
            'Include "No copyright intended" in the app footer',
          ],
          correctIndex: 1,
          explanation:
              'NC (NonCommercial) prohibits commercial use. The startup must either obtain a separate commercial license from the creator or pick a commercially permitted asset.',
        ),
        QuizQuestion(
          id: 'sc-4',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'A travel blogger crops a CC BY 4.0 photograph from Wikimedia Commons to fit a monetized article header.',
          prompt: 'Which attribution is complete and compliant?',
          options: [
            'Photo via Wikimedia Commons',
            'Photo by Arjun V.',
            '"Nilgiri Dawn" by Arjun V. (Wikimedia Commons), CC BY 4.0 — cropped for header',
            'Creative Commons image (modified)',
          ],
          correctIndex: 2,
          explanation:
              'Compliant CC BY attribution includes Title, Author, Source, License (TASL), and indicates that modifications (cropping) were made.',
        ),
        QuizQuestion(
          id: 'sc-5',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'A developer wants to release a brand-new Flutter software package so other developers can use it in apps.',
          prompt: 'Which license choice best follows Creative Commons guidance?',
          options: [
            'Use a dedicated open-source software license like MIT, Apache 2.0, or GPL',
            'Use CC BY-NC-ND 4.0 for source code',
            'Leave the repository without any license file',
            'Use CC BY-ND 4.0 so nobody can compile it',
          ],
          correctIndex: 0,
          explanation:
              'Creative Commons explicitly recommends dedicated open-source software licenses (MIT, Apache 2.0, GPL) for code because CC licenses do not address patents or source/binary distribution.',
        ),
      ],
    ),
    QuizPack(
      id: 'quiz-mixed',
      title: 'LICENSIA Comprehensive Challenge',
      subtitle: 'A mixed assessment combining MCQ, True/False, and Scenarios.',
      category: 'Mixed',
      difficulty: 'Advanced',
      accent: Color(0xFFD97706),
      icon: Icons.emoji_events_outlined,
      questions: [
        QuizQuestion(
          id: 'mix-1',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which pair of licenses is INCOMPATIBLE when remixing two works into a single derivative?',
          options: [
            'CC0 and CC BY 4.0',
            'CC BY 4.0 and CC BY-SA 4.0',
            'CC BY-SA 4.0 and CC BY-NC-SA 4.0',
            'CC BY 4.0 and CC BY-NC 4.0',
          ],
          correctIndex: 2,
          explanation:
              'CC BY-SA requires remixes to remain commercially usable under CC BY-SA, while CC BY-NC-SA forbids commercial use—so they cannot be combined in a single adaptation.',
        ),
        QuizQuestion(
          id: 'mix-2',
          type: QuizQuestionType.trueFalse,
          prompt: 'An unaltered CC BY-ND essay can be included inside a larger curated anthology magazine alongside CC BY photos, if each work keeps its own license notice.',
          options: ['True', 'False'],
          correctIndex: 0,
          explanation:
              'True. A collection keeps each work separate and unmodified, which is allowed even for ND works as long as attribution is preserved.',
        ),
        QuizQuestion(
          id: 'mix-3',
          type: QuizQuestionType.scenario,
          scenarioContext:
              'A graduate researcher reproduces a chart from a CC BY 4.0 open-access paper inside a conference presentation and thesis.',
          prompt: 'What is required in the figure caption?',
          options: [
            'Only the author’s last name and year',
            'Title, authors, journal/DOI source, and CC BY 4.0 license reference',
            'Written permission from the journal editor first',
            'Removing the original title to save slide space',
          ],
          correctIndex: 1,
          explanation:
              'CC BY 4.0 allows academic and commercial reproduction without prior permission, provided full TASL attribution (including the CC license) is included.',
        ),
        QuizQuestion(
          id: 'mix-4',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which of the following is the MOST restrictive of the six standard Creative Commons licenses?',
          options: [
            'CC BY-SA',
            'CC BY-ND',
            'CC BY-NC-SA',
            'CC BY-NC-ND',
          ],
          correctIndex: 3,
          explanation:
              'CC BY-NC-ND permits only verbatim, non-commercial downloading and sharing with credit.',
        ),
      ],
    ),
  ];
}
