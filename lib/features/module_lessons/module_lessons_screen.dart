import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/app/lesson_launcher.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/progress/progress_controller.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/labeled_back_button.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/lesson_status.dart';
import '../common/page_body.dart';
import '../shell_texts.dart';

/// Lessons of one module (plus its extras, e.g. the cyber memo).
class ModuleLessonsScreen extends StatelessWidget {
  const ModuleLessonsScreen({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final module = context
        .read<ModuleCatalog>()
        .modules
        .where((m) => m.id == moduleId)
        .firstOrNull;
    final progress = context.watch<ProgressController>();
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: module == null
          ? const PageBody(children: [Align(child: LabeledBackButton())])
          : PageBody(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: LabeledBackButton(),
                ),
                const SizedBox(height: AppSizes.s16),
                Semantics(
                  header: true,
                  child: Text(
                    module.title.resolve(lang),
                    style: theme.headlineMedium,
                  ),
                ),
                const SizedBox(height: AppSizes.s8),
                Text(module.description.resolve(lang), style: theme.bodyLarge),
                const SizedBox(height: AppSizes.s24),
                for (var i = 0; i < module.lessons.length; i++) ...[
                  _LessonTile(
                    index: i + 1,
                    lesson: module.lessons[i],
                    progress: progress,
                  ),
                  const SizedBox(height: AppSizes.gap),
                ],
                if (module.extras.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.s12),
                  Semantics(
                    header: true,
                    child: Text(
                      ShellTexts.moduleExtrasHeader.resolve(lang),
                      style: theme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: AppSizes.s12),
                  for (final e in module.extras) ...[
                    AppCard(
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: e.builder)),
                      semanticsLabel: e.title.resolve(lang),
                      child: Row(
                        children: [
                          Icon(e.icon, color: context.tokens.primary),
                          const SizedBox(width: AppSizes.s12),
                          Expanded(
                            child: Text(
                              e.title.resolve(lang),
                              style: theme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.gap),
                  ],
                ],
                const SizedBox(height: AppSizes.s16),
              ],
            ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.index,
    required this.lesson,
    required this.progress,
  });

  final int index;
  final Lesson lesson;
  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    final title = lesson.title.resolve(context.appLanguage);
    final done = progress.of(lesson.id)?.completed ?? false;
    final step = resumeStepIndex(lesson, progress);
    final status = step != null
        ? l.lessonStatusResume(step + 1, lesson.steps.length)
        : done
        ? l.lessonStatusDone
        : l.lessonStatusNew;
    return AppCard(
      onTap: () =>
          context.read<LessonLauncher>().openLesson(context, lesson.id),
      semanticsLabel: '$index. $title. $status',
      color: done ? t.successContainer : null,
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.primaryContainer,
              border: Border.all(color: t.primaryContainerBorder),
            ),
            child: SizedBox.square(
              dimension: AppSizes.tapMain,
              child: Center(
                child: done
                    ? Icon(Icons.check, color: t.success)
                    : Text(
                        '$index',
                        style: theme.labelLarge?.copyWith(
                          color: t.onPrimaryContainer,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.labelLarge),
                const SizedBox(height: AppSizes.s4),
                Text(
                  status,
                  style: theme.bodyMedium?.copyWith(
                    color: done ? t.success : t.onSurface2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
