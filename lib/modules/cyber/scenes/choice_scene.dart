import 'package:flutter/material.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../content/cyber_case.dart';
import '../widgets/numbered_choice_button.dart';
import '../widgets/scroll_if_bounded.dart';

/// Step 2 of a scenario: three large numbered answers in ONE `SimTarget`
/// (`choices`). Any answer matches; its number is the value (`1`..`3`) and is
/// also stored as `choice` for the breakdown. A risky answer marks the step
/// as difficult (no penalty, it only shows up in «Повторить трудное»).
class CyberChoiceScene extends SceneSpec {
  const CyberChoiceScene(this.scenario);

  final CyberCase scenario;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    final hungUp = ctx.data('hung_up') == '1';

    void choose(int index) {
      final option = scenario.options[index];
      if (option.risky) ctx.markStruggle();
      final value = '${index + 1}';
      ctx.setData('choice', value);
      ctx.report(UserAction('choices', GestureKind.choice, value: value));
    }

    return ScrollIfBounded(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hungUp) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.successContainer,
                  border: Border.all(color: t.success, width: AppSizes.outline),
                  borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.s12),
                  child: Text(
                    ctx.t(_hungUpNote),
                    style: AppTypography.small.copyWith(color: t.onSurface),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s12),
            ],
            SimTarget(
              id: 'choices',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < scenario.options.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSizes.gap),
                    NumberedChoiceButton(
                      number: i + 1,
                      label: ctx.t(scenario.options[i].label),
                      onPressed: () => choose(i),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            Text(
              AppLocalizations.of(context).choiceFootnote,
              style: AppTypography.small.copyWith(color: t.onSurface2),
            ),
          ],
        ),
      ),
    );
  }
}

const _hungUpNote = LocalizedText(
  kk:
      'Сіз тұтқаны қойдыңыз — бұл жақсы қадам. Қоңырау шалушы қайта шалды '
      'делік. Не істейсіз?',
  ru:
      'Вы положили трубку — это уже хороший шаг. Представим, что звонящий '
      'перезвонил. Что вы сделаете?',
);
