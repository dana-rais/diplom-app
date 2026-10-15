import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/text_scale.dart';
import '../../core/audio/voice_service.dart';
import '../../l10n/generated/app_localizations.dart';
import 'chrome_button.dart';
import 'lesson_voice_button.dart';

/// Top bar of every lesson screen.
///
/// * [indicator] set: back button left, indicator right (regular simulator
///   step; the voice button lives in the instruction panel).
/// * [voiceKey] set: back button + voice button. [compact] puts both on one
///   non-wrapping row under a lower text clamp (labels scale down, addendum
///   A1/A2); otherwise the buttons wrap onto a second row when they do not fit.
///
/// Every label is one line (FittedBox), so no word ever breaks.
class LessonTopBar extends StatelessWidget {
  const LessonTopBar({
    super.key,
    required this.backLabel,
    required this.onBack,
    required this.semanticsLabel,
    this.backIcon = Icons.arrow_back,
    this.voiceKey,
    this.indicator,
    this.compact = false,
  }) : assert(voiceKey != null || indicator != null);

  final String backLabel;
  final VoidCallback onBack;
  final IconData backIcon;

  /// Announced for the whole bar (compact mode drops the title line).
  final String semanticsLabel;
  final String? voiceKey;
  final Widget? indicator;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final back = ChromeButton(
      label: backLabel,
      icon: backIcon,
      onPressed: onBack,
    );
    final Widget row;
    if (indicator != null) {
      row = Row(
        children: [
          back,
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: indicator),
          ),
        ],
      );
    } else if (compact) {
      final state = context.watch<VoiceService>().stateOf(voiceKey!);
      final unavailable = state == VoiceState.unavailable;
      int flex(String s) => (s.length + 7) * 10;
      row = Row(
        children: [
          Flexible(flex: flex(backLabel), child: back),
          const SizedBox(width: 12),
          if (unavailable)
            LessonVoiceButton(audioKey: voiceKey!, compactUnavailable: true)
          else
            Flexible(
              flex: flex(voiceLabel(l, state)),
              child: LessonVoiceButton(audioKey: voiceKey!),
            ),
        ],
      );
    } else {
      row = Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 8,
        children: [
          back,
          LessonVoiceButton(audioKey: voiceKey!),
        ],
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticsLabel,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: compact ? 1.25 : kLargeTextScale,
        child: row,
      ),
    );
  }
}
