import 'package:flutter/material.dart';

import '../../core/app/language_of.dart';
import '../../core/content/voice_keys.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../l10n/generated/app_localizations.dart';
import '../lesson_controller.dart';
import 'top_bar.dart';

/// «Чему научимся?» + the lesson intro + «Начать». No help bar.
class IntroView extends StatelessWidget {
  const IntroView({super.key, required this.controller, required this.onBack});

  final LessonController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final t = context.tokens;
    final c = controller;
    final title = c.lesson.title.resolve(lang);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.s8),
          LessonTopBar(
            backLabel: l.back,
            onBack: onBack,
            voiceKey: introKey(c.lesson),
            semanticsLabel: '${c.module.shortTitle.resolve(lang)} · $title',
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
                    Text(
                      c.module.shortTitle.resolve(lang),
                      style: AppTypography.small.copyWith(color: t.onSurface2),
                    ),
                    const SizedBox(height: AppSizes.s8),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: AppTypography.display.copyWith(
                          color: t.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s24),
                    Text(
                      l.introHeading,
                      style: AppTypography.title.copyWith(color: t.primary),
                    ),
                    const SizedBox(height: AppSizes.s12),
                    Text(
                      c.lesson.intro.resolve(lang),
                      style: AppTypography.bodyL.copyWith(color: t.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PrimaryButton(label: l.start, onPressed: c.beginSteps),
          const SizedBox(height: AppSizes.s16),
        ],
      ),
    );
  }
}
