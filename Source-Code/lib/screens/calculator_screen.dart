import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../models/user_profile.dart';
import '../services/locale_service.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Interactive LICENSIA License Chooser & TASL Attribution Calculator.
/// Helps creators select the ideal Creative Commons 4.0 license and generate
/// ready-to-paste TASL attribution notices.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  bool _allowCommercial = true;
  bool _allowAdaptations = true;
  bool _requireShareAlike = false;

  final _titleController = TextEditingController(text: 'Digital Rights Guide');
  final _authorController = TextEditingController(text: 'Priya Nair');
  final _sourceController =
      TextEditingController(text: 'https://licensia.app/resources');
  final _changesController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _sourceController.dispose();
    _changesController.dispose();
    super.dispose();
  }

  CcLicenseDetail get _recommendedLicense {
    if (_allowCommercial) {
      if (!_allowAdaptations) {
        return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY-ND');
      }
      if (_requireShareAlike) {
        return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY-SA');
      }
      return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY');
    } else {
      if (!_allowAdaptations) {
        return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY-NC-ND');
      }
      if (_requireShareAlike) {
        return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY-NC-SA');
      }
      return CcLicenseCatalog.all.firstWhere((l) => l.code == 'CC BY-NC');
    }
  }

  String get _generatedAttribution {
    final lic = _recommendedLicense;
    final title = _titleController.text.trim().isEmpty
        ? 'Untitled Work'
        : _titleController.text.trim();
    final author = _authorController.text.trim().isEmpty
        ? 'Creator'
        : _authorController.text.trim();
    final source = _sourceController.text.trim();
    final changes = _changesController.text.trim();
    final slug = lic.code.toLowerCase().replaceFirst('cc ', '');
    final licenseUrl = 'https://creativecommons.org/licenses/$slug/4.0/';

    final buf = StringBuffer('"$title" by $author');
    if (source.isNotEmpty) buf.write(' ($source)');
    buf.write(' is licensed under ${lic.code} 4.0 ($licenseUrl).');
    if (changes.isNotEmpty) buf.write(' Modifications: $changes.');
    return buf.toString();
  }

  Future<void> _copyAttribution() async {
    await Clipboard.setData(ClipboardData(text: _generatedAttribution));
    if (!mounted) return;
    final isTamil = LocaleService.instance.isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil
              ? 'TASL சான்றளிப்பு நகலெடுக்கப்பட்டது'
              : 'TASL attribution copied to clipboard',
        ),
      ),
    );
  }

  Future<void> _bookmarkRecommended() async {
    final lic = _recommendedLicense;
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: 'license-${lic.id}',
        title: '${lic.code} — ${lic.fullName}',
        category: 'License Chooser',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved ${lic.code} to bookmarks')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final isTamil = LocaleService.instance.isTamil;
        final lic = _recommendedLicense;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isTamil
                  ? 'உரிமத் தேர்வு & TASL உருவாக்கி'
                  : 'License Chooser & Attribution',
            ),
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
                        // Recommended License Output Banner
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: lic.color,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTamil
                                    ? 'பரிந்துரைக்கப்பட்ட உரிமம்'
                                    : 'RECOMMENDED LICENSE',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${lic.code} 4.0 — ${lic.fullName}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                lic.summary,
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  FilledButton.icon(
                                    onPressed: _copyAttribution,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: lic.color,
                                    ),
                                    icon: const Icon(Icons.copy_rounded),
                                    label: Text(
                                      isTamil
                                          ? 'சான்றளிப்பை நகலெடு'
                                          : 'Copy Attribution',
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _bookmarkRecommended,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white70,
                                      ),
                                    ),
                                    icon: const Icon(Icons.bookmark_add_outlined),
                                    label: Text(
                                      isTamil ? 'புக்மார்க் செய்' : 'Bookmark',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Interactive License Preferences
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTamil
                                    ? '1. உரிம நிபந்தனைகளைத் தேர்ந்தெடுக்கவும்'
                                    : '1. Choose Your License Permissions',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  isTamil
                                      ? 'வணிகப் பயன்பாட்டிற்கு அனுமதி'
                                      : 'Allow Commercial Use',
                                ),
                                subtitle: Text(
                                  isTamil
                                      ? 'அணைத்தால் NC (வணிகமற்றது) சேர்க்கப்படும்.'
                                      : 'Turn off to add NonCommercial (NC).',
                                ),
                                value: _allowCommercial,
                                onChanged: (v) =>
                                    setState(() => _allowCommercial = v),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  isTamil
                                      ? 'மாற்றங்கள் & மறுஆக்கத்திற்கு அனுமதி'
                                      : 'Allow Adaptations & Remixes',
                                ),
                                subtitle: Text(
                                  isTamil
                                      ? 'அணைத்தால் ND (மாற்றமற்றது) சேர்க்கப்படும்.'
                                      : 'Turn off to add NoDerivatives (ND).',
                                ),
                                value: _allowAdaptations,
                                onChanged: (v) => setState(() {
                                  _allowAdaptations = v;
                                  if (!v) _requireShareAlike = false;
                                }),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  isTamil
                                      ? 'அதே உரிமத்தில் பகிர வேண்டும் (ShareAlike)'
                                      : 'Require ShareAlike (SA)',
                                ),
                                subtitle: Text(
                                  isTamil
                                      ? 'மாற்றங்கள் அதே உரிமத்தைப் பயன்படுத்த வேண்டும்.'
                                      : 'Remixes must carry the exact same license.',
                                ),
                                value: _requireShareAlike,
                                onChanged: _allowAdaptations
                                    ? (v) =>
                                        setState(() => _requireShareAlike = v)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // TASL Attribution Builder
                        LicensiaCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTamil
                                    ? '2. TASL சான்றளிப்பு உருவாக்கி'
                                    : '2. Generate TASL Attribution Notice',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _titleController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Title (T)',
                                  prefixIcon: Icon(Icons.title_rounded),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _authorController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Author / Creator (A)',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _sourceController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Source URL (S)',
                                  prefixIcon: Icon(Icons.link_rounded),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _changesController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Modifications Made (optional)',
                                  prefixIcon: Icon(Icons.edit_outlined),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: SelectableText(
                                  _generatedAttribution,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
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
