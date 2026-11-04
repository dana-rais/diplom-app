import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/features/common/module_card.dart';
import 'package:kadam/features/difficult/difficult_screen.dart';
import 'package:kadam/features/module_lessons/module_lessons_screen.dart';
import 'package:kadam/features/progress/progress_screen.dart';
import 'package:kadam/features/root_gate.dart';
import 'package:kadam/features/settings/settings_screen.dart';

import '../support/support.dart';
import 'helpers.dart';

void main() {
  final ru = strings(AppLanguage.ru);
  final kk = strings(AppLanguage.kk);

  testWidgets('empty Home: start card, 2 module cards, no repeat card', (
    tester,
  ) async {
    final launcher = FakeLessonLauncher();
    await pumpApp(tester, const RootGate(), launcher: launcher);
    expect(find.text(ru.greeting), findsOneWidget);
    expect(find.text(ru.continueLesson), findsNothing);
    expect(find.text(ru.start), findsOneWidget);
    expect(find.widgetWithText(ModuleCard, 'Проба А'), findsOneWidget);
    expect(find.widgetWithText(ModuleCard, 'Проба Б'), findsOneWidget);
    expect(find.text(ru.moduleNotStarted(3)), findsOneWidget);
    expect(find.text(ru.moduleNotStarted(1)), findsOneWidget);
    expect(find.textContaining(ru.difficultTitle), findsNothing);

    await tapText(tester, find.text(ru.start));
    expect(launcher.opened, [(lessonId: 'test_a.one', resume: true)]);
  });

  testWidgets('in-progress Home: continue card resumes, card progress', (
    tester,
  ) async {
    final launcher = FakeLessonLauncher();
    final services = servicesFor();
    await seedProgress(services);
    await pumpApp(
      tester,
      const RootGate(),
      services: services,
      launcher: launcher,
    );
    expect(find.text(ru.continueHere), findsOneWidget);
    expect(find.text('Урок test_a.two'), findsOneWidget);
    expect(find.text(ru.stepOf(2, 3)), findsOneWidget);
    expect(find.text(ru.moduleProgress(1, 3)), findsOneWidget);
    expect(find.text(ru.repeatDifficult(1)), findsOneWidget);

    await tapText(tester, find.text(ru.continueLesson));
    expect(launcher.opened, [(lessonId: 'test_a.two', resume: true)]);
  });

  testWidgets('Home in Kazakh uses Kazakh strings', (tester) async {
    final services = servicesFor(lang: AppLanguage.kk);
    await seedProgress(services);
    await pumpApp(tester, const RootGate(), services: services);
    expect(find.text(kk.greeting), findsOneWidget);
    expect(find.text(kk.continueLesson), findsOneWidget);
    expect(find.text(kk.moduleProgress(1, 3)), findsOneWidget);
    expect(find.text('Сынақ А'), findsOneWidget);
  });

  testWidgets('module list: statuses, lesson tap opens with resume', (
    tester,
  ) async {
    final launcher = FakeLessonLauncher();
    final services = servicesFor();
    await seedProgress(services);
    await pumpApp(
      tester,
      const RootGate(),
      services: services,
      launcher: launcher,
    );
    await tapText(tester, find.widgetWithText(ModuleCard, 'Проба А'));
    expect(find.byType(ModuleLessonsScreen), findsOneWidget);
    expect(find.text(ru.lessonStatusDone), findsOneWidget);
    expect(find.text(ru.lessonStatusResume(2, 3)), findsOneWidget);
    expect(find.text(ru.lessonStatusNew), findsOneWidget);

    await tapText(tester, find.text('Урок test_a.two'));
    expect(launcher.opened, [(lessonId: 'test_a.two', resume: true)]);

    await tapText(tester, find.text(ru.back));
    expect(find.byType(ModuleLessonsScreen), findsNothing);
  });

  testWidgets('module extras open their own screen', (tester) async {
    await pumpApp(tester, const RootGate(), catalog: catalogWithExtra());
    await tapText(tester, find.widgetWithText(ModuleCard, 'Проба А'));
    expect(find.text('Дополнительные материалы'), findsOneWidget);
    await tapText(tester, find.text('Памятка'));
    expect(find.text('Memo body'), findsOneWidget);
  });

  testWidgets('repeat difficult: list opens lessons from the start', (
    tester,
  ) async {
    final launcher = FakeLessonLauncher();
    final services = servicesFor();
    await seedProgress(services);
    await pumpApp(
      tester,
      const RootGate(),
      services: services,
      launcher: launcher,
    );
    await tapText(tester, find.text(ru.repeatDifficult(1)));
    expect(find.byType(DifficultScreen), findsOneWidget);
    await tapText(tester, find.text('Урок test_a.one'));
    expect(launcher.opened, [(lessonId: 'test_a.one', resume: false)]);
  });

  testWidgets('difficult list is calm when empty', (tester) async {
    await pumpApp(tester, const DifficultScreen());
    expect(find.text(ru.difficultEmpty), findsOneWidget);
  });

  testWidgets('bottom nav switches tabs and keeps labels', (tester) async {
    await pumpApp(tester, const RootGate());
    expect(find.text(ru.navHome), findsOneWidget);
    await tapText(tester, find.text(ru.navProgress));
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.text(ru.progressEmpty), findsOneWidget);
    await tapText(tester, find.text(ru.navSettings));
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tapText(tester, find.text(ru.navHome));
    expect(find.text(ru.greeting), findsOneWidget);
  });

  testWidgets('progress tab reflects ProgressController', (tester) async {
    final services = servicesFor();
    await seedProgress(services);
    await pumpApp(tester, const ProgressScreen(), services: services);
    expect(find.text('Пройдено уроков: 1 из 4'), findsOneWidget);
    expect(find.text(ru.achFirstLessonTitle), findsOneWidget);
    expect(find.text('Получено'), findsOneWidget);
    expect(find.text('Ещё впереди'), findsNWidgets(4));
    expect(find.byIcon(Icons.close), findsNothing);
    await services.progress.completeLesson('test_b.one', const {});
    await tester.pump();
    expect(find.text('Пройдено уроков: 2 из 4'), findsOneWidget);
  });
}
