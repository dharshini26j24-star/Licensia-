import '../models/learning_module.dart';
import '../models/quiz_models.dart';

/// Supported languages in LICENSIA.
enum AppLanguage {
  english(code: 'en', label: 'English', shortLabel: 'EN'),
  tamil(code: 'ta', label: 'தமிழ்', shortLabel: 'தமிழ்');

  const AppLanguage({
    required this.code,
    required this.label,
    required this.shortLabel,
  });

  final String code;
  final String label;
  final String shortLabel;

  static AppLanguage fromNameOrCode(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    if (v == 'ta' || v == 'tamil' || v == 'தமிழ்') {
      return AppLanguage.tamil;
    }
    return AppLanguage.english;
  }
}

/// Complete English & Tamil translations for navigation, buttons, dashboard,
/// learning modules, lessons, quizzes, profile, and notifications.
class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  bool get isTamil => language == AppLanguage.tamil;

  /// Translates a UI string key into English or Tamil.
  String t(String key) {
    final map = isTamil ? _taStrings : _enStrings;
    return map[key] ?? _enStrings[key] ?? key;
  }

  /// Translates a LearningLevel label.
  String levelLabel(LearningLevel level) {
    if (!isTamil) return level.label;
    return switch (level) {
      LearningLevel.beginner => 'தொடக்கநிலை',
      LearningLevel.intermediate => 'இடைநிலை',
      LearningLevel.advanced => 'மேம்பட்டநிலை',
    };
  }

  /// Translates a QuizQuestionType label.
  String quizTypeLabel(QuizQuestionType type) {
    if (!isTamil) return type.label;
    return switch (type) {
      QuizQuestionType.multipleChoice => 'பல்தேர்வு',
      QuizQuestionType.trueFalse => 'சரி / தவறு',
      QuizQuestionType.scenario => 'சூழல் சார்ந்த',
    };
  }

  /// Translates Quiz filter chip categories.
  String quizFilterLabel(String category) {
    if (!isTamil) return category;
    return switch (category) {
      'All' => 'அனைத்தும்',
      'Multiple Choice' => 'பல்தேர்வு',
      'True / False' => 'சரி / தவறு',
      'Scenario-Based' => 'சூழல் சார்ந்த',
      'Mixed' => 'கலப்பு',
      _ => category,
    };
  }

  /// Localized module title.
  String moduleTitle(LearningModule module) =>
      isTamil ? (_taModuleTitles[module.id] ?? module.title) : module.title;

  /// Localized module subtitle.
  String moduleSubtitle(LearningModule module) => isTamil
      ? (_taModuleSubtitles[module.id] ?? module.subtitle)
      : module.subtitle;

  /// Localized lesson title.
  String lessonTitle(ModuleLesson lesson) =>
      isTamil ? (_taLessonTitles[lesson.id] ?? lesson.title) : lesson.title;

  /// Localized lesson summary.
  String lessonSummary(ModuleLesson lesson) => isTamil
      ? (_taLessonSummaries[lesson.id] ?? lesson.summary)
      : lesson.summary;

  /// Localized lesson key takeaways.
  List<String> lessonTakeaways(ModuleLesson lesson) => isTamil
      ? (_taLessonTakeaways[lesson.id] ?? lesson.keyTakeaways)
      : lesson.keyTakeaways;

  /// Localized lesson example title.
  String lessonExampleTitle(ModuleLesson lesson) => isTamil
      ? (_taLessonExampleTitles[lesson.id] ?? lesson.exampleTitle)
      : lesson.exampleTitle;

  /// Localized lesson example body.
  String lessonExampleBody(ModuleLesson lesson) => isTamil
      ? (_taLessonExampleBodies[lesson.id] ?? lesson.exampleBody)
      : lesson.exampleBody;

  /// Localized lesson pro tip.
  String lessonProTip(ModuleLesson lesson) =>
      isTamil ? (_taLessonProTips[lesson.id] ?? lesson.proTip) : lesson.proTip;

  /// Localized quiz pack title.
  String quizPackTitle(QuizPack pack) =>
      isTamil ? (_taQuizPackTitles[pack.id] ?? pack.title) : pack.title;

  /// Localized quiz pack subtitle.
  String quizPackSubtitle(QuizPack pack) =>
      isTamil ? (_taQuizPackSubtitles[pack.id] ?? pack.subtitle) : pack.subtitle;

  /// Localized quiz difficulty badge.
  String difficultyLabel(String difficulty) {
    if (!isTamil) return difficulty;
    return switch (difficulty) {
      'Beginner' => 'தொடக்கநிலை',
      'Intermediate' => 'இடைநிலை',
      'Advanced' => 'மேம்பட்டநிலை',
      'Adaptive' => 'தனிப்பயன்',
      _ => difficulty,
    };
  }

  /// Localized quiz question prompt.
  String questionPrompt(QuizQuestion q) =>
      isTamil ? (_taQuestionPrompts[q.id] ?? q.prompt) : q.prompt;

  /// Localized quiz question scenario context.
  String? questionScenario(QuizQuestion q) {
    if (q.scenarioContext == null) return null;
    return isTamil
        ? (_taQuestionScenarios[q.id] ?? q.scenarioContext)
        : q.scenarioContext;
  }

  /// Localized quiz question options.
  List<String> questionOptions(QuizQuestion q) =>
      isTamil ? (_taQuestionOptions[q.id] ?? q.options) : q.options;

  /// Localized quiz question explanation.
  String questionExplanation(QuizQuestion q) =>
      isTamil ? (_taQuestionExplanations[q.id] ?? q.explanation) : q.explanation;

  /// Notification when switching languages.
  String languageSwitchedNotice() => isTamil
      ? 'மொழி தமிழாக மாற்றப்பட்டது'
      : 'Language switched to English';

  /// Notification when a lesson is completed or unchecked.
  String lessonCompletionNotice(String title, bool completed) {
    if (isTamil) {
      return completed
          ? '"$title" பாடம் முடிந்ததாக சேமிக்கப்பட்டது!'
          : '"$title" பாடம் முடிவடையாததாக மாற்றப்பட்டது';
    }
    return completed
        ? 'Marked "$title" as completed!'
        : 'Marked "$title" as incomplete';
  }

  /// Notification when a bookmark is saved.
  String bookmarkSavedNotice(String title) => isTamil
      ? '"$title" புக்மார்க்கில் சேமிக்கப்பட்டது'
      : 'Bookmarked "$title"';

  // ---------------------------------------------------------------------------
  // UI & Notification Strings
  // ---------------------------------------------------------------------------
  static const Map<String, String> _enStrings = {
    // Navigation
    'nav_home': 'Home',
    'nav_calculate': 'Calculate',
    'nav_history': 'History',
    'nav_guide': 'Guide',
    'nav_profile': 'Profile',
    'app_tagline': 'License & Compliance Portal',
    'switch_language': 'Switch Language',

    // Welcome Screen
    'welcome_headline': 'Empowering Smart Licensing & Legal Awareness',
    'welcome_body':
        'LICENSIA is a unified Android & Web platform designed to simplify '
            'license management, regulatory compliance, and legal awareness. '
            'Track obligations, understand statutory requirements, and make '
            'informed decisions with clarity.',
    'btn_get_started': 'Get Started',
    'btn_login': 'Login',
    'btn_explore': 'Explore',

    // Dashboard
    'dash_welcome_back': 'WELCOME BACK',
    'dash_hero_title': 'LICENSIA Legal Awareness & Compliance Hub',
    'dash_hero_sub':
        'Explore Creative Commons licenses, track your quiz progress, and stay updated with daily legal tips.',
    'btn_explore_guides': 'Explore Guides',
    'btn_license_calculator': 'License Calculator',
    'sec_quick_nav': 'Quick Navigation',
    'sec_quiz_progress': 'Quiz & Progress Tracking',
    'sec_categories': 'Learning Categories',
    'sec_cc_licenses': 'Creative Commons Licenses',
    'sec_popular_topics': 'Popular Topics',
    'qa_knowledge': 'Knowledge Assistant',
    'qa_recommendations': 'Smart Recommendations',
    'qa_assessments': 'Pre & Post Test',
    'qa_quizzes': 'Interactive Quizzes',
    'qa_modules': 'Learning Modules',
    'qa_guides': 'Learning Guides',
    'qa_examples': 'Real-Life Examples',
    'qa_compare': 'Compare Licenses',
    'qa_calculator': 'Calculator',
    'qa_history': 'Quiz History',
    'qa_profile': 'My Profile',
    'daily_tip_label': 'DAILY LEGAL TIP',
    'overall_curriculum': 'Overall Curriculum Progress',

    // Learning Modules
    'modules_title': 'Learning Modules',
    'modules_eyebrow': 'STRUCTURED CURRICULUM',
    'modules_hero': 'Beginner, Intermediate & Advanced Modules',
    'all_levels': 'All Levels',
    'btn_start_module': 'Start Module',
    'btn_continue_module': 'Continue Module',
    'btn_review_module': 'Review Module',
    'btn_mark_complete': 'Mark Lesson Complete',
    'btn_completed_undo': 'Completed (Tap to Undo)',
    'btn_previous': 'Previous',
    'btn_next_lesson': 'Next Lesson',
    'key_takeaways': 'Key Takeaways',
    'pro_tip_prefix': 'Pro Tip',
    'reset_progress_title': 'Reset Learning Progress?',
    'reset_progress_body':
        'This will clear all completed lessons across Beginner, Intermediate, and Advanced modules.',
    'reset_progress_notice': 'Learning progress reset',
    'btn_cancel': 'Cancel',
    'btn_reset': 'Reset',
    'min_short': 'min',
    'lesson_label': 'Lesson',

    // Quizzes & History
    'quizzes_title': 'Interactive Quizzes',
    'quizzes_eyebrow': 'KNOWLEDGE CHECKS',
    'quizzes_hero': 'Test Your Licensing & Legal Skills',
    'quizzes_hero_sub':
        'Practice with Multiple-Choice, True/False, and Scenario-Based quizzes with automatic scoring, explanations, and answer review.',
    'btn_start_quiz': 'Start Quiz',
    'btn_take_quiz': 'Take Quiz',
    'btn_pre_post': 'Pre / Post Test',
    'btn_check_answer': 'Check Answer',
    'btn_next_question': 'Next Question',
    'btn_view_results': 'View Score & Answer Review',
    'btn_retake_quiz': 'Retake Quiz',
    'btn_back_quizzes': 'Back to Quizzes',
    'quiz_results_title': 'Quiz Results & Answer Review',
    'quiz_passed': 'Great Job! You Passed!',
    'quiz_keep_practicing': 'Keep Practicing!',
    'quiz_correct': 'Correct!',
    'quiz_incorrect': 'Not quite — here is why:',
    'quiz_answer_review': 'Answer Review',
    'quiz_your_answer': 'Your answer',
    'quiz_correct_answer': 'Correct answer',
    'quiz_recent_history': 'Recent Quiz History',
    'quiz_history_title': 'Quiz History',
    'quiz_avg_score': 'Average Score',
    'quiz_taken': 'Quizzes Taken',
    'quiz_completed_count': 'Completed Quizzes',
    'quiz_questions_label': 'Questions',
    'quiz_scenario_badge': 'SCENARIO',
    'quiz_pass_badge': 'Pass',
    'quiz_review_badge': 'Review',
    'quiz_saved_notice': 'Saved to Quiz History',

    // Profile
    'profile_edit': 'Edit Profile',
    'profile_learning_progress': 'Learning Progress',
    'profile_quiz_history': 'Quiz History',
    'profile_bookmarks': 'Bookmarks',
    'profile_account_settings': 'Account Settings',
    'profile_preferred_language': 'Preferred Language',
    'profile_reminders': 'Learning & Renewal Reminders',
    'profile_reminders_sub': 'Receive updates on compliance deadlines and quizzes',
    'profile_manage_details': 'Manage Profile Details',
    'profile_sign_out': 'Sign Out',
    'profile_updated_notice': 'Profile settings updated',
  };

  static const Map<String, String> _taStrings = {
    // Navigation
    'nav_home': 'முகப்பு',
    'nav_calculate': 'கணக்கிடு',
    'nav_history': 'வரலாறு',
    'nav_guide': 'வழிகாட்டி',
    'nav_profile': 'சுயவிவரம்',
    'app_tagline': 'உரிமம் மற்றும் சட்ட விழிப்புணர்வு தளம்',
    'switch_language': 'மொழியை மாற்றுக',

    // Welcome Screen
    'welcome_headline': 'ஸ்மார்ட் உரிமம் மற்றும் சட்ட விழிப்புணர்வு',
    'welcome_body':
        'LICENSIA என்பது உரிம மேலாண்மை, சட்ட இணக்கம் மற்றும் பதிப்புரிமை விழிப்புணர்வை '
            'எளிதாக்கும் ஆண்ட்ராய்டு மற்றும் இணையத் தளமாகும். சட்ட விதிகளை தெளிவாக அறிந்து '
            'சரியான முடிவுகளை எடுங்கள்.',
    'btn_get_started': 'தொடங்குங்கள்',
    'btn_login': 'உள்நுழைக',
    'btn_explore': 'ஆராயுங்கள்',

    // Dashboard
    'dash_welcome_back': 'மீண்டும் வருக',
    'dash_hero_title': 'LICENSIA சட்ட விழிப்புணர்வு மையம்',
    'dash_hero_sub':
        'கிரியேட்டிவ் காமன்ஸ் உரிமங்களை அறிந்து, வினாடி வினா முன்னேற்றத்தை கண்காணித்து, தினசரி சட்ட குறிப்புகளை பெறுங்கள்.',
    'btn_explore_guides': 'வழிகாட்டிகளை காண்க',
    'btn_license_calculator': 'உரிம கணக்கீட்டாளர்',
    'sec_quick_nav': 'விரைவு அணுகல்',
    'sec_quiz_progress': 'வினாடி வினா & முன்னேற்றம்',
    'sec_categories': 'கற்றல் பிரிவுகள்',
    'sec_cc_licenses': 'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள்',
    'sec_popular_topics': 'பிரபலமான தலைப்புகள்',
    'qa_knowledge': 'அறிவுத் தேடல் உதவியாளர்',
    'qa_recommendations': 'ஸ்மார்ட் பரிந்துரைகள்',
    'qa_assessments': 'முன் & பின் தேர்வு',
    'qa_quizzes': 'வினாடி வினா',
    'qa_modules': 'கற்றல் பாடத்தொகுப்புகள்',
    'qa_guides': 'கற்றல் வழிகாட்டி',
    'qa_examples': 'நடைமுறை உதாரணங்கள்',
    'qa_compare': 'உரிம ஒப்பீடு',
    'qa_calculator': 'கணக்கீட்டாளர்',
    'qa_history': 'தேர்வு வரலாறு',
    'qa_profile': 'என் சுயவிவரம்',
    'daily_tip_label': 'தினசரி சட்டக் குறிப்பு',
    'overall_curriculum': 'மொத்த பாடத்திட்ட முன்னேற்றம்',

    // Learning Modules
    'modules_title': 'கற்றல் பாடத்தொகுப்புகள்',
    'modules_eyebrow': 'ஒழுங்கமைக்கப்பட்ட பாடத்திட்டம்',
    'modules_hero': 'தொடக்கநிலை, இடைநிலை & மேம்பட்டநிலை பாடங்கள்',
    'all_levels': 'அனைத்து நிலைகள்',
    'btn_start_module': 'பாடத்தைத் தொடங்கு',
    'btn_continue_module': 'தொடர்ந்து கற்கவும்',
    'btn_review_module': 'மீள்பார்வை செய்',
    'btn_mark_complete': 'பாடம் முடிந்தது எனக் குறி',
    'btn_completed_undo': 'முடிந்தது (மாற்ற அழுத்தவும்)',
    'btn_previous': 'முந்தையது',
    'btn_next_lesson': 'அடுத்த பாடம்',
    'key_takeaways': 'முக்கிய குறிப்புகள்',
    'pro_tip_prefix': 'சிறப்பு குறிப்பு',
    'reset_progress_title': 'கற்றல் முன்னேற்றத்தை மீட்டமைக்கவா?',
    'reset_progress_body':
        'தொடக்கநிலை, இடைநிலை மற்றும் மேம்பட்டநிலை பாடங்களின் நிறைவு பதிவுகள் அனைத்தும் அழிக்கப்படும்.',
    'reset_progress_notice': 'கற்றல் முன்னேற்றம் மீட்டமைக்கப்பட்டது',
    'btn_cancel': 'ரத்து செய்',
    'btn_reset': 'மீட்டமை',
    'min_short': 'நிமிடம்',
    'lesson_label': 'பாடம்',

    // Quizzes & History
    'quizzes_title': 'ஊடாடும் வினாடி வினாக்கள்',
    'quizzes_eyebrow': 'அறிவுச் சோதனை',
    'quizzes_hero': 'உங்கள் உரிம மற்றும் சட்ட அறிவைச் சோதியுங்கள்',
    'quizzes_hero_sub':
        'பல்தேர்வு, சரி/தவறு மற்றும் சூழல் சார்ந்த வினாடி வினாக்களுடன் தானியங்கி மதிப்பெண், விளக்கங்கள் மற்றும் விடை மதிப்பாய்வைப் பெறுங்கள்.',
    'btn_start_quiz': 'தேர்வு தொடங்கு',
    'btn_take_quiz': 'தேர்வு எழுது',
    'btn_pre_post': 'முன் / பின் தேர்வு',
    'btn_check_answer': 'விடையைச் சரிபார்',
    'btn_next_question': 'அடுத்த கேள்வி',
    'btn_view_results': 'மதிப்பெண் & விடை மதிப்பாய்வு',
    'btn_retake_quiz': 'மீண்டும் தேர்வு எழுது',
    'btn_back_quizzes': 'வினாடி வினாக்களுக்குத் திரும்பு',
    'quiz_results_title': 'தேர்வு முடிவுகள் & விடை மதிப்பாய்வு',
    'quiz_passed': 'சிறப்பு! நீங்கள் தேர்ச்சி பெற்றீர்கள்!',
    'quiz_keep_practicing': 'தொடர்ந்து பயிற்சி செய்யுங்கள்!',
    'quiz_correct': 'சரியான விடை!',
    'quiz_incorrect': 'சரியல்ல — இதோ விளக்கம்:',
    'quiz_answer_review': 'விடை மதிப்பாய்வு',
    'quiz_your_answer': 'உங்கள் விடை',
    'quiz_correct_answer': 'சரியான விடை',
    'quiz_recent_history': 'சமீபத்திய தேர்வு வரலாறு',
    'quiz_history_title': 'தேர்வு வரலாறு',
    'quiz_avg_score': 'சராசரி மதிப்பெண்',
    'quiz_taken': 'எழுதிய தேர்வுகள்',
    'quiz_completed_count': 'முடித்த தேர்வுகள்',
    'quiz_questions_label': 'கேள்விகள்',
    'quiz_scenario_badge': 'சூழல்',
    'quiz_pass_badge': 'தேர்ச்சி',
    'quiz_review_badge': 'மீள்பார்வை',
    'quiz_saved_notice': 'தேர்வு வரலாற்றில் சேமிக்கப்பட்டது',

    // Profile
    'profile_edit': 'சுயவிவரம் திருத்து',
    'profile_learning_progress': 'கற்றல் முன்னேற்றம்',
    'profile_quiz_history': 'தேர்வு வரலாறு',
    'profile_bookmarks': 'புக்மார்க்குகள்',
    'profile_account_settings': 'கணக்கு அமைப்புகள்',
    'profile_preferred_language': 'விருப்ப மொழி',
    'profile_reminders': 'கற்றல் & புதுப்பிப்பு நினைவூட்டல்கள்',
    'profile_reminders_sub': 'உரிம காலக்கெடு மற்றும் தேர்வு அறிவிப்புகளைப் பெறுங்கள்',
    'profile_manage_details': 'சுயவிவர விவரங்களை நிர்வகி',
    'profile_sign_out': 'வெளியேறு',
    'profile_updated_notice': 'சுயவிவர அமைப்புகள் புதுப்பிக்கப்பட்டன',
  };

  // ---------------------------------------------------------------------------
  // Tamil Translations for Learning Modules & Lessons
  // ---------------------------------------------------------------------------
  static const Map<String, String> _taModuleTitles = {
    'mod-beg-1': 'பதிப்புரிமை மற்றும் உரிமையாளர் அடிப்படைகள்',
    'mod-beg-2': 'கிரியேட்டிவ் காமன்ஸ் சின்னங்களைப் புரிந்துகொள்ளல்',
    'mod-int-1': 'மறுபயன்பாடு மற்றும் உரிமப் பொருத்தம்',
    'mod-int-2': 'சரியான உரிமத்தைத் தேர்ந்தெடுத்தல்',
    'mod-adv-1': 'வணிக இணக்கம் மற்றும் உரிமத் தணிக்கை',
    'mod-adv-2': 'உரிம மீறல்கள், 30-நாள் திருத்தம் & நவீன ஐபி',
  };

  static const Map<String, String> _taModuleSubtitles = {
    'mod-beg-1': 'தானியங்கி பதிப்புரிமை எவ்வாறு செயல்படுகிறது மற்றும் படைப்பின் உரிமையாளர் யார்.',
    'mod-beg-2': 'BY, SA, NC, ND சின்னங்களை விரைவாகவும் துல்லியமாகவும் அறிதல்.',
    'mod-int-1': 'சட்ட விதிகளை மீறாமல் பல உரிமப் படைப்புகளை இணைத்தல்.',
    'mod-int-2': 'கல்வி, ஊடகம் அல்லது செயலிகளுக்கு ஏற்ற உரிமத்தைத் தேர்வு செய்தல்.',
    'mod-adv-1': 'வணிகம் அல்லாத விதிகள், அறிவிப்புகள் மற்றும் மூன்றாம் தரப்பு தணிக்கை.',
    'mod-adv-2': 'சான்றளிப்பு திருத்தங்கள், 30-நாள் கால அவகாசம் மற்றும் டிஜிட்டல் உரிமைகள்.',
  };

  static const Map<String, String> _taLessonTitles = {
    'beg-1-1': 'பதிப்புரிமை தானாக எவ்வாறு தொடங்குகிறது',
    'beg-1-2': 'பொதுக் களம் vs அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டவை',
    'beg-2-1': 'நான்கு கிரியேட்டிவ் காமன்ஸ் அடிப்படை விதிகள்',
    'beg-2-2': 'சரியான TASL சான்றளிப்பு எழுதுதல்',
    'int-1-1': 'மாற்றியமைக்கப்பட்ட படைப்பு மற்றும் ShareAlike சங்கிலி',
    'int-1-2': 'தொகுப்புகள் vs மாற்றியமைக்கப்பட்ட படைப்புகள்',
    'int-2-1': 'வணிக மற்றும் மாற்ற நோக்கங்களை மதிப்பிடுதல்',
    'int-2-2': 'நியாயமான பயன்பாடு மற்றும் சட்ட விதிவிலக்குகள்',
    'adv-1-1': 'நடைமுறையில் NonCommercial (NC) விதியைப் புரிதல்',
    'adv-1-2': 'செயலிகளுக்கான மூன்றாம் தரப்பு உரிமத் தணிக்கை',
    'adv-2-1': 'CC 4.0 உரிம ரத்து மற்றும் 30-நாள் திருத்தக் காலம்',
    'adv-2-2': 'வணிக முத்திரைகள், தனியுரிமை & ஆளுமை உரிமைகள்',
  };

  static const Map<String, String> _taLessonSummaries = {
    'beg-1-1':
        'புகைப்படங்கள், கட்டுரைகள், இசை, ஓவியங்கள் மற்றும் மென்பொருள் போன்ற அசல் படைப்புகள் உருவாக்கப்பட்ட உடனேயே தானாக பதிப்புரிமை பாதுகாப்பைப் பெறுகின்றன.',
    'beg-1-2':
        'அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டவை, கிரியேட்டிவ் காமன்ஸ் ("சில உரிமைகள் பாதுகாக்கப்பட்டவை"), மற்றும் பொதுக் களம் ("உரிமைகள் இல்லை") ஆகியவற்றுக்கு இடையேயான வேறுபாட்டைக் கற்றுக்கொள்ளுங்கள்.',
    'beg-2-1':
        'ஒவ்வொரு கிரியேட்டிவ் காமன்ஸ் உரிமமும் நான்கு எளிய நிபந்தனைகளால் ஆனது: சான்றளிப்பு (BY), ஒரே உரிமப் பகிர்வு (SA), வணிகமற்றது (NC), மாற்றமற்றது (ND).',
    'beg-2-2':
        'TASL சரிபார்ப்புப் பட்டியலைப் (தலைப்பு, ஆசிரியர், ஆதாரம், உரிமம்) பயன்படுத்தி சட்டப்பூர்வமாக முழுமையான சான்றளிப்பை எழுதுங்கள்.',
    'int-1-1':
        'ஒரு CC படைப்பை மாற்றியமைக்கும்போது, அசல் உரிமத்தின் பொருத்த விதிகளுக்கு ஏற்ப புதிய படைப்பிற்கு உரிமம் வழங்க வேண்டும்.',
    'int-1-2':
        'பல படைப்புகளை மாற்றாமல் ஒன்றாகச் சேர்க்கும் தொகுப்பிற்கும், அவற்றை இணைத்து மாற்றியமைக்கும் புதுப்பிப்பிற்கும் உள்ள வேறுபாட்டை அறிக.',
    'int-2-1':
        'உங்கள் படைப்பை வெளியிடும் முன் அதிகபட்ச பகிர்வு (CC BY), திறந்த தொடர்ச்சி (CC BY-SA), அல்லது வணிக/மாற்றக் கட்டுப்பாடு (NC/ND) எது தேவை என்பதை முடிவு செய்யுங்கள்.',
    'int-2-2':
        'நியாயமான பயன்பாடு (Fair Use / Fair Dealing) போன்ற சட்ட விதிவிலக்குகள் கிரியேட்டிவ் காமன்ஸ் உரிமங்களுடன் எவ்வாறு இணைந்து செயல்படுகின்றன என்பதை அறிக.',
    'adv-1-1':
        'விளம்பர வருவாய் உள்ள இணையதளங்கள், தொண்டு நிறுவனங்கள் மற்றும் செயலிகளில் NonCommercial விதி எவ்வாறு பொருந்தும் என்பதை ஆராயுங்கள்.',
    'adv-1-2':
        'ஆண்ட்ராய்டு APK மற்றும் இணையத் தளங்களில் பயன்படுத்தப்படும் படங்கள், எழுத்துருக்கள் மற்றும் திறந்த மூலத் தொகுப்புகளைத் தொடர்ந்து கண்காணிக்கும் முறையை உருவாக்குங்கள்.',
    'adv-2-1':
        'CC 4.0 உரிமத்தில் தற்செயலாக சான்றளிப்பை மறந்தால் என்ன நடக்கும், 30 நாட்களுக்குள் திருத்தினால் உரிமை எவ்வாறு தானாக மீட்டெடுக்கப்படும் என்பதைக் கற்றுக்கொள்ளுங்கள்.',
    'adv-2-2':
        'வணிக முத்திரைகள், காப்புரிமைகள் மற்றும் புகைப்படங்களில் உள்ள தனிநபர்களின் தனியுரிமை ஆகியவை CC உரிமத்தின் கீழ் வராது என்பதைப் புரிந்துகொள்ளுங்கள்.',
  };

  static const Map<String, List<String>> _taLessonTakeaways = {
    'beg-1-1': [
      'பதிப்புரிமை பெற பதிவு செய்யவோ © குறியீடு போடவோ தேவையில்லை.',
      'பதிப்புரிமை உங்கள் தனித்துவமான வெளிப்பாட்டைப் பாதுகாக்கிறது, பொதுவான கருத்துகளை அல்ல.',
      'இயல்பாக அனைத்து உரிமைகளும் படைப்பாளருக்கே உரியது.',
    ],
    'beg-1-2': [
      'பொதுக் களப் படைப்புகளை யார் வேண்டுமானாலும் இலவசமாக பயன்படுத்தலாம், மாற்றலாம், விற்கலாம்.',
      'CC0 மூலம் படைப்பாளர்கள் தங்கள் படைப்பை பொதுக் களத்திற்கு அர்ப்பணிக்கலாம்.',
      'கிரியேட்டிவ் காமன்ஸ் முன்கூட்டியே தெளிவான பயன்பாட்டு அனுமதிகளை வழங்குகிறது.',
    ],
    'beg-2-1': [
      'ஆறு நிலையான CC உரிமங்களிலும் BY (சான்றளிப்பு) கட்டாயமானது.',
      'NC வணிகப் பயன்பாட்டைத் தடுக்கிறது; ND மாற்றியமைத்த பதிப்புகளைப் பகிர்வதைத் தடுக்கிறது.',
      'SA எந்தவொரு மாற்றத்தையும் அதே உரிமத்தின் கீழ் பகிர வேண்டும் என்கிறது.',
    ],
    'beg-2-2': [
      'Title (தலைப்பு): படைப்பின் பெயரைக் குறிப்பிடவும்.',
      'Author (ஆசிரியர்): படைப்பாளரின் பெயரைச் சரியாகக் குறிப்பிடவும்.',
      'Source & License (ஆதாரம் & உரிமம்): மூல இணைப்பு மற்றும் CC உரிம இணைப்பைச் சேர்க்கவும்.',
    ],
  };

  static const Map<String, String> _taLessonExampleTitles = {
    'beg-1-1': 'வகுப்பறை ஓவிய உதாரணம்',
    'beg-1-2': 'பழமையான இலக்கிய மறுஆக்கம்',
    'beg-2-1': 'CC BY-NC-SA புரிதல்',
    'beg-2-2': 'விளக்கக்காட்சி சான்றளிப்பு',
  };

  static const Map<String, String> _taLessonExampleBodies = {
    'beg-1-1':
        'ஒரு மாணவர் டேப்லெட்டில் புதிய சின்னம் வரைந்தவுடன் அதற்குப் பதிப்புரிமை கிடைக்கும். மற்ற குழுக்கள் அனுமதியின்றி அதை சுவரொட்டிகளில் அச்சிடக் கூடாது.',
    'beg-1-2':
        'பதிப்புரிமை காலாவதியான 19-ஆம் நூற்றாண்டு நாவல் பொதுக் களத்தில் உள்ளதால், அதை மொபைல் விளையாட்டாக இலவசமாக மாற்றியமைக்கலாம்.',
    'beg-2-1':
        'ஒரு பயிற்சித் தாளில் "CC BY-NC-SA" இருந்தால், வணிகமற்ற மாணவர் குழுக்களுக்கு ஆசிரியர் பெயருடன் மாற்றம் செய்து அதே CC BY-NC-SA உரிமத்தில் பகிரலாம்.',
    'beg-2-2':
        '"City Skyline" — N. Rao (OpenPhotos.org), CC BY 4.0 உரிமத்தின் கீழ். விளக்கக்காட்சி பின்னணிக்காக வெட்டப்பட்டது.',
  };

  static const Map<String, String> _taLessonProTips = {
    'beg-1-1': 'உங்கள் படைப்புரிமையை நிரூபிக்க அசல் கோப்புகளை தேதியுடன் சேமித்து வையுங்கள்.',
    'beg-1-2': 'நவீன மொழிபெயர்ப்பு அல்லது அட்டைப்படம் இன்னும் பதிப்புரிமையில் உள்ளதா என சரிபார்க்கவும்.',
    'beg-2-1': 'ND மற்றும் SA ஒரே உரிமத்தில் ஒருபோதும் சேர்ந்து வராது.',
    'beg-2-2': 'படத்தை வெட்டினாலோ மொழிபெயர்த்தாலோ அதை சான்றளிப்பில் கண்டிப்பாகக் குறிப்பிடவும்.',
  };

  // ---------------------------------------------------------------------------
  // Tamil Translations for Quizzes
  // ---------------------------------------------------------------------------
  static const Map<String, String> _taQuizPackTitles = {
    'quiz-mcq': 'கிரியேட்டிவ் காமன்ஸ் அடிப்படைகள்',
    'quiz-tf': 'பதிப்புரிமை & CC கட்டுக்கதைகள்: சரி / தவறு',
    'quiz-scenario': 'நடைமுறை உரிமச் சூழல்கள்',
    'quiz-mixed': 'LICENSIA முழுமையான சவால்',
  };

  static const Map<String, String> _taQuizPackSubtitles = {
    'quiz-mcq': 'CC சின்னங்கள், TASL சான்றளிப்பு மற்றும் அனுமதிகள் பற்றிய அறிவைச் சோதியுங்கள்.',
    'quiz-tf': 'சட்ட உண்மைகளையும் தவறான நம்பிக்கைகளையும் விரைவாகப் பிரித்தறியுங்கள்.',
    'quiz-scenario': 'படைப்பாளர்கள், மாணவர்கள் மற்றும் நிறுவனங்களின் நிஜ சூழல்களில் விதிகளைப் பயன்படுத்துங்கள்.',
    'quiz-mixed': 'பல்தேர்வு, சரி/தவறு மற்றும் சூழல் கேள்விகளின் கலப்புத் தேர்வு.',
  };

  static const Map<String, String> _taQuestionPrompts = {
    'mcq-1': 'ஆறு நிலையான கிரியேட்டிவ் காமன்ஸ் 4.0 உரிமங்களிலும் கட்டாயமாக உள்ள நிபந்தனை எது?',
    'mcq-2': 'கிரியேட்டிவ் காமன்ஸ் சான்றளிப்பில் TASL என்பதன் விரிவாக்கம் என்ன?',
    'mcq-3': 'ஆறு நிலையான உரிமங்களில் மிகவும் தாராளமான (அதிக அனுமதி கொண்ட) உரிமம் எது?',
    'mcq-4': 'பதிப்புரிமையை முழுமையாகத் துறந்து படைப்பை பொதுக் களத்தில் (Public Domain) வழங்கும் கருவி எது?',
    'mcq-5': 'CC 4.0-இல் தற்செயலான சான்றளிப்பு பிழையை எத்தனை நாட்களுக்குள் திருத்தினால் உரிமை தானாக மீட்டெடுக்கப்படும்?',
    'tf-1': 'யூடியூப் விளக்கத்தில் "No copyright intended" என எழுதினால் பதிப்புரிமை மீறலிலிருந்து பாதுகாப்பு கிடைக்கும்.',
    'tf-2': 'அசல் படைப்பு உருவாக்கப்பட்டு பதிவு செய்யப்பட்ட உடனேயே பதிப்புரிமை தானாகத் தொடங்குகிறது.',
    'tf-3': 'ஒரே கிரியேட்டிவ் காமன்ஸ் உரிமத்தில் ShareAlike (SA) மற்றும் NoDerivatives (ND) இரண்டும் சேர்ந்து இருக்கலாம்.',
    'tf-4': 'கிரியேட்டிவ் காமன்ஸ் உரிமம் வழங்கிய பின், ஏற்கனவே பெற்ற பயனர்களின் உரிமையை ரத்து செய்ய முடியாது.',
    'tf-5': 'கிரியேட்டிவ் காமன்ஸ் உரிமங்கள் நிறுவன வணிக முத்திரைகளையும் விளம்பரங்களில் தனிநபர் முகத்தைப் பயன்படுத்தவும் அனுமதிக்கின்றன.',
    'sc-1': 'CC BY-ND 4.0 உரிமத்தின் கீழ் எது சட்டப்பூர்வமாகச் சரியான செயல்?',
    'sc-2': 'தமிழில் மொழிபெயர்க்கப்பட்ட அத்தியாயங்களுக்கு விரிவுரையாளர் எந்த உரிமத்தைப் பயன்படுத்த வேண்டும்?',
    'sc-3': 'கட்டண மொபைல் செயலியை உருவாக்கும் ஸ்டார்ட்அப் நிறுவனம் என்ன செய்ய வேண்டும்?',
    'sc-4': 'பின்வருவனவற்றில் முழுமையான மற்றும் சட்டப்பூர்வமான சான்றளிப்பு எது?',
    'sc-5': 'புதிய Flutter மென்பொருள் தொகுப்பை வெளியிட எது சிறந்த உரிமத் தேர்வு?',
    'mix-1': 'ஒரே மாற்றியமைக்கப்பட்ட படைப்பில் இணைக்க முடியாத (பொருந்தாத) உரிம ஜோடி எது?',
    'mix-2': 'மாற்றப்படாத CC BY-ND கட்டுரையை, தனித்தனி உரிம அறிவிப்புடன் ஒரு தொகுப்பு இதழில் சேர்க்கலாம்.',
    'mix-3': 'ஆய்வுக் கட்டுரையின் வரைபடத்தை ஆய்வறிக்கையில் சேர்க்கும்போது படக் குறிப்பில் என்ன இருக்க வேண்டும்?',
    'mix-4': 'ஆறு நிலையான கிரியேட்டிவ் காமன்ஸ் உரிமங்களில் மிகவும் கட்டுப்பாடான உரிமம் எது?',
  };

  static const Map<String, String> _taQuestionScenarios = {
    'sc-1': 'CC BY-ND 4.0 உரிமம் கொண்ட தகவல் படத்தை உங்கள் சமூக வலைதளப் பக்கத்தில் பகிர விரும்புகிறீர்கள்.',
    'sc-2': 'ஒரு பல்கலைக்கழக விரிவுரையாளர் CC BY-SA 4.0 பாடப்புத்தகத்தின் இரு அத்தியாயங்களைத் தமிழில் மொழிபெயர்த்து உள்ளூர் உதாரணங்களைச் சேர்க்கிறார்.',
    'sc-3': 'ஒரு ஸ்டார்ட்அப் நிறுவனம் கட்டண செயலியில் CC BY-NC 4.0 உரிமம் கொண்ட ஐகான் தொகுப்பைப் பயன்படுத்த விரும்புகிறது.',
    'sc-4': 'ஒரு பயண வலைப்பதிவாளர் Wikimedia Commons-இல் உள்ள CC BY 4.0 புகைப்படத்தை வெட்டி கட்டுரை தலைப்பிற்குப் பயன்படுத்துகிறார்.',
    'sc-5': 'ஒரு மென்பொருள் உருவாக்குநர் மற்றவர்கள் பயன்படுத்த புதிய Flutter தொகுப்பை வெளியிட விரும்புகிறார்.',
    'mix-3': 'ஒரு முதுகலை ஆராய்ச்சியாளர் CC BY 4.0 திறந்த அணுகல் இதழில் உள்ள வரைபடத்தைத் தனது ஆய்வறிக்கையில் சேர்க்கிறார்.',
  };

  static const Map<String, List<String>> _taQuestionOptions = {
    'mcq-1': ['வணிகமற்றது (NC)', 'சான்றளிப்பு (BY)', 'ஒரே உரிமப் பகிர்வு (SA)', 'மாற்றமற்றது (ND)'],
    'mcq-2': [
      'Terms, Access, Sharing, Law',
      'தலைப்பு, ஆசிரியர், ஆதாரம், உரிமம் (Title, Author, Source, License)',
      'Text, Audio, Software, Links',
      'Time, Attribution, Status, Legal',
    ],
    'mcq-3': ['CC BY-NC-ND', 'CC BY-SA', 'CC BY', 'CC BY-ND'],
    'mcq-4': ['CC0', 'CC BY-ND', 'CC BY-NC', 'GPLv3'],
    'mcq-5': ['7 நாட்கள்', '14 நாட்கள்', '30 நாட்கள்', '90 நாட்கள்'],
    'tf-1': ['சரி', 'தவறு'],
    'tf-2': ['சரி', 'தவறு'],
    'tf-3': ['சரி', 'தவறு'],
    'tf-4': ['சரி', 'தவறு'],
    'tf-5': ['சரி', 'தவறு'],
    'sc-1': [
      'கீழ்ப்பகுதியை வெட்டிவிட்டு உங்கள் பக்கத்தின் வாட்டர்மார்க்கைச் சேர்த்துப் பகிர்வது',
      'உரையை வேறு மொழியில் மொழிபெயர்த்துப் பகிர்வது',
      'எந்த மாற்றமும் இன்றி அசல் படத்தைப் பகிர்ந்து TASL சான்றளிப்பு வழங்குவது',
      'மாற்றியமைத்த படத்தை சுவரொட்டியாக விற்பனை செய்வது',
    ],
    'sc-2': [
      'அனைத்து உரிமைகளும் பாதுகாக்கப்பட்டவை',
      'CC BY-NC-ND 4.0',
      'CC BY-SA 4.0 (அல்லது பொருந்தக்கூடிய ShareAlike உரிமம்)',
      'மொழிபெயர்ப்புக்கு உரிமம் தேவையில்லை',
    ],
    'sc-3': [
      'வடிவமைப்பாளர் பெயரைக் குறிப்பிட்டு இலவசமாகப் பயன்படுத்தலாம்',
      'தனி வணிக அனுமதி பெறாமல் பயன்படுத்தக் கூடாது — அல்லது CC BY / MIT / CC0 ஐகான்களைத் தேர்வு செய்யவும்',
      'ஐகான் நிறத்தை மாற்றினால் NC விதி நீங்கிவிடும்',
      'செயலியில் "No copyright intended" என எழுதவும்',
    ],
    'sc-4': [
      'புகைப்படம்: Wikimedia Commons',
      'புகைப்படம்: Arjun V.',
      '"Nilgiri Dawn" — Arjun V. (Wikimedia Commons), CC BY 4.0 — தலைப்பிற்காக வெட்டப்பட்டது',
      'கிரியேட்டிவ் காமன்ஸ் படம்',
    ],
    'sc-5': [
      'MIT, Apache 2.0 அல்லது GPL போன்ற மென்பொருள் திறந்த மூல உரிமத்தைப் பயன்படுத்துவது',
      'CC BY-NC-ND 4.0 உரிமத்தைப் பயன்படுத்துவது',
      'எந்த உரிமக் கோப்பும் இல்லாமல் வெளியிடுவது',
      'CC BY-ND 4.0 உரிமத்தைப் பயன்படுத்துவது',
    ],
    'mix-1': [
      'CC0 மற்றும் CC BY 4.0',
      'CC BY 4.0 மற்றும் CC BY-SA 4.0',
      'CC BY-SA 4.0 மற்றும் CC BY-NC-SA 4.0',
      'CC BY 4.0 மற்றும் CC BY-NC 4.0',
    ],
    'mix-2': ['சரி', 'தவறு'],
    'mix-3': [
      'ஆசிரியரின் கடைசிப் பெயர் மற்றும் ஆண்டு மட்டும்',
      'தலைப்பு, ஆசிரியர்கள், இதழ்/DOI ஆதாரம் மற்றும் CC BY 4.0 உரிமக் குறிப்பு',
      'முதலில் இதழ் ஆசிரியரிடம் எழுத்துப்பூர்வ அனுமதி பெறுதல்',
      'இடத்தைச் சேமிக்க அசல் தலைப்பை நீக்குதல்',
    ],
    'mix-4': ['CC BY-SA', 'CC BY-ND', 'CC BY-NC-SA', 'CC BY-NC-ND'],
  };

  static const Map<String, String> _taQuestionExplanations = {
    'mcq-1': 'ஆறு நிலையான CC உரிமங்களிலும் BY (சான்றளிப்பு) கட்டாயம்—படைப்பாளருக்கு உரிய மரியாதை வழங்க வேண்டும்.',
    'mcq-2': 'TASL என்பது Title (தலைப்பு), Author (ஆசிரியர்), Source (ஆதாரம்), License (உரிமம்) என்பதாகும்.',
    'mcq-3': 'CC BY சான்றளிப்புடன் பகிர்வு, மாற்றம் மற்றும் வணிகப் பயன்பாட்டை அனுமதிக்கிறது.',
    'mcq-4': 'CC0 பதிப்புரிமையைத் துறந்து படைப்பை உலகளாவிய பொதுக் களத்திற்கு அர்ப்பணிக்கிறது.',
    'mcq-5': 'CC 4.0-இல் பிழையைக் கண்டறிந்த 30 நாட்களுக்குள் திருத்தினால் உரிமை தானாக மீட்டெடுக்கப்படும்.',
    'tf-1': 'தவறு. "No copyright intended" என்பதற்கு சட்ட மதிப்பு இல்லை; உரிய உரிமம் அல்லது அனுமதி அவசியம்.',
    'tf-2': 'சரி. படைப்பு உருவாக்கப்பட்ட உடனேயே தானாகப் பதிப்புரிமை தொடங்குகிறது.',
    'tf-3': 'தவறு. ND மாற்றங்களைத் தடுக்கிறது, SA மாற்றங்களுக்குப் பொருந்தும்—எனவே இரண்டும் ஒன்றாக வராது.',
    'tf-4': 'சரி. CC உரிமம் ஏற்கனவே பெற்றவர்களுக்குத் திரும்பப் பெற முடியாதது.',
    'tf-5': 'தவறு. CC உரிமம் பதிப்புரிமையை மட்டுமே உள்ளடக்கும்; வணிக முத்திரை அல்லது தனியுரிமையை அல்ல.',
    'sc-1': 'ND (NoDerivatives) மாற்றப்பட்ட பதிப்புகளைப் பகிர்வதைத் தடுக்கிறது; அசலை மாற்றாமல் TASL சான்றளிப்புடன் பகிர வேண்டும்.',
    'sc-2': 'மொழிபெயர்ப்பு ஒரு மாற்றியமைக்கப்பட்ட படைப்பு; ShareAlike விதியின்படி அதை CC BY-SA 4.0-இல் வெளியிட வேண்டும்.',
    'sc-3': 'NC வணிகப் பயன்பாட்டைத் தடுக்கிறது; எனவே வணிக அனுமதி பெற வேண்டும் அல்லது CC BY / MIT / CC0 பயன்படுத்த வேண்டும்.',
    'sc-4': 'முழுமையான CC BY சான்றளிப்பில் TASL மற்றும் செய்த மாற்றம் (வெட்டப்பட்டது) ஆகியவை இடம்பெற வேண்டும்.',
    'sc-5': 'மென்பொருள் குறியீட்டிற்கு MIT, Apache 2.0 அல்லது GPL போன்ற பிரத்யேக உரிமங்களே சிறந்தது.',
    'mix-1': 'CC BY-SA வணிக ரீதியாகப் பகிர அனுமதிக்கிறது; CC BY-NC-SA வணிகத்தைத் தடுக்கிறது—எனவே இரண்டும் பொருந்தாது.',
    'mix-2': 'சரி. தொகுப்பில் ஒவ்வொரு படைப்பும் தனித்தனியாக மாற்றமின்றி இருப்பதால் ND கட்டுரையைச் சேர்க்கலாம்.',
    'mix-3': 'CC BY 4.0-இல் அனுமதியின்றி மறுபயன்பாடு செய்யலாம், ஆனால் முழு TASL மற்றும் உரிமக் குறிப்பு அவசியம்.',
    'mix-4': 'CC BY-NC-ND மிகவும் கட்டுப்பாடானது—வணிகமற்ற முறையில் மாற்றமின்றி மட்டுமே பகிர முடியும்.',
  };
}
