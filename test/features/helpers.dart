import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';
import 'package:kadam/core/progress/lesson_progress.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';
import 'package:kadam/l10n/generated/app_localizations_kk.dart';
import 'package:kadam/l10n/generated/app_localizations_ru.dart';

import '../support/support.dart';

AppLocalizations strings(AppLanguage l) =>
    l == AppLanguage.kk ? AppLocalizationsKk() : AppLocalizationsRu();

/// Services with onboarding done, language/theme as given.
AppServices servicesFor({
  AppLanguage lang = AppLanguage.ru,
  AppThemeMode theme = AppThemeMode.light,
  bool onboardingCompleted = true,
}) => AppServices.forTest(
  settings: AppSettings(
    language: lang,
    theme: theme,
    onboardingCompleted: onboardingCompleted,
  ),
);

/// test_a.one is completed with a difficult step, test_a.two is in progress
/// at its second step.
Future<void> seedProgress(AppServices s) async {
  await s.progress.completeLesson('test_a.one', const {
    's1': StepRecord(misses: 2),
    's2': StepRecord(),
  });
  await s.progress.saveStep('test_a.two', 1, 's2', const {}, const {});
}

/// Scrolls [f] into view and taps it.
Future<void> tapText(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await settle(tester);
}

/// A catalog whose first module has an extra screen.
ModuleCatalog catalogWithExtra() {
  final base = testCatalog().modules;
  final a = base.first;
  return ModuleCatalog([
    LearningModule(
      id: a.id,
      title: a.title,
      shortTitle: a.shortTitle,
      description: a.description,
      icon: a.icon,
      lessons: a.lessons,
      extras: [
        ModuleExtra(
          id: 'test_a.memo',
          title: const LocalizedText(kk: 'Жадынама', ru: 'Памятка'),
          icon: Icons.menu_book,
          builder: (_) => const Scaffold(body: Text('Memo body')),
        ),
      ],
    ),
    ...base.skip(1),
  ]);
}
