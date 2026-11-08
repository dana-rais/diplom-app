import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/progress/progress_repository.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_repository.dart';
import 'package:kadam/engine/lesson_screen.dart';
import 'package:kadam/features/common/module_card.dart';
import 'package:kadam/features/root_gate.dart';
import 'package:kadam/features/shell/home_shell.dart';

import '../support/support.dart';
import 'driver.dart';
import 'helpers.dart';

final _ru = strings(AppLanguage.ru);
final _catalog = buildCatalog();

Lesson _lesson(String id) => _catalog.lessonById(id)!;

/// Home -> module card -> lesson tile.
Future<void> _openFromHome(WidgetTester tester, String lessonId) async {
  final module = _catalog.moduleOfLesson(lessonId)!;
  await tapFinder(tester, find.widgetWithText(ModuleCard, module.title.ru));
  await tapText(tester, _lesson(lessonId).title.ru);
  expect(find.byType(LessonScreen), findsOneWidget);
}

/// Progress as it is stored (what a restart would load).
ProgressSnapshot _stored(AppServices s) => ProgressRepository(s.store).load();

void main() {
  testWidgets('onboarding -> Home -> gestures.tap -> progress and Home', (
    tester,
  ) async {
    final services = servicesFor(onboardingCompleted: false);
    await pumpReal(tester, const RootGate(), services: services);

    expect(find.text(_ru.onbWelcome), findsOneWidget);
    await tapText(tester, _ru.langRu);
    await tapText(tester, _ru.onbTextYes);
    await tapText(tester, _ru.onbVoiceNo);
    await tapText(tester, _ru.next); // theme
    await tapText(tester, _ru.next); // safe to err
    await tapText(tester, _ru.onbFirstTapButton);
    await tapText(tester, _ru.start);
    expect(find.byType(HomeShell), findsOneWidget);
    expect(SettingsRepository(services.store).load().onboardingCompleted, true);
    expect(find.text(_ru.moduleNotStarted(7)), findsOneWidget);

    await _openFromHome(tester, 'gestures.tap');
    await driveLesson(tester, _lesson('gestures.tap'), AppLanguage.ru);

    final done = services.progress.of('gestures.tap')!;
    expect(done.completed, isTrue);
    expect(done.resumeStep, isNull);
    expect(_stored(services).lessons['gestures.tap']!.completed, isTrue);

    await tapText(tester, _ru.toHome);
    expect(find.byType(LessonScreen), findsNothing);
    expect(find.text(_ru.moduleProgress(1, 7)), findsOneWidget);
  });

  for (final id in [
    'gestures.tap',
    'messenger.call_contact',
    'messenger.send_text',
    'govbank.pay_utilities',
    'cyber.bank_call',
  ]) {
    testWidgets('$id: real gestures to the summary, progress persisted', (
      tester,
    ) async {
      final services = servicesFor();
      await pumpReal(tester, const RootGate(), services: services);
      await _openFromHome(tester, id);
      await driveLesson(tester, _lesson(id), AppLanguage.ru);
      expect(_stored(services).lessons[id]!.completed, isTrue);
      final steps = _stored(services).lessons[id]!.steps;
      expect(steps.length, _lesson(id).steps.length);

      await tapText(tester, _ru.toHome);
      final module = _catalog.moduleOfLesson(id)!;
      expect(
        find.text(_ru.moduleProgress(1, module.lessons.length)),
        findsOneWidget,
      );
    });
  }

  testWidgets('summary «Дальше» opens the next lesson of the module', (
    tester,
  ) async {
    final services = servicesFor();
    await pumpReal(tester, const RootGate(), services: services);
    await _openFromHome(tester, 'govbank.pay_utilities');
    await driveLesson(tester, _lesson('govbank.pay_utilities'), AppLanguage.ru);
    await tapText(tester, _ru.next);
    expect(
      find.text(_lesson('govbank.order_certificate').intro.ru),
      findsOneWidget,
    );
  });

  testWidgets('exit mid-lesson saves progress; Home continues at that step', (
    tester,
  ) async {
    final services = servicesFor();
    await pumpReal(tester, const RootGate(), services: services);
    final lesson = _lesson('gestures.tap');
    await _openFromHome(tester, lesson.id);
    await tapText(tester, _ru.start);
    await actStep(tester, lesson, lesson.steps[0], AppLanguage.ru);
    await tapText(tester, _ru.next); // now on step 2
    expect(find.text(_ru.stepOf(2, 3)), findsOneWidget);

    await tapText(tester, _ru.back);
    expect(find.text(_ru.exitTitle), findsOneWidget);
    await tapText(tester, _ru.exitLeave);
    expect(find.byType(LessonScreen), findsNothing);
    await tester.pump();

    final saved = _stored(services).lessons[lesson.id]!;
    expect(saved.completed, isFalse);
    expect(saved.resumeStep, 1);

    // Leaving goes straight Home; «Продолжить урок» resumes.
    expect(find.text(_ru.continueLesson), findsOneWidget);
    await tapText(tester, _ru.continueLesson);
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text(_ru.stepOf(2, 3)), findsOneWidget);
    expect(find.text(lesson.steps[1].instruction.ru), findsAtLeastNWidgets(1));
  });

  testWidgets('resume works after a restart (fresh services, same store)', (
    tester,
  ) async {
    final first = servicesFor();
    final lesson = _lesson('messenger.call_contact');
    await first.progress.saveStep(lesson.id, 1, lesson.steps[1].id, {}, {});
    final second = AppServices.forTest(
      store: first.store,
      settings: first.settings.value,
    );
    await pumpReal(tester, const RootGate(), services: second);
    expect(find.text(_ru.continueLesson), findsOneWidget);
    await tapText(tester, _ru.continueLesson);
    expect(find.text(_ru.stepOf(2, 3)), findsOneWidget);
  });

  testWidgets('Kazakh, 320x640 @2.0 high contrast: govbank PIN flow', (
    tester,
  ) async {
    final services = servicesFor(
      lang: AppLanguage.kk,
      theme: AppThemeMode.highContrast,
    );
    final lesson = _lesson('govbank.bank_login');
    await pumpReal(
      tester,
      LessonScreen(lessonId: lesson.id),
      services: services,
      size: const Size(320, 640),
      scale: 2.0,
    );
    await settle(tester);
    await driveLesson(tester, lesson, AppLanguage.kk);
    expectNoLayoutErrors(tester);
    expect(services.progress.of(lesson.id)!.completed, isTrue);
  });
}
