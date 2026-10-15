import 'package:flutter/material.dart';

import '../../core/app/text_scale.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../l10n/generated/app_localizations.dart';
import '../engine_texts.dart';

/// «Отлично!» card anchored to the bottom of the scene area. The check icon,
/// title and body scroll inside; «Дальше» is pinned. Slides in (no transition
/// under reduce-motion).
class SuccessCard extends StatelessWidget {
  const SuccessCard({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final card = Semantics(
      container: true,
      liveRegion: true,
      label: context.et(EngineTexts.successLabel),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.successContainer,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          border: Border.all(color: t.success, width: AppSizes.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: kLargeTextScale,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: t.success,
                          size: AppSizes.icon,
                        ),
                        const SizedBox(width: AppSizes.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.feedbackSuccessTitle,
                                style: AppTypography.label.copyWith(
                                  color: t.success,
                                ),
                              ),
                              Text(
                                l.feedbackSuccessBody,
                                style: AppTypography.small.copyWith(
                                  color: t.success,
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
              const SizedBox(height: AppSizes.s8),
              PrimaryButton(label: l.next, onPressed: onNext),
            ],
          ),
        ),
      ),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 1 : 0, end: 0),
      duration: animate ? AppSizes.motion : Duration.zero,
      curve: AppSizes.motionCurve,
      builder: (_, v, child) =>
          Transform.translate(offset: Offset(0, v * 60), child: child),
      child: card,
    );
  }
}
