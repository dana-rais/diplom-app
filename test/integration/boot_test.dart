import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/widgets/voice_button.dart';
import 'package:kadam/engine/lesson_screen.dart';
import 'package:kadam/features/root_gate.dart';

import '../support/support.dart';
import 'driver.dart';
import 'helpers.dart';

void main() {
  final ru = strings(AppLanguage.ru);

  testWidgets('boot with zero audio files: Home voice button is unavailable', (
    tester,
  ) async {
    await pumpReal(tester, const RootGate());
    await settle(tester);
    expectNoLayoutErrors(tester);
    expect(find.byType(VoiceButton), findsWidgets);
    expect(find.text(ru.voiceUnavailable), findsWidgets);
    expect(find.text(ru.voicePlay), findsNothing);
  });

  testWidgets('zero audio: lesson intro and step voice unavailable', (
    tester,
  ) async {
    await pumpReal(tester, const RootGate());
    await tapText(tester, ru.start); // Home «Начать» opens the first lesson
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text(ru.voiceUnavailable), findsWidgets);
    expect(find.text(ru.voicePlay), findsNothing);
    await tapText(tester, ru.start);
    expect(find.text(ru.voiceUnavailable), findsWidgets);
    expect(find.text(ru.voicePlay), findsNothing);
    expectNoLayoutErrors(tester);
  });

  testWidgets('a bundled file makes exactly that voice button available', (
    tester,
  ) async {
    final services = servicesWithAudio(
      audioAssets: {'assets/audio/ru/gestures.tap.intro.mp3'},
    );
    await pumpReal(
      tester,
      const LessonScreen(lessonId: 'gestures.tap'),
      services: services,
    );
    await settle(tester);
    expect(find.text(ru.voicePlay), findsOneWidget);
  });

  testWidgets('PIN pad (tall target) with spotlight at help 2 and 3 in '
      'kk 320x640 @2.0 does not throw and stays usable', (tester) async {
    final services = servicesFor(
      lang: AppLanguage.kk,
      theme: AppThemeMode.highContrast,
    );
    await services.progress.saveStep(
      'govbank.bank_login',
      4,
      'pin_create',
      {},
      {},
    );
    await pumpReal(
      tester,
      const LessonScreen(lessonId: 'govbank.bank_login'),
      services: services,
      size: const Size(320, 640),
      scale: 2.0,
    );
    await settle(tester);
    final kk = strings(AppLanguage.kk);
    for (var level = 2; level <= 3; level++) {
      await tester.tap(find.text(kk.hint).first);
      await settle(tester);
      expectNoLayoutErrors(tester);
      expect(simTarget('pin_pad'), findsOneWidget, reason: 'level $level');
    }
    await typeDigits(tester, 'pin_pad', '1234');
    expect(find.text(kk.feedbackSuccessTitle), findsOneWidget);
    expectNoLayoutErrors(tester);
  });
}
