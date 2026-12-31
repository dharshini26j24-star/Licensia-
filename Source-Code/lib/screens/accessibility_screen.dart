import 'package:material_ui/material_ui.dart';

import '../core/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/accessibility_service.dart';
import '../services/locale_service.dart';
import '../services/voice_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/speak_button.dart';

/// Voice & Accessibility Centre providing Text-to-Speech controls,
/// adjustable font sizes, WCAG high-contrast color mode, screen-reader
/// semantics, and voice-friendly command navigation.
class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});

  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  final TextEditingController _commandController = TextEditingController();
  String? _commandFeedback;

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  Future<void> _executeVoiceCommand(String raw) async {
    final cmd = raw.trim().toLowerCase();
    if (cmd.isEmpty) return;

    final voice = VoiceService.instance;
    final a11y = AccessibilityService.instance;

    String feedback;
    String? routeToOpen;

    if (cmd.contains('quiz') || cmd.contains('வினாடி')) {
      routeToOpen = AppRoutes.quiz;
      feedback = 'Opening Interactive Quizzes';
    } else if (cmd.contains('module') || cmd.contains('lesson') || cmd.contains('பாடம்')) {
      routeToOpen = AppRoutes.learningModules;
      feedback = 'Opening Learning Modules';
    } else if (cmd.contains('pre') || cmd.contains('post') || cmd.contains('assess')) {
      routeToOpen = AppRoutes.assessments;
      feedback = 'Opening Pre-Test and Post-Test Assessments';
    } else if (cmd.contains('recommend') || cmd.contains('smart')) {
      routeToOpen = AppRoutes.recommendations;
      feedback = 'Opening Smart Recommendations';
    } else if (cmd.contains('search') || cmd.contains('knowledge') || cmd.contains('தேடல்')) {
      routeToOpen = AppRoutes.knowledgeSearch;
      feedback = 'Opening Knowledge Search Assistant';
    } else if (cmd.contains('compare') || cmd.contains('table') || cmd.contains('ஒப்பீடு')) {
      routeToOpen = AppRoutes.licenseComparison;
      feedback = 'Opening License Comparison Table';
    } else if (cmd.contains('example') || cmd.contains('real')) {
      routeToOpen = AppRoutes.realLifeExamples;
      feedback = 'Opening Real-Life Licensing Examples';
    } else if (cmd.contains('tamil') || cmd.contains('தமிழ்')) {
      await LocaleService.instance.setLanguage(AppLanguage.tamil);
      feedback = 'மொழி தமிழாக மாற்றப்பட்டது';
    } else if (cmd.contains('english')) {
      await LocaleService.instance.setLanguage(AppLanguage.english);
      feedback = 'Language switched to English';
    } else if (cmd.contains('large') || cmd.contains('bigger') || cmd.contains('zoom')) {
      await a11y.setFontScale((a11y.fontScale + 0.15).clamp(0.85, 1.5));
      feedback = 'Increased text size to ${(a11y.fontScale * 100).round()}%';
    } else if (cmd.contains('small') || cmd.contains('reset')) {
      await a11y.setFontScale(1.0);
      feedback = 'Reset text size to 100%';
    } else if (cmd.contains('contrast')) {
      await a11y.setHighContrast(!a11y.highContrast);
      feedback = a11y.highContrast
          ? 'High contrast mode enabled'
          : 'High contrast mode disabled';
    } else {
      feedback =
          'Command not recognized. Try "open quiz", "learning modules", "search", "tamil", "larger text", or "high contrast".';
    }

    setState(() => _commandFeedback = feedback);
    await voice.speak(feedback, id: 'voice-cmd-feedback');

    if (routeToOpen != null && mounted) {
      await Navigator.of(context).pushNamed(routeToOpen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        AccessibilityService.instance,
        LocaleService.instance,
        VoiceService.instance,
      ]),
      builder: (context, _) {
        final a11y = AccessibilityService.instance;
        final isTamil = LocaleService.instance.isTamil;
        final fontPercent = (a11y.fontScale * 100).round();

        final sampleText = isTamil
            ? 'LICENSIA சட்ட விழிப்புணர்வு தளம். குரல் வாசிப்பு, எழுத்து அளவு மாற்றம் மற்றும் உயர் மாறுபாட்டு வண்ணங்கள் இயக்கப்பட்டுள்ளன.'
            : 'Welcome to LICENSIA Voice and Accessibility. Text-to-speech, adjustable font sizes, and high-contrast colors are ready to assist you.';

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isTamil ? 'குரல் & அணுகல்தன்மை' : 'Voice & Accessibility',
            ),
            actions: [
              const LanguageSwitcher(),
              Semantics(
                button: true,
                label: 'Reset accessibility defaults',
                child: IconButton(
                  tooltip: 'Reset defaults',
                  onPressed: () async {
                    await a11y.resetDefaults();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isTamil
                              ? 'அணுகல்தன்மை அமைப்புகள் மீட்டமைக்கப்பட்டன'
                              : 'Accessibility settings reset to defaults',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.restart_alt_rounded),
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
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero Banner
                        Semantics(
                          header: true,
                          label: 'Voice and Accessibility Controls',
                          child: Container(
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
                                Text(
                                  isTamil
                                      ? 'அனைவருக்கும் எளிமையான கற்றல்'
                                      : 'INCLUSIVE DESIGN & VOICE SUPPORT',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isTamil
                                      ? 'குரல் வாசிப்பு & அணுகல்தன்மை அமைப்புகள்'
                                      : 'Voice, Screen-Reader & Visual Accessibility',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isTamil
                                      ? 'எழுத்து அளவை மாற்றுங்கள், உயர் மாறுபாட்டை இயக்குங்கள், பாடங்களை ஒலித்து கேளுங்கள்.'
                                      : 'Customize text size, enable WCAG high-contrast colors, listen with text-to-speech, and navigate with voice-friendly commands.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Text-to-Speech Card
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.record_voice_over_rounded,
                                      color: colors.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isTamil
                                          ? 'உரையிலிருந்து பேச்சு (Text-to-Speech)'
                                          : 'Text-to-Speech (Read Aloud)',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isTamil
                                    ? 'பாடங்கள், விடைகள் மற்றும் வழிகாட்டிகளை தமிழ் அல்லது ஆங்கிலத்தில் ஒலித்து கேளுங்கள்.'
                                    : 'Listen to lessons, legal terms, and explanations read aloud in English or Tamil.',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isTamil ? 'பேச்சு வேகம்' : 'Speech Speed',
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  Text(
                                    '${(a11y.speechRate * 2).toStringAsFixed(1)}x',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              Semantics(
                                label: 'Adjust speech speed',
                                child: Slider(
                                  value: a11y.speechRate,
                                  min: 0.25,
                                  max: 0.85,
                                  divisions: 6,
                                  onChanged: a11y.setSpeechRate,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  SpeakButton(
                                    text: sampleText,
                                    id: 'a11y-sample',
                                  ),
                                  if (VoiceService.instance.isSpeaking)
                                    FilledButton.tonalIcon(
                                      onPressed: VoiceService.instance.stop,
                                      icon: const Icon(Icons.stop_rounded),
                                      label: Text(isTamil ? 'நிறுத்து' : 'Stop'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Adjustable Font Size Card
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.format_size_rounded,
                                      color: colors.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isTamil
                                          ? 'எழுத்து அளவு'
                                          : 'Adjustable Font Size',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text('$fontPercent%'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Semantics(
                                label: 'Adjust application font size',
                                child: Slider(
                                  value: a11y.fontScale,
                                  min: 0.85,
                                  max: 1.50,
                                  divisions: 13,
                                  label: '$fontPercent%',
                                  onChanged: a11y.setFontScale,
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ChoiceChip(
                                    label: const Text('85%'),
                                    selected: (a11y.fontScale - 0.85).abs() < 0.03,
                                    onSelected: (_) => a11y.setFontScale(0.85),
                                  ),
                                  ChoiceChip(
                                    label: const Text('100%'),
                                    selected: (a11y.fontScale - 1.0).abs() < 0.03,
                                    onSelected: (_) => a11y.setFontScale(1.0),
                                  ),
                                  ChoiceChip(
                                    label: const Text('120%'),
                                    selected: (a11y.fontScale - 1.2).abs() < 0.03,
                                    onSelected: (_) => a11y.setFontScale(1.2),
                                  ),
                                  ChoiceChip(
                                    label: const Text('140%'),
                                    selected: (a11y.fontScale - 1.4).abs() < 0.03,
                                    onSelected: (_) => a11y.setFontScale(1.4),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  sampleText,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // High Contrast & Screen-Reader Toggles
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.contrast_rounded,
                                      color: colors.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isTamil
                                          ? 'வண்ண மாறுபாடு & திரை வாசிப்பான்'
                                          : 'Contrast & Screen-Reader Support',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                secondary: const Icon(Icons.visibility_outlined),
                                title: Text(
                                  isTamil
                                      ? 'உயர் மாறுபாடு வண்ணப் பயன்முறை (WCAG AAA)'
                                      : 'High-Contrast Accessible Colors (WCAG AAA)',
                                ),
                                subtitle: Text(
                                  isTamil
                                      ? 'தெளிவான வாசிப்பிற்கு அடர் எழுத்துகள் மற்றும் வலுவான விளிம்புகள்.'
                                      : 'Stronger borders and maximum text contrast across all screens.',
                                ),
                                value: a11y.highContrast,
                                onChanged: a11y.setHighContrast,
                              ),
                              const Divider(height: 1),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                secondary:
                                    const Icon(Icons.spatial_audio_off_outlined),
                                title: Text(
                                  isTamil
                                      ? 'குரல் வழிசெலுத்தல் அறிவிப்புகள்'
                                      : 'Voice Navigation Announcements',
                                ),
                                subtitle: Text(
                                  isTamil
                                      ? 'பக்கங்களை மாற்றும்போது பெயரை ஒலித்து அறிவிக்கும்.'
                                      : 'Announces screens and tabs aloud for TalkBack, VoiceOver, and voice users.',
                                ),
                                value: a11y.voiceNavigationEnabled,
                                onChanged: a11y.setVoiceNavigationEnabled,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Voice-Friendly Navigation & Command Runner
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.assistant_navigation,
                                      color: colors.primary),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      isTamil
                                          ? 'குரல் நட்பு வழிசெலுத்தல்'
                                          : 'Voice-Friendly Navigation',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isTamil
                                    ? 'கட்டளையை உள்ளிடவும் அல்லது கீழே உள்ள பெரிய பொத்தான்களைத் தட்டவும் (எ.கா. "open quiz", "modules", "tamil", "high contrast").'
                                    : 'Dictate via keyboard mic or type a command (e.g. "open quiz", "modules", "search", "tamil", "larger text", "high contrast"), or tap a large voice-labeled shortcut below.',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _commandController,
                                      onSubmitted: _executeVoiceCommand,
                                      decoration: InputDecoration(
                                        hintText: isTamil
                                            ? 'கட்டளையை உள்ளிடவும் (எ.கா. open quiz)...'
                                            : 'Try "open quiz", "modules", "high contrast"...',
                                        prefixIcon:
                                            const Icon(Icons.mic_none_rounded),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  FilledButton(
                                    onPressed: () => _executeVoiceCommand(
                                      _commandController.text,
                                    ),
                                    child: Text(isTamil ? 'இயக்கு' : 'Run'),
                                  ),
                                ],
                              ),
                              if (_commandFeedback != null) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _commandFeedback!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _VoiceShortcutButton(
                                    label: isTamil
                                        ? 'கற்றல் பாடத்தொகுப்புகள்'
                                        : 'Learning Modules',
                                    icon: Icons.school_outlined,
                                    onPressed: () =>
                                        _executeVoiceCommand('modules'),
                                  ),
                                  _VoiceShortcutButton(
                                    label: isTamil
                                        ? 'வினாடி வினா'
                                        : 'Interactive Quizzes',
                                    icon: Icons.quiz_outlined,
                                    onPressed: () =>
                                        _executeVoiceCommand('quiz'),
                                  ),
                                  _VoiceShortcutButton(
                                    label: isTamil
                                        ? 'முன் & பின் தேர்வு'
                                        : 'Pre & Post Test',
                                    icon: Icons.assessment_outlined,
                                    onPressed: () =>
                                        _executeVoiceCommand('pre test'),
                                  ),
                                  _VoiceShortcutButton(
                                    label: isTamil
                                        ? 'அறிவுத் தேடல்'
                                        : 'Knowledge Search',
                                    icon: Icons.manage_search_rounded,
                                    onPressed: () =>
                                        _executeVoiceCommand('search'),
                                  ),
                                  _VoiceShortcutButton(
                                    label: isTamil
                                        ? 'உரிம ஒப்பீடு'
                                        : 'Compare Licenses',
                                    icon: Icons.table_chart_outlined,
                                    onPressed: () =>
                                        _executeVoiceCommand('compare'),
                                  ),
                                ],
                              ),
                            ],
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
      },
    );
  }
}

class _VoiceShortcutButton extends StatelessWidget {
  const _VoiceShortcutButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Navigate to $label',
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
