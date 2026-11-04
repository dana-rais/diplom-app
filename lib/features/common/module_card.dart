import 'package:flutter/material.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/content/module.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import 'labeled_progress_bar.dart';

/// Home card of one module: icon, title, «N из M уроков» and a progress bar.
/// At large text the icon moves above the title (mockup p.7).
class ModuleCard extends StatelessWidget {
  const ModuleCard({
    super.key,
    required this.module,
    required this.done,
    required this.onTap,
  });

  final LearningModule module;
  final int done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final total = module.lessons.length;
    final title = module.title.resolve(context.appLanguage);
    final progress = done == 0
        ? l.moduleNotStarted(total)
        : l.moduleProgress(done, total);
    final icon = DecoratedBox(
      decoration: BoxDecoration(
        color: t.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        border: Border.all(color: t.primaryContainerBorder),
      ),
      child: SizedBox.square(
        dimension: AppSizes.tapMain,
        child: Icon(module.icon, color: t.onPrimaryContainer),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSizes.s8),
        LabeledProgressBar(
          label: progress,
          value: total == 0 ? 0 : done / total,
        ),
      ],
    );
    return AppCard(
      onTap: onTap,
      semanticsLabel: '$title. $progress',
      child: isLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(height: AppSizes.s12),
                text,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: AppSizes.s16),
                Expanded(child: text),
              ],
            ),
    );
  }
}
