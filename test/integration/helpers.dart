import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/app/text_scale.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/core/sim_api/target_registry.dart';
import 'package:kadam/engine/engine_lesson_launcher.dart';
import 'package:kadam/engine/views/scene_host.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';
import 'package:kadam/l10n/generated/app_localizations_kk.dart';
import 'package:kadam/l10n/generated/app_localizations_ru.dart';

import '../support/support.dart';

AppLocalizations strings(AppLanguage l) =>
    l == AppLanguage.kk ? AppLocalizationsKk() : AppLocalizationsRu();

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

/// Pumps [home] inside the REAL app: production catalog and the real engine
/// launcher.
Future<AppServices> pumpReal(
  WidgetTester tester,
  Widget home, {
  AppServices? services,
  Size size = const Size(360, 800),
  double scale = 1.0,
  AppLanguage lang = AppLanguage.ru,
  AppThemeMode theme = AppThemeMode.light,
}) => pumpApp(
  tester,
  home,
  services: services ?? servicesFor(lang: lang, theme: theme),
  catalog: buildCatalog(),
  launcher: const EngineLessonLauncher(),
  size: size,
  scale: scale,
);

/// The registry of the scene currently shown by the engine (null when no
/// scene is mounted).
TargetRegistry? sceneRegistry(WidgetTester tester) {
  final host = find.byType(SceneHost);
  if (host.evaluate().isEmpty) return null;
  final chrome = find.descendant(of: host, matching: find.byType(ChromeScale));
  if (chrome.evaluate().isEmpty) return null;
  return TargetScope.maybeOf(chrome.evaluate().first);
}

/// Finds a mounted `SimTarget` by id.
Finder simTarget(String id) =>
    find.byWidgetPredicate((w) => w is SimTarget && w.id == id);

AppServices servicesWithAudio({
  AppLanguage lang = AppLanguage.ru,
  required Set<String> audioAssets,
}) => AppServices.forTest(
  settings: AppSettings(language: lang, onboardingCompleted: true),
  audioAssets: audioAssets,
);
