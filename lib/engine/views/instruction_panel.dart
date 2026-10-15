import 'package:flutter/material.dart';

import '../../core/app/language_of.dart';
import '../../core/app/text_scale.dart';
import '../../core/content/actions.dart';
import '../../core/content/lesson.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../l10n/generated/app_localizations.dart';
import '../engine_texts.dart';
import '../lesson_controller.dart';
import '../spotlight/finger_hint.dart';
import 'lesson_voice_button.dart';

/// Instruction under the scene (simulator presentation).
///
/// * awaiting: the instruction; almost: «Почти получилось» + the hint text.
/// * [compact]: the voice button is in the top bar, so the panel starts with
///   the step caption and the text (addendum A1); the panel action is pinned.
/// * Content scrolls inside (max [maxHeight]) and is keyed by
///   `(status, missCount)` so the scroll resets to the top on every change.
class InstructionPanel extends StatelessWidget {
  const InstructionPanel({
    super.key,
    required this.step,
    required this.status,
    required this.missCount,
    required this.helpLevel,
    required this.compact,
    required this.maxHeight,
    required this.voiceKey,
    required this.restartToken,
    this.caption,
    this.onPanelAction,
  });

  final LessonStep step;
  final StepStatus status;
  final int missCount;
  final int helpLevel;
  final bool compact;
  final double maxHeight;
  final String voiceKey;
  final String restartToken;

  /// «Шаг N из M», shown only in compact mode.
  final String? caption;
  final VoidCallback? onPanelAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final almost = status == StepStatus.almost;
    final text = (almost ? step.hint : step.instruction).resolve(lang);
    final actionLabel = step.panelAction?.resolve(lang);
    final hasAction = actionLabel != null && onPanelAction != null;
    final highlightAction =
        hasAction &&
        helpLevel >= 2 &&
        step.expected.targetId == kPanelActionTarget &&
        status != StepStatus.success;
    final animate = !MediaQuery.disableAnimationsOf(context);

    final scrollBody = <Widget>[
      if (almost)
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: kLargeTextScale,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.replay, color: t.neutralIcon, size: AppSizes.icon),
              const SizedBox(width: AppSizes.s8),
              Expanded(
                child: compact
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l.feedbackAlmostTitle,
                          softWrap: false,
                          style: AppTypography.label.copyWith(
                            color: t.onSurface,
                          ),
                        ),
                      )
                    : Text(
                        l.feedbackAlmostTitle,
                        style: AppTypography.label.copyWith(color: t.onSurface),
                      ),
              ),
            ],
          ),
        )
      else if (compact && caption != null)
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: kLargeTextScale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                caption!,
                softWrap: false,
                style: AppTypography.small.copyWith(color: t.onSurface2),
              ),
            ),
          ),
        ),
      if (almost || (compact && caption != null))
        const SizedBox(height: AppSizes.s4),
      Text(text, style: AppTypography.bodyL.copyWith(color: t.onSurface)),
      if (!compact && !hasAction) ...[
        const SizedBox(height: AppSizes.s8),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: kLargeTextScale,
          child: Align(
            alignment: Alignment.centerRight,
            child: LessonVoiceButton(audioKey: voiceKey),
          ),
        ),
      ],
    ];

    Widget? pinned;
    if (hasAction) {
      Widget button = PrimaryButton(
        label: actionLabel,
        onPressed: onPanelAction,
      );
      if (highlightAction) {
        button = Stack(
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.buttonRadius + 4),
                border: Border.all(color: t.highlight, width: 4),
              ),
              child: button,
            ),
            if (helpLevel >= 3)
              Positioned(
                right: 24,
                bottom: -kFingerSize / 2,
                child: IgnorePointer(
                  child: FingerHint(
                    key: ValueKey('finger-$restartToken'),
                    kind: GestureKind.tap,
                    animate: animate,
                  ),
                ),
              ),
          ],
        );
      }
      pinned = compact
          ? button
          : MediaQuery.withClampedTextScaling(
              maxScaleFactor: kLargeTextScale,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(child: LessonVoiceButton(audioKey: voiceKey)),
                  const SizedBox(width: AppSizes.gap),
                  Expanded(child: button),
                ],
              ),
            );
    }

    return Semantics(
      container: true,
      liveRegion: almost,
      label: context.et(EngineTexts.panelLabel),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: almost ? t.neutralFeedback : t.card,
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            border: Border.all(
              color: almost ? t.neutralBorder : t.cardBorder,
              width: AppSizes.outline,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: _PanelScroll(
                    key: ValueKey('${status.name}-$missCount'),
                    children: scrollBody,
                  ),
                ),
                if (pinned != null) ...[
                  const SizedBox(height: AppSizes.s8),
                  pinned,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelScroll extends StatefulWidget {
  const _PanelScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  State<_PanelScroll> createState() => _PanelScrollState();
}

class _PanelScrollState extends State<_PanelScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: _controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: widget.children,
      ),
    ),
  );
}
