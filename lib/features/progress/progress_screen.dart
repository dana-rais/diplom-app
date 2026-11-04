import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kadam/core/app/language_of.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/progress/progress_controller.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/app_card.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';

import '../common/labeled_progress_bar.dart';
import '../common/page_body.dart';
import '../shell_texts.dart';
import 'achievements.dart';

/// Progress tab: overall and per-module progress plus calm achievements.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final theme = Theme.of(context).textTheme;
    final catalog = context.read<ModuleCatalog>();
    final progress = context.watch<ProgressController>();
    final total = catalog.allLessons.length;
    final done = catalog.modules.fold<int>(
      0,
      (n, m) => n + progress.completedCount(m),
    );
    final earned = earnedAchievements(
      catalog,
      (id) => progress.of(id)?.completed ?? false,
    );
    final summary = ShellTexts.fill(ShellTexts.progressSummary.resolve(lang), {
      'done': done,
      'total': total,
    });
    return PageBody(
      children: [
        Semantics(
          header: true,
          child: Text(l.progressTitle, style: theme.headlineMedium),
        ),
        const SizedBox(height: AppSizes.s16),
        AppCard(
          child: LabeledProgressBar(
            label: summary,
            value: total == 0 ? 0 : done / total,
          ),
        ),
        if (done == 0) ...[
          const SizedBox(height: AppSizes.s12),
          Text(l.progressEmpty, style: theme.bodyLarge),
        ],
        const SizedBox(height: AppSizes.s24),
        Semantics(
          header: true,
          child: Text(
            ShellTexts.progressByModule.resolve(lang),
            style: theme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSizes.s12),
        for (final m in catalog.modules) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.title.resolve(lang), style: theme.labelLarge),
                const SizedBox(height: AppSizes.s8),
                LabeledProgressBar(
                  label: l.moduleProgress(
                    progress.completedCount(m),
                    m.lessons.length,
                  ),
                  value: m.lessons.isEmpty
                      ? 0
                      : progress.completedCount(m) / m.lessons.length,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.gap),
        ],
        const SizedBox(height: AppSizes.s12),
        Semantics(
          header: true,
          child: Text(l.achievementsTitle, style: theme.titleLarge),
        ),
        const SizedBox(height: AppSizes.s12),
        for (final a in Achievement.values) ...[
          _AchievementTile(achievement: a, earned: earned.contains(a)),
          const SizedBox(height: AppSizes.gap),
        ],
        const SizedBox(height: AppSizes.s16),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement, required this.earned});

  final Achievement achievement;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.appLanguage;
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    final status =
        (earned ? ShellTexts.achievementEarned : ShellTexts.achievementLocked)
            .resolve(lang);
    final title = achievement.title(l);
    final body = achievement.body(l);
    return AppCard(
      color: earned ? t.successContainer : null,
      semanticsLabel: '$title. $status. $body',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            earned ? achievement.iconData : Icons.lock_outline,
            color: earned ? t.success : t.onSurface2,
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.labelLarge),
                Text(
                  status,
                  style: theme.bodySmall?.copyWith(
                    color: earned ? t.success : t.onSurface2,
                  ),
                ),
                const SizedBox(height: AppSizes.s4),
                Text(body, style: theme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
