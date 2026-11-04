import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_repository.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/features/common/selectable_tile.dart';
import 'package:kadam/features/settings/settings_screen.dart';

import '../support/support.dart';
import 'helpers.dart';

void main() {
  final ru = strings(AppLanguage.ru);
  final kk = strings(AppLanguage.kk);

  testWidgets('language, theme, text size apply immediately and persist', (
    tester,
  ) async {
    final services = servicesFor();
    await pumpApp(tester, const SettingsScreen(), services: services);
    expect(find.text(ru.settingsTitle), findsOneWidget);
    expect(find.text(ru.previewLabel), findsOneWidget);
    expect(find.text(ru.textSizeLabel(ru.textScaleNormal)), findsOneWidget);

    final sizeTiles = find.descendant(
      of: find.byType(SelectableTile),
      matching: find.text('А'),
    );
    await tapText(tester, sizeTiles.at(3));
    expect(services.settings.value.textScale, TextScaleStep.s200);
    expect(find.text(ru.textSizeLabel(ru.textScaleMax)), findsOneWidget);
    final ctx = tester.element(find.text(ru.settingsTitle));
    expect(MediaQuery.textScalerOf(ctx).scale(20), closeTo(40, 0.01));
    expectNoLayoutErrors(tester);
    await tapText(tester, sizeTiles.at(0));
    expect(MediaQuery.textScalerOf(ctx).scale(20), closeTo(20, 0.01));

    await tapText(tester, find.text(ru.themeHighContrast));
    expect(services.settings.value.theme, AppThemeMode.highContrast);
    expect(
      tester.element(find.text(ru.settingsTitle)).tokens.isHighContrast,
      isTrue,
    );

    await tapText(tester, find.text(ru.langKk));
    expect(services.settings.value.language, AppLanguage.kk);
    expect(find.text(kk.settingsTitle), findsOneWidget);
    expect(find.text(ru.settingsTitle), findsNothing);

    final saved = SettingsRepository(services.store).load();
    expect(saved.language, AppLanguage.kk);
    expect(saved.theme, AppThemeMode.highContrast);
  });

  testWidgets('voice auto-play, speed and sound/haptics toggles', (
    tester,
  ) async {
    final services = servicesFor();
    await pumpApp(tester, const SettingsScreen(), services: services);
    expect(services.settings.value.voiceAutoPlay, isFalse);
    await tapText(tester, find.text(ru.voiceAuto));
    expect(services.settings.value.voiceAutoPlay, isTrue);
    await tapText(tester, find.text(ru.voiceSlow));
    expect(services.settings.value.voiceSpeed, VoiceSpeed.slow);
    await tapText(tester, find.text(ru.voiceNormal));
    expect(services.settings.value.voiceSpeed, VoiceSpeed.normal);
    expect(services.settings.value.soundAndHaptics, isTrue);
    await tapText(tester, find.text(ru.soundHaptics));
    expect(services.settings.value.soundAndHaptics, isFalse);
    expect(find.text(ru.off), findsOneWidget);
  });

  testWidgets('reset progress asks first; cancel keeps, confirm clears', (
    tester,
  ) async {
    final services = servicesFor();
    await seedProgress(services);
    await pumpApp(tester, const SettingsScreen(), services: services);

    await tapText(tester, find.text(ru.resetProgress));
    expect(find.text(ru.resetTitle), findsOneWidget);
    await tapText(tester, find.text(ru.resetCancel));
    expect(find.text(ru.resetTitle), findsNothing);
    expect(services.progress.of('test_a.one'), isNotNull);

    await tapText(tester, find.text(ru.resetProgress));
    await tapText(tester, find.text(ru.resetConfirm));
    expect(services.progress.of('test_a.one'), isNull);
    expect(services.progress.of('test_a.two'), isNull);
    expect(services.progress.lastLessonId, isNull);
    // Settings are kept.
    expect(services.settings.value.onboardingCompleted, isTrue);
  });

  testWidgets('about text is shown', (tester) async {
    await pumpApp(tester, const SettingsScreen());
    await tester.ensureVisible(find.text(ru.about));
    expect(find.text(ru.aboutBody), findsOneWidget);
  });
}
