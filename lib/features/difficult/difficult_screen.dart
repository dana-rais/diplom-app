import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/app/lesson_launcher.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/progress/progress_controller.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/core/widgets/labeled_back_button.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/page_body.dart';
import '../shell_texts.dart';

/// «Повторить трудное»: completed lessons in which a step needed help.
class DifficultScreen extends StatelessWidget {
  const DifficultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final catalog = context.read<ModuleCatalog>();
    final ids = context.watch<ProgressController>().difficultLessonIds(catalog);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: PageBody(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: LabeledBackButton(),
          ),
          const SizedBox(height: AppSizes.s16),
          Semantics(
            header: true,
            child: Text(l.difficultTitle, style: theme.headlineMedium),
          ),
          const SizedBox(height: AppSizes.s12),
          if (ids.isEmpty)
            Text(l.difficultEmpty, style: theme.bodyLarge)
          else ...[
            Text(
              ShellTexts.difficultHint.resolve(lang),
              style: theme.bodyLarge,
            ),
            const SizedBox(height: AppSizes.s16),
            for (final id in ids) ...[
              AppCard(
                onTap: () => context.read<LessonLauncher>().openLesson(
                  context,
                  id,
                  resume: false,
                ),
                semanticsLabel:
                    '${catalog.moduleOfLesson(id)!.title.resolve(lang)}. '
                    '${catalog.lessonById(id)!.title.resolve(lang)}',
                child: Row(
                  children: [
                    Icon(Icons.replay, color: context.tokens.primary),
                    const SizedBox(width: AppSizes.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            catalog.lessonById(id)!.title.resolve(lang),
                            style: theme.labelLarge,
                          ),
                          Text(
                            catalog.moduleOfLesson(id)!.title.resolve(lang),
                            style: theme.bodyMedium?.copyWith(
                              color: context.tokens.onSurface2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.gap),
            ],
          ],
        ],
      ),
    );
  }
}
