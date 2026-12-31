import 'package:material_ui/material_ui.dart';

import '../core/app_localizations.dart';
import '../services/locale_service.dart';

/// Compact one-tap English / Tamil language switcher pill usable in any AppBar.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.showNotification = true});

  final bool showNotification;

  Future<void> _switch(BuildContext context, AppLanguage lang) async {
    if (LocaleService.instance.language == lang) return;
    await LocaleService.instance.setLanguage(lang);
    if (!showNotification || !context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(LocaleService.instance.l10n.languageSwitchedNotice()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final current = LocaleService.instance.language;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Container(
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: AppLanguage.values.map((lang) {
                final selected = current == lang;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _switch(context, lang),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? colors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      lang.shortLabel,
                      style: TextStyle(
                        color: selected ? Colors.white : colors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
