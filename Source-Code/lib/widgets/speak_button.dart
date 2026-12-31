import 'package:material_ui/material_ui.dart';

import '../services/locale_service.dart';
import '../services/voice_service.dart';

/// Accessible Text-to-Speech button with Semantics labels that reads text aloud
/// in the active language (English or Tamil) and toggles to Stop while active.
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.text,
    required this.id,
    this.compact = false,
  });

  final String text;
  final String id;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([VoiceService.instance, LocaleService.instance]),
      builder: (context, _) {
        final voice = VoiceService.instance;
        final isTamil = LocaleService.instance.isTamil;
        final isActive = voice.isSpeaking && voice.activeTextId == id;

        final label = isActive
            ? (isTamil ? 'நிறுத்து' : 'Stop Reading')
            : (isTamil ? 'ஒலித்து வாசி' : 'Read Aloud');

        final semanticHint = isActive
            ? 'Stops text-to-speech playback'
            : 'Reads this section aloud using text-to-speech';

        if (compact) {
          return Semantics(
            button: true,
            label: label,
            hint: semanticHint,
            child: IconButton(
              tooltip: label,
              onPressed: () {
                if (isActive) {
                  voice.stop();
                } else {
                  voice.speak(text, id: id);
                }
              },
              icon: Icon(
                isActive
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_outlined,
                color: isActive
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        return Semantics(
          button: true,
          label: label,
          hint: semanticHint,
          child: OutlinedButton.icon(
            onPressed: () {
              if (isActive) {
                voice.stop();
              } else {
                voice.speak(text, id: id);
              }
            },
            icon: Icon(
              isActive ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
              size: 18,
            ),
            label: Text(label),
          ),
        );
      },
    );
  }
}
