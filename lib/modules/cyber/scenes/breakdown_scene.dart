import 'package:flutter/material.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/theme/app_typography.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/secondary_button.dart';

import '../content/cyber_case.dart';
import '../content/cyber_palette.dart';
import '../screens/already_gave_code_screen.dart';
import '../widgets/marked_text.dart';
import '../widgets/scroll_if_bounded.dart';

/// Step 3 of a scenario (explainer): a header that depends on the chosen
/// answer (`choice` data), the situation again with dashed numbered markers,
/// what each marker means, the one-line rule and a button to
/// «Что делать, если уже отдали код».
class CyberBreakdownScene extends SceneSpec {
  const CyberBreakdownScene(this.scenario);

  final CyberCase scenario;

  @override
  Widget build(BuildContext context, SceneContext ctx) {
    final t = context.tokens;
    final index = int.tryParse(ctx.data('choice') ?? '');
    final option = (index != null && index >= 1 && index <= 3)
        ? scenario.options[index - 1]
        : null;
    final risky = option?.risky ?? true;
    final title = option?.title ?? _neutralTitle;
    final body = option?.body ?? _neutralBody;

    String markerLabel(int n) => '${ctx.t(_trick)} $n';
    Widget marked(List<MarkedPart> parts) => MarkedText(
      parts: parts,
      textColor: CyberPalette.onScreen,
      markerColor: CyberPalette.marker,
      markerTextColor: CyberPalette.onMarker,
      markerLabel: markerLabel,
      style: AppTypography.small.copyWith(fontSize: 20, height: 1.6),
    );

    return ScrollIfBounded(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              color: risky ? t.neutralFeedback : t.successContainer,
              borderColor: risky ? t.neutralBorder : t.success,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      risky ? Icons.lightbulb_outline : Icons.check_circle,
                      color: risky ? t.neutralIcon : t.success,
                      size: AppSizes.icon,
                    ),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ctx.t(title),
                          style: AppTypography.label.copyWith(
                            color: t.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSizes.s4),
                        Text(
                          ctx.t(body),
                          style: AppTypography.small.copyWith(
                            color: t.onSurface,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: CyberPalette.screen,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    marked([
                      MarkedPart(
                        ctx.t(scenario.sender),
                        marker: scenario.senderMarker,
                      ),
                    ]),
                    const SizedBox(height: AppSizes.s8),
                    marked([
                      for (final p in scenario.parts)
                        MarkedPart(ctx.t(p.text), marker: p.marker),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            for (var i = 0; i < scenario.notes.length; i++)
              _NoteRow(number: i + 1, text: ctx.t(scenario.notes[i])),
            const SizedBox(height: AppSizes.s4),
            AppCard(
              color: t.primaryContainer,
              borderColor: t.primaryContainerBorder,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      Icons.shield_outlined,
                      color: t.onPrimaryContainer,
                      size: AppSizes.icon,
                    ),
                  ),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${ctx.t(_remember)}: ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ctx.t(scenario.rule)),
                        ],
                      ),
                      style: AppTypography.bodyL.copyWith(
                        color: t.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            SecondaryButton(
              label: ctx.t(alreadyGaveCodeTitle),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AlreadyGaveCodeScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CyberPalette.marker,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: AppTypography.badge.copyWith(color: CyberPalette.onMarker),
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: t.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

const _trick = LocalizedText(kk: 'Айла', ru: 'Подвох');
const _remember = LocalizedText(kk: 'Есте сақтаңыз', ru: 'Запомните');
const _neutralTitle = LocalizedText(
  kk: 'Жағдайды талдайық',
  ru: 'Разберём ситуацию',
);
const _neutralBody = LocalizedText(
  kk: 'Айла қайда екенін бірге қарап көрейік.',
  ru: 'Посмотрим вместе, где был подвох.',
);
