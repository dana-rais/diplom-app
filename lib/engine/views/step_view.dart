import 'package:flutter/material.dart';

import '../../core/app/language_of.dart';
import '../../core/app/text_scale.dart';
import '../../core/content/actions.dart';
import '../../core/content/lesson.dart';
import '../../core/content/localized_text.dart';
import '../../core/content/voice_keys.dart';
import '../../core/sim_api/training_badge.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/feedback_banner.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/step_indicator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../lesson_controller.dart';
import 'help_bar.dart';
import 'instruction_panel.dart';
import 'scene_host.dart';
import 'step_stage.dart';
import 'top_bar.dart';

/// Estimated chrome height of the regular simulator layout besides the panel
/// (top bar + title line + help bar + gaps).
const double _kRegularChrome = 72 + 40 + 90 + 16;

/// Scene area below this height switches to the compact layout.
const double kCompactSceneThreshold = 300;

/// One exercise or explainer step: simulator, panel or explainer presentation.
class StepView extends StatelessWidget {
  const StepView({super.key, required this.controller, required this.onBack});

  final LessonController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final step = controller.step;
      final stage = KeyedSubtree(
        key: ValueKey('${controller.lesson.id}/${step.id}'),
        child: switch (step.presentation) {
          StepPresentation.simulator => _SimulatorStep(
            controller: controller,
            onBack: onBack,
          ),
          StepPresentation.panel => _PanelStep(
            controller: controller,
            onBack: onBack,
          ),
          StepPresentation.explainer => _ExplainerStep(
            controller: controller,
            onBack: onBack,
          ),
        },
      );
      return stage;
    },
  );
}

String _caption(LessonController c, AppLocalizations l) =>
    c.lesson.indicator == LessonIndicator.scenario
    ? l.situationOf(c.stepIndex + 1, c.lesson.steps.length)
    : l.stepOf(c.stepIndex + 1, c.lesson.steps.length);

String _voiceKey(LessonController c) => c.status == StepStatus.almost
    ? hintKey(c.lesson, c.step)
    : stepKey(c.lesson, c.step);

String _topSemantics(LessonController c, AppLanguage lang, String caption) =>
    '${c.module.shortTitle.resolve(lang)} · '
    '${c.lesson.title.resolve(lang)}. $caption';

class _SimulatorStep extends StatelessWidget {
  const _SimulatorStep({required this.controller, required this.onBack});

  final LessonController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final c = controller;
    final step = c.step;
    final caption = _caption(c, l);
    return LayoutBuilder(
      builder: (context, cons) {
        final h = cons.maxHeight;
        final regularScene = h - (_kRegularChrome + 0.35 * h);
        final compact =
            isLargeText(context) || regularScene < kCompactSceneThreshold;
        final semantics = _topSemantics(c, lang, caption);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.s8),
              if (compact)
                LessonTopBar(
                  compact: true,
                  backLabel: l.back,
                  onBack: onBack,
                  voiceKey: _voiceKey(c),
                  semanticsLabel: semantics,
                )
              else ...[
                LessonTopBar(
                  backLabel: l.back,
                  onBack: onBack,
                  semanticsLabel: semantics,
                  indicator: StepIndicator(
                    current: c.stepIndex + 1,
                    total: c.lesson.steps.length,
                    showDots: c.lesson.indicator == LessonIndicator.steps,
                    label: c.lesson.indicator == LessonIndicator.scenario
                        ? caption
                        : null,
                  ),
                ),
                const SizedBox(height: AppSizes.s8),
                Semantics(
                  header: true,
                  child: Text(
                    '${c.module.shortTitle.resolve(lang)} · '
                    '${c.lesson.title.resolve(lang)}',
                    style: AppTypography.bodyL.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.tokens.onSurface,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.s8),
              Expanded(
                child: StepStage(
                  controller: c,
                  content: (context, hd) => SceneHost(
                    controller: c,
                    registry: hd.registry,
                    framed: true,
                    onScroll: hd.onScroll,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s8),
              InstructionPanel(
                step: step,
                status: c.status,
                missCount: c.missCount,
                helpLevel: c.helpLevel,
                compact: compact,
                maxHeight: h * (compact ? 0.26 : 0.35),
                voiceKey: _voiceKey(c),
                caption: compact ? caption : null,
                restartToken:
                    '${c.sceneGeneration}-${c.helpLevel}-${c.hintPulse}',
                onPanelAction: step.panelAction == null
                    ? null
                    : () => c.report(
                        const UserAction(kPanelActionTarget, GestureKind.tap),
                      ),
              ),
              const SizedBox(height: AppSizes.s8),
              HelpBar(
                compact: compact,
                onHint: c.requestHint,
                onRepeat: c.repeatStep,
              ),
              const SizedBox(height: AppSizes.s8),
            ],
          ),
        );
      },
    );
  }
}

class _PanelStep extends StatelessWidget {
  const _PanelStep({required this.controller, required this.onBack});

  final LessonController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final c = controller;
    final step = c.step;
    final showCard = c.status == StepStatus.success && !step.autoAdvance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.s8),
          LessonTopBar(
            backLabel: l.back,
            onBack: onBack,
            voiceKey: _voiceKey(c),
            semanticsLabel: _topSemantics(c, lang, _caption(c, l)),
          ),
          const SizedBox(height: AppSizes.s8),
          Expanded(
            child: StepStage(
              controller: c,
              dim: false,
              content: (context, hd) => SizedBox.expand(
                key: hd.viewportKey,
                child: Scrollbar(
                  controller: hd.scroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: hd.scroll,
                    padding: EdgeInsets.only(
                      right: AppSizes.s8,
                      bottom: showCard ? 200 : AppSizes.s8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: ChromeScale(child: TrainingBadge(step.badge)),
                        ),
                        const SizedBox(height: AppSizes.s12),
                        Semantics(
                          header: true,
                          child: Text(
                            step.instruction.resolve(lang),
                            style: AppTypography.title.copyWith(
                              color: context.tokens.onSurface,
                            ),
                          ),
                        ),
                        if (c.status == StepStatus.almost) ...[
                          const SizedBox(height: AppSizes.s12),
                          FeedbackBanner.almost(body: step.hint.resolve(lang)),
                        ],
                        const SizedBox(height: AppSizes.s12),
                        SceneHost(
                          controller: c,
                          registry: hd.registry,
                          framed: false,
                          onScroll: hd.onScroll,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          HelpBar(
            compact: isLargeText(context),
            onHint: c.requestHint,
            onRepeat: c.repeatStep,
          ),
          const SizedBox(height: AppSizes.s8),
        ],
      ),
    );
  }
}

class _ExplainerStep extends StatelessWidget {
  const _ExplainerStep({required this.controller, required this.onBack});

  final LessonController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final c = controller;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.s8),
          LessonTopBar(
            backLabel: l.back,
            onBack: onBack,
            voiceKey: _voiceKey(c),
            semanticsLabel: _topSemantics(c, lang, _caption(c, l)),
          ),
          const SizedBox(height: AppSizes.s8),
          Expanded(
            child: StepStage(
              controller: c,
              dim: false,
              content: (context, hd) => SizedBox.expand(
                key: hd.viewportKey,
                child: Scrollbar(
                  controller: hd.scroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: hd.scroll,
                    padding: const EdgeInsets.only(right: AppSizes.s8),
                    child: SceneHost(
                      controller: c,
                      registry: hd.registry,
                      framed: false,
                      onScroll: hd.onScroll,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.s8),
          PrimaryButton(label: l.next, onPressed: c.next),
          const SizedBox(height: AppSizes.s8),
        ],
      ),
    );
  }
}
