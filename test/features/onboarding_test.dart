import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_repository.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/primary_button.dart';
import 'package:kadam/features/root_gate.dart';
import 'package:kadam/features/shell/home_shell.dart';

import '../support/support.dart';
import 'helpers.dart';

void main() {
  final ru = strings(AppLanguage.ru);

  testWidgets('onboarding end to end persists settings and lands on Home', (
    tester,
  ) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    expect(find.text(ru.onbWelcome), findsOneWidget);
    expect(find.byType(HomeShell), findsNothing);

    await tapText(tester, find.text(ru.langRu));
    expect(services.settings.value.language, AppLanguage.ru);
    expect(find.text(ru.onbTextQuestion), findsOneWidget);
    expect(find.text(ru.onbSetupOf(1, 4)), findsOneWidget);

    await tapText(tester, find.text(ru.onbTextBigger));
    expect(services.settings.value.textScale, TextScaleStep.s125);
    expect(find.text(ru.onbTextCurrent(ru.textScaleLarge)), findsOneWidget);
    await tapText(tester, find.text(ru.onbTextSmaller));
    expect(services.settings.value.textScale, TextScaleStep.s100);
    await tapText(tester, find.text(ru.onbTextBigger));
    await tapText(tester, find.text(ru.onbTextYes));

    expect(find.text(ru.onbVoiceQuestion), findsOneWidget);
    await tapText(tester, find.text(ru.onbVoiceYes));
    expect(services.settings.value.voiceAutoPlay, isTrue);

    expect(find.text(ru.onbThemeQuestion), findsOneWidget);
    await tapText(tester, find.text(ru.themeHighContrast));
    expect(services.settings.value.theme, AppThemeMode.highContrast);
    expect(
      tester.element(find.text(ru.onbThemeQuestion)).tokens.isHighContrast,
      isTrue,
    );
    await tapText(tester, find.text(ru.next));

    expect(find.text(ru.onbSafeTitle), findsOneWidget);
    await tapText(tester, find.text(ru.next));

    expect(find.text(ru.onbFirstTapTitle), findsOneWidget);
    expect(find.text(ru.start), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_downward));
    await settle(tester);
    expect(find.text(ru.feedbackAlmostTitle), findsOneWidget);
    expect(find.text(ru.onbFirstTapAlmost), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
    await tapText(tester, find.text(ru.onbFirstTapButton));
    expect(find.text(ru.feedbackSuccessTitle), findsOneWidget);
    expect(services.settings.value.onboardingCompleted, isFalse);
    await tapText(tester, find.text(ru.start));

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text(ru.greeting), findsOneWidget);
    final saved = SettingsRepository(services.store).load();
    expect(saved.onboardingCompleted, isTrue);
    expect(saved.language, AppLanguage.ru);
    expect(saved.textScale, TextScaleStep.s125);
    expect(saved.voiceAutoPlay, isTrue);
    expect(saved.theme, AppThemeMode.highContrast);
  });

  testWidgets('choosing Kazakh switches the interface language at once', (
    tester,
  ) async {
    final kk = strings(AppLanguage.kk);
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(kk.langKk));
    expect(services.settings.value.language, AppLanguage.kk);
    expect(find.text(kk.onbTextQuestion), findsOneWidget);
  });

  testWidgets('back returns to the previous screen and keeps choices', (
    tester,
  ) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(ru.langRu));
    await tapText(tester, find.text(ru.onbTextBigger));
    await tapText(tester, find.text(ru.back));
    expect(find.text(ru.onbWelcome), findsOneWidget);
    expect(services.settings.value.textScale, TextScaleStep.s125);
  });

  testWidgets('text size step buttons are disabled at the ends', (
    tester,
  ) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(ru.langRu));
    final smaller = find.widgetWithText(OutlinedButton, ru.onbTextSmaller);
    expect(tester.widget<OutlinedButton>(smaller).onPressed, isNull);
  });

  testWidgets('voice demo is calmly unavailable without recordings', (
    tester,
  ) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(ru.langRu));
    await tapText(tester, find.text(ru.onbTextYes));
    expect(find.text(ru.voiceUnavailable), findsOneWidget);
    expect(find.text(ru.onbVoiceListen), findsNothing);
    expectNoLayoutErrors(tester);
  });

  testWidgets('voice demo button shows when the demo file is bundled', (
    tester,
  ) async {
    final services = AppServices.forTest(
      settings: const AppSettings(onboardingCompleted: false),
      audioAssets: {'assets/audio/ru/onb.voice_demo.mp3'},
    );
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(ru.langRu));
    await tapText(tester, find.text(ru.onbTextYes));
    expect(find.text(ru.onbVoiceListen), findsOneWidget);
    expectNoLayoutErrors(tester);
  });

  testWidgets('primary buttons are at least 64 dp tall', (tester) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpApp(tester, const RootGate(), services: services);
    await tapText(tester, find.text(ru.langRu));
    await tapText(tester, find.text(ru.onbTextYes));
    expect(
      tester.getSize(find.byType(PrimaryButton)).height,
      greaterThanOrEqualTo(64),
    );
  });
}
