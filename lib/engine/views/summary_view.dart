import 'package:flutter/material.dart';

import '../../core/app/language_of.dart';
import '../../core/content/lesson.dart';
import '../../core/content/voice_keys.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../l10n/generated/app_localizations.dart';
import '../lesson_controller.dart';
import 'top_bar.dart';

/// «Урок пройден»: what went well, what is worth repeating, «Дальше» and
/// «Пройти ещё раз». No help bar.
class SummaryView extends StatelessWidget {
  const SummaryView({
    super.key,
    required this.controller,
    required this.onHome,
    required this.onNext,
  });

  final LessonController controller;

  /// «На главную» in the top bar.
  final VoidCallback onHome;

  /// «Дальше»: next lesson, or back to the module list.
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final t = context.tokens;
    final c = controller;
    final recs = c.records;
    final done = <LessonStep>[];
    final retry = <LessonStep>[];
    for (final s in c.lesson.steps) {
      if (s.presentation == StepPresentation.explainer) continue;
      ((recs[s.id]?.misses ?? 0) >= 1 ? retry : done).add(s);
    }
    Widget item(IconData icon, Color color, LessonStep s, {String? note}) =>
        Padding(
          padding: const EdgeInsets.only(top: AppSizes.s8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: AppSizes.iconInButton),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.outcomeLabel.resolve(lang),
                      style: AppTypography.body.copyWith(color: t.onSurface),
                    ),
                    if (note != null)
                      Text(
                        note,
                        style: AppTypography.small.copyWith(
                          color: t.onSurface2,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.s8),
          LessonTopBar(
            backLabel: l.toHome,
            backIcon: Icons.home_outlined,
            onBack: onHome,
            voiceKey: summaryKey(c.lesson),
            semanticsLabel: c.lesson.title.resolve(lang),
          ),
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                primary: true,
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.successContainer,
                          border: Border.all(
                            color: t.success,
                            width: AppSizes.outline,
                          ),
                        ),
                        child: Icon(Icons.check, color: t.success, size: 48),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    Semantics(
                      header: true,
                      child: Text(
                        l.summaryTitle,
                        style: AppTypography.display.copyWith(
                          color: t.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    Text(
                      c.lesson.summary.resolve(lang),
                      style: AppTypography.bodyL.copyWith(color: t.onSurface),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (done.isNotEmpty) ...[
                            Text(
                              l.summaryDone,
                              style: AppTypography.label.copyWith(
                                color: t.success,
                              ),
                            ),
                            for (final s in done)
                              item(Icons.check, t.success, s),
                          ],
                          if (done.isNotEmpty && retry.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: AppSizes.s12),
                              child: Divider(),
                            ),
                          if (retry.isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.only(
                                top: done.isNotEmpty ? AppSizes.s12 : 0,
                              ),
                              child: Text(
                                l.summaryRepeat,
                                style: AppTypography.label.copyWith(
                                  color: t.neutralBorder,
                                ),
                              ),
                            ),
                            for (final s in retry)
                              item(
                                Icons.replay,
                                t.neutralIcon,
                                s,
                                note: l.summaryRetryNote,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PrimaryButton(label: l.next, onPressed: onNext),
          const SizedBox(height: AppSizes.gap),
          SecondaryButton(label: l.summaryAgain, onPressed: c.restart),
          const SizedBox(height: AppSizes.s16),
        ],
      ),
    );
  }
}
