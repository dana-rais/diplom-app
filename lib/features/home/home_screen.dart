import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/app/lesson_launcher.dart';
import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/progress/progress_controller.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/voice_button.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/module_card.dart';
import '../common/page_body.dart';
import '../difficult/difficult_screen.dart';
import '../module_lessons/module_lessons_screen.dart';
import '../shell_texts.dart';

/// Home tab: greeting, «Продолжить урок», module cards, «Повторить трудное».
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final catalog = context.read<ModuleCatalog>();
    final progress = context.watch<ProgressController>();
    final target = progress.continueTarget(catalog);
    final difficult = progress.difficultLessonIds(catalog);
    final theme = Theme.of(context).textTheme;

    final greeting = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.greeting, style: theme.headlineMedium),
        Text(l.homeSubtitle, style: theme.bodyLarge),
      ],
    );
    const voice = ChromeScale(child: VoiceButton(audioKey: 'shell.home'));

    final nextNew = catalog.allLessons
        .where((x) => !(progress.of(x.id)?.completed ?? false))
        .firstOrNull;

    return PageBody(
      children: [
        if (isLargeText(context)) ...[
          const Align(alignment: Alignment.centerLeft, child: voice),
          const SizedBox(height: AppSizes.s12),
          greeting,
        ] else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSizes.s12,
            runSpacing: AppSizes.s12,
            children: [greeting, voice],
          ),
        const SizedBox(height: AppSizes.s16),
        if (target != null)
          _ContinueCard(
            heading: l.continueHere,
            title: catalog.lessonById(target.lessonId)!.title.resolve(lang),
            detail: l.stepOf(
              target.step + 1,
              catalog.lessonById(target.lessonId)!.steps.length,
            ),
            button: l.continueLesson,
            onPressed: () => context.read<LessonLauncher>().openLesson(
              context,
              target.lessonId,
            ),
          )
        else if (nextNew != null)
          _ContinueCard(
            heading: ShellTexts.startHere.resolve(lang),
            title: nextNew.title.resolve(lang),
            detail: catalog.moduleOfLesson(nextNew.id)!.title.resolve(lang),
            button: l.start,
            onPressed: () =>
                context.read<LessonLauncher>().openLesson(context, nextNew.id),
          )
        else
          AppCard(
            child: Text(
              ShellTexts.allDone.resolve(lang),
              style: theme.bodyLarge,
            ),
          ),
        const SizedBox(height: AppSizes.s24),
        Semantics(
          header: true,
          child: Text(l.lessonsHeader, style: theme.titleLarge),
        ),
        const SizedBox(height: AppSizes.s12),
        for (final m in catalog.modules) ...[
          ModuleCard(
            module: m,
            done: progress.completedCount(m),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ModuleLessonsScreen(moduleId: m.id),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
        ],
        if (difficult.isNotEmpty)
          AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DifficultScreen()),
            ),
            semanticsLabel: l.repeatDifficult(difficult.length),
            child: Row(
              children: [
                Icon(Icons.replay, color: context.tokens.primary),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Text(
                    l.repeatDifficult(difficult.length),
                    style: theme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSizes.s16),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.heading,
    required this.title,
    required this.detail,
    required this.button,
    required this.onPressed,
  });

  final String heading, title, detail, button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.primary,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: t.onPrimary, width: AppSizes.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(heading, style: theme.bodySmall?.copyWith(color: t.onPrimary)),
            const SizedBox(height: AppSizes.s4),
            Text(title, style: theme.titleLarge?.copyWith(color: t.onPrimary)),
            const SizedBox(height: AppSizes.s4),
            Text(detail, style: theme.bodyMedium?.copyWith(color: t.onPrimary)),
            const SizedBox(height: AppSizes.s16),
            FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: t.onPrimary,
                foregroundColor: t.primary,
              ),
              child: Text(button, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
