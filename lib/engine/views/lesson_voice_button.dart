import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/audio/voice_service.dart';
import '../../core/sim_api/dashed_border.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import 'chrome_button.dart';

/// Label shown by the voice button in [state].
String voiceLabel(AppLocalizations l, VoiceState state) => switch (state) {
  VoiceState.idle => l.voicePlay,
  VoiceState.playing => l.voiceStop,
  VoiceState.unavailable => l.voiceUnavailable,
};

/// Voice button for the lesson top bars: like core `VoiceButton`, but the
/// label never wraps mid-word, and when the file is missing it can collapse to
/// an icon-only tile ([compactUnavailable]) so the action row keeps its room.
class LessonVoiceButton extends StatelessWidget {
  const LessonVoiceButton({
    super.key,
    required this.audioKey,
    this.compactUnavailable = false,
  });

  final String audioKey;
  final bool compactUnavailable;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final voice = context.watch<VoiceService>();
    final state = voice.stateOf(audioKey);
    if (state == VoiceState.unavailable) {
      final t = context.tokens;
      final tile = DashedBorder(
        color: t.disabledFg,
        radius: AppSizes.buttonRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.tapMain,
            minWidth: AppSizes.tapMain,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s12,
              vertical: AppSizes.s8,
            ),
            child: compactUnavailable
                ? Icon(
                    Icons.volume_off,
                    size: AppSizes.iconInButton,
                    color: t.disabledFg,
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.volume_off,
                        size: AppSizes.iconInButton,
                        color: t.disabledFg,
                      ),
                      const SizedBox(width: AppSizes.s8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l.voiceUnavailable,
                            softWrap: false,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: t.disabledFg),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
      return Semantics(
        button: true,
        enabled: false,
        label: l.voiceUnavailable,
        excludeSemantics: true,
        child: tile,
      );
    }
    final playing = state == VoiceState.playing;
    return ChromeButton(
      label: voiceLabel(l, state),
      icon: playing ? Icons.stop : Icons.volume_up,
      filled: playing,
      onPressed: () => voice.toggle(audioKey),
    );
  }
}
