import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/progress/lesson_progress.dart';

import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';

import '../support/support.dart';
import 'harness.dart';

void main() {
  group('lesson flow', () {
    testWidgets('intro shows lesson texts and no help bar; Начать starts', (
      tester,
    ) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      expect(find.text('Вступление текст'), findsOneWidget);
      expect(find.text('Чему научимся?'), findsOneWidget);
      expect(find.text('Подсказка'), findsNothing);
      await begin(tester);
      expect(find.text('Шаг 1 из 3'), findsOneWidget);
      expect(find.text('Нажмите'), findsOneWidget);
      expect(find.text('Подсказка'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);
    });

    testWidgets('match shows the success card; Дальше advances', (
      tester,
    ) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tapScene(tester);
      expect(find.text('Отлично!'), findsOneWidget);
      await tapText(tester, 'Дальше');
      expect(find.text('Шаг 2 из 3'), findsOneWidget);
      expect(find.text('Отлично!'), findsNothing);
    });

    testWidgets('a miss shows «Почти получилось», never a cross; no sound', (
      tester,
    ) async {
      final backend = FakeAudioBackend();
      final s = testServices(backend: backend);
      await pumpLesson(tester, catalog: threeStepCatalog(), services: s);
      await begin(tester);
      // tap on the empty scene background -> miss after 350 ms
      await tester.tapAt(
        tester.getTopLeft(find.byType(Scaffold)) + const Offset(180, 330),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      expect(find.text('Почти получилось'), findsOneWidget);
      expect(find.text('Попробуйте ещё'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(backend.played, isEmpty);
    });

    testWidgets('no countdown or timer text anywhere', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tester.pump(const Duration(seconds: 16));
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .join(' ');
      expect(RegExp(r'\d+\s*(с\b|сек|s\b|:\d\d)').hasMatch(texts), isFalse);
    });

    testWidgets('autoAdvance skips the success card', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog(autoAdvance: true));
      await begin(tester);
      await tapScene(tester);
      expect(find.text('Отлично!'), findsNothing);
      expect(find.text('Шаг 2 из 3'), findsOneWidget);
    });

    testWidgets('«Повторить» builds a fresh scene', (tester) async {
      final cat = tcatalog([
        tlesson('t.one', [tstep('s1', const CounterScene())]),
      ]);
      await pumpLesson(tester, catalog: cat);
      await begin(tester);
      await tapText(tester, 'Taps 0');
      expect(find.text('Taps 1'), findsOneWidget);
      await tapText(tester, 'Повторить');
      expect(find.text('Taps 0'), findsOneWidget);
    });

    testWidgets('consecutive steps of the same scene type get fresh State', (
      tester,
    ) async {
      final cat = tcatalog([
        tlesson('t.one', [
          tstep('s1', const CounterScene()),
          tstep('s2', const CounterScene()),
        ]),
      ]);
      await pumpLesson(tester, catalog: cat);
      await begin(tester);
      await tapText(tester, 'Taps 0');
      await tapText(tester, 'Taps 1');
      await tapText(tester, 'Дальше');
      expect(find.text('Шаг 2 из 2'), findsOneWidget);
      expect(find.text('Taps 0'), findsOneWidget);
    });

    testWidgets('choice value is stored in progress data under the step id', (
      tester,
    ) async {
      final cat = tcatalog([
        tlesson('t.one', [
          tstep(
            's1',
            const _ChoiceScene(),
            expected: const ExpectedAction('choices', GestureKind.choice),
            autoAdvance: true,
            presentation: StepPresentation.panel,
          ),
          tstep('s2', const TapScene()),
        ]),
      ]);
      final s = await pumpLesson(tester, catalog: cat);
      await begin(tester);
      await tapText(tester, 'Choose B');
      await tester.pump();
      expect(s.progress.of('t.one')!.data['s1'], 'b');
      expect(find.text('Шаг 2 из 2'), findsOneWidget);
      expect(find.text('Tap'), findsOneWidget);
    });

    testWidgets('resume continues at the saved step with its data', (
      tester,
    ) async {
      final s = testServices();
      await s.progress.saveStep(
        't.one',
        1,
        's2',
        {'k': 'v'},
        {'s1': const StepRecord(misses: 1)},
      );
      await pumpLesson(tester, catalog: threeStepCatalog(), services: s);
      expect(find.text('Шаг 2 из 3'), findsOneWidget);
      expect(find.text('Вступление текст'), findsNothing);
    });

    testWidgets('resume: false starts at the intro', (tester) async {
      final s = testServices();
      await s.progress.saveStep('t.one', 1, 's2', {}, {});
      await pumpLesson(
        tester,
        catalog: threeStepCatalog(),
        services: s,
        resume: false,
      );
      expect(find.text('Вступление текст'), findsOneWidget);
    });

    testWidgets('step progress is saved while playing', (tester) async {
      final s = await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tapScene(tester);
      await tapText(tester, 'Дальше');
      final p = s.progress.of('t.one')!;
      expect(p.resumeStepId, 's2');
      expect(p.resumeStep, 1);
    });
  });

  group('exit flow', () {
    testWidgets('Назад opens the dialog; Остаться keeps the lesson', (
      tester,
    ) async {
      await pumpLauncherHome(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tapText(tester, 'Назад');
      expect(find.text('Выйти из урока?'), findsOneWidget);
      await tapText(tester, 'Остаться в уроке');
      expect(find.text('Выйти из урока?'), findsNothing);
      expect(find.text('Шаг 1 из 3'), findsOneWidget);
      // still accepting after the dialog closed
      await tapScene(tester);
      expect(find.text('Отлично!'), findsOneWidget);
    });

    testWidgets('Выйти saves the step and pops to the first route', (
      tester,
    ) async {
      final s = await pumpLauncherHome(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tapScene(tester);
      await tapText(tester, 'Дальше');
      await tapText(tester, 'Назад');
      await tapText(tester, 'Выйти');
      expect(find.text('Open'), findsOneWidget);
      expect(s.progress.of('t.one')!.resumeStepId, 's2');
    });

    testWidgets('system back shows the dialog during a step', (tester) async {
      await pumpLauncherHome(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Выйти из урока?'), findsOneWidget);
      expect(find.text('Open'), findsNothing);
    });

    testWidgets('Назад on the intro leaves without a dialog', (tester) async {
      await pumpLauncherHome(tester, catalog: threeStepCatalog());
      await tapText(tester, 'Назад');
      expect(find.text('Open'), findsOneWidget);
    });
  });

  group('summary', () {
    testWidgets(
      'lists done and to-repeat steps; Дальше opens the next lesson',
      (tester) async {
        final cat = tcatalog([
          tlesson('t.one', [
            tstep('s1', const TapScene()),
            tstep('s2', const TapScene()),
          ]),
          tlesson('t.two', [tstep('s1', const TapScene())]),
        ]);
        final s = await pumpLesson(tester, catalog: cat);
        await begin(tester);
        await tapScene(tester);
        await tapText(tester, 'Дальше');
        // miss on step 2
        await tester.tapAt(const Offset(180, 330));
        await tester.pump(const Duration(milliseconds: 400));
        await settle(tester);
        await tapScene(tester);
        await tapText(tester, 'Дальше');
        expect(find.text('Урок пройден'), findsOneWidget);
        expect(find.text('Получилось'), findsOneWidget);
        expect(find.text('Шаг s1'), findsOneWidget);
        expect(find.text('Стоит повторить'), findsOneWidget);
        expect(find.text('Шаг s2'), findsOneWidget);
        expect(
          find.text('Понадобилась подсказка или вторая попытка'),
          findsOneWidget,
        );
        expect(find.text('Подсказка'), findsNothing);
        expect(s.progress.of('t.one')!.completed, isTrue);
        await tapText(tester, 'Дальше');
        expect(find.text('Урок t.two'), findsWidgets);
        expect(find.text('Вступление текст'), findsOneWidget);
      },
    );

    testWidgets('last lesson: Дальше returns to the previous route', (
      tester,
    ) async {
      final cat = tcatalog([
        tlesson('t.one', [tstep('s1', const TapScene())]),
      ]);
      await pumpLauncherHome(tester, catalog: cat);
      await begin(tester);
      await tapScene(tester);
      await tapText(tester, 'Дальше');
      await tapText(tester, 'Дальше');
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('Пройти ещё раз restarts at step 1', (tester) async {
      final cat = tcatalog([
        tlesson('t.one', [tstep('s1', const TapScene())]),
      ]);
      await pumpLesson(tester, catalog: cat);
      await begin(tester);
      await tapScene(tester);
      await tapText(tester, 'Дальше');
      await tapText(tester, 'Пройти ещё раз');
      expect(find.text('Шаг 1 из 1'), findsOneWidget);
      expect(find.text('Подсказка'), findsOneWidget);
    });
  });

  testWidgets('kk language shows kk chrome', (tester) async {
    await pumpLesson(tester, catalog: threeStepCatalog(), lang: AppLanguage.kk);
    expect(find.text('Кіріспе мәтін'), findsOneWidget);
    await begin(tester, label: 'Бастау');
    expect(find.text('Басыңыз'), findsOneWidget);
    expect(find.text('Кеңес'), findsOneWidget);
  });

  testWidgets('launcher ignores unknown lesson ids', (tester) async {
    await pumpLauncherHome(
      tester,
      catalog: threeStepCatalog(),
      lessonId: 'nope.nope',
    );
    expect(find.text('Open'), findsOneWidget);
  });
}

class _ChoiceScene extends SceneSpec {
  const _ChoiceScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => SimTarget(
    id: 'choices',
    child: FilledButton(
      onPressed: () => ctx.report(
        const UserAction('choices', GestureKind.choice, value: 'b'),
      ),
      child: const Text('Choose B'),
    ),
  );
}
