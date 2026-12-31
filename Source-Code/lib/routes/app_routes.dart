import 'package:material_ui/material_ui.dart';

import '../screens/accessibility_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/assessment_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/bookmarks_notes_screen.dart';
import '../screens/calculator_screen.dart';
import '../screens/cc_introduction_screen.dart';
import '../screens/cc_licenses_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/history_screen.dart';
import '../screens/knowledge_search_screen.dart';
import '../screens/learning_modules_screen.dart';
import '../screens/license_comparison_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/offline_learning_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/real_life_examples_screen.dart';
import '../screens/recommendations_screen.dart';
import '../screens/welcome_screen.dart';

/// Centralized named route definitions and generator for LICENSIA.
class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String welcome = '/welcome';
  static const String auth = '/auth';
  static const String dashboard = '/dashboard';
  static const String calculator = '/calculator';
  static const String history = '/history';
  static const String guide = '/guide';
  static const String ccIntro = '/cc-intro';
  static const String ccLicenses = '/cc-licenses';
  static const String licenseComparison = '/license-comparison';
  static const String realLifeExamples = '/real-life-examples';
  static const String learningModules = '/learning-modules';
  static const String quiz = '/quiz';
  static const String assessments = '/assessments';
  static const String recommendations = '/recommendations';
  static const String knowledgeSearch = '/knowledge-search';
  static const String accessibility = '/accessibility';
  static const String offlineLearning = '/offline-learning';
  static const String bookmarksNotes = '/bookmarks-notes';
  static const String notifications = '/notifications';
  static const String admin = '/admin';
  static const String analytics = '/analytics';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WelcomeScreen(),
        );
      case auth:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthScreen(),
        );
      case dashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DashboardScreen(onCalculate: () {}),
        );
      case calculator:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CalculatorScreen(),
        );
      case history:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HistoryScreen(),
        );
      case guide:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const GuideScreen(),
        );
      case ccIntro:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CreativeCommonsIntroScreen(),
        );
      case ccLicenses:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CcLicensesScreen(),
        );
      case licenseComparison:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LicenseComparisonScreen(),
        );
      case realLifeExamples:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RealLifeExamplesScreen(),
        );
      case learningModules:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LearningModulesScreen(),
        );
      case quiz:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const QuizHubScreen(),
        );
      case assessments:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AssessmentHubScreen(),
        );
      case recommendations:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RecommendationsScreen(),
        );
      case knowledgeSearch:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const KnowledgeSearchScreen(),
        );
      case accessibility:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AccessibilityScreen(),
        );
      case offlineLearning:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OfflineLearningScreen(),
        );
      case bookmarksNotes:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const BookmarksNotesScreen(),
        );
      case notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NotificationsScreen(),
        );
      case admin:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AdminDashboardScreen(),
        );
      case analytics:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AnalyticsScreen(),
        );
      case profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DashboardScreen(onCalculate: () {}),
        );
    }
  }
}
