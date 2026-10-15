import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/engine/engine_lesson_launcher.dart';
import 'package:kadam/engine/lesson_screen.dart';

import '../support/support.dart';

const tapBtn = ExpectedAction('btn', GestureKind.tap);

LessonStep tstep(
  String id,
  SceneSpec scene, {
  ExpectedAction expected = tapBtn,
  StepPresentation presentation = StepPresentation.simulator,
  bool autoAdvance = false,
  int initialHelpLevel = 1,
  String? hintTargetId,
  GestureKind? hintKind,
  LocalizedText? panelAction,
  String instruction = 'Нажмите',
  String instructionKk = 'Басыңыз',
}) => LessonStep(
  id: id,
  scene: scene,
  expected: expected,
  instruction: LocalizedText(kk: instructionKk, ru: instruction),
  hint: const LocalizedText(kk: 'Тағы көріңіз', ru: 'Попробуйте ещё'),
  outcomeLabel: LocalizedText(kk: 'Қадам $id', ru: 'Шаг $id'),
  presentation: presentation,
  autoAdvance: autoAdvance,
  initialHelpLevel: initialHelpLevel,
  hintTargetId: hintTargetId,
  hintKind: hintKind,
  panelAction: panelAction,
);

Lesson tlesson(String id, List<LessonStep> steps) => Lesson(
  id: id,
  title: LocalizedText(kk: 'Сабақ $id', ru: 'Урок $id'),
  intro: const LocalizedText(kk: 'Кіріспе мәтін', ru: 'Вступление текст'),
  summary: const LocalizedText(kk: 'Қорытынды мәтін', ru: 'Итог текст'),
  steps: steps,
);

/// Module `t` with the given lessons (ids must start with `t.`).
ModuleCatalog tcatalog(List<Lesson> lessons) => ModuleCatalog([
  LearningModule(
    id: 't',
    title: const LocalizedText(kk: 'Модуль', ru: 'Модуль'),
    shortTitle: const LocalizedText(kk: 'Мод', ru: 'Мод'),
    description: const LocalizedText(kk: 'Сипаттама', ru: 'Описание'),
    icon: Icons.circle,
    lessons: lessons,
  ),
]);

/// Three-step tap lesson `t.one` (+ `t.two` after it).
ModuleCatalog threeStepCatalog({bool autoAdvance = false}) => tcatalog([
  tlesson('t.one', [
    for (final n in const ['s1', 's2', 's3'])
      tstep(n, const TapScene(), autoAdvance: autoAdvance),
  ]),
  tlesson('t.two', [tstep('s1', const TapScene())]),
]);

AppServices testServices({
  AppLanguage lang = AppLanguage.ru,
  AppThemeMode theme = AppThemeMode.light,
  Set<String> audioAssets = const {},
  FakeAudioBackend? backend,
  bool autoPlay = false,
}) => AppServices.forTest(
  settings: AppSettings(
    language: lang,
    theme: theme,
    onboardingCompleted: true,
    voiceAutoPlay: autoPlay,
  ),
  audioAssets: audioAssets,
  backend: backend,
);

/// Pumps the real [LessonScreen] (as `home`) of [lessonId].
Future<AppServices> pumpLesson(
  WidgetTester tester, {
  required ModuleCatalog catalog,
  String lessonId = 't.one',
  bool resume = true,
  Size size = const Size(360, 800),
  double scale = 1.0,
  AppLanguage lang = AppLanguage.ru,
  AppThemeMode theme = AppThemeMode.light,
  bool reduceMotion = true,
  AppServices? services,
  Set<String> audioAssets = const {},
}) async {
  final s =
      services ??
      testServices(lang: lang, theme: theme, audioAssets: audioAssets);
  await pumpApp(
    tester,
    LessonScreen(lessonId: lessonId, resume: resume),
    size: size,
    scale: scale,
    services: s,
    catalog: catalog,
    reduceMotion: reduceMotion,
  );
  await settle(tester);
  return s;
}

/// Home page with a button that opens [lessonId] through the real launcher.
Future<AppServices> pumpLauncherHome(
  WidgetTester tester, {
  required ModuleCatalog catalog,
  String lessonId = 't.one',
  AppServices? services,
}) async {
  final s = services ?? testServices();
  await pumpApp(
    tester,
    Builder(
      builder: (c) => Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () =>
                const EngineLessonLauncher().openLesson(c, lessonId),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
    services: s,
    catalog: catalog,
  );
  await tester.tap(find.text('Open'));
  await settle(tester);
  return s;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

/// Intro -> first step.
Future<void> begin(WidgetTester tester, {String label = 'Начать'}) =>
    tapText(tester, label);

/// Taps the scene's «Tap» button (a correct answer for [TapScene]).
Future<void> tapScene(WidgetTester tester) => tapText(tester, 'Tap');

/// A stateful scene: the 2nd tap on `btn` completes the step, the 1st reports
/// `progress`. Used to prove State never leaks between steps.
class CounterScene extends SceneSpec {
  const CounterScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => _Counter(ctx: ctx);
}

class _Counter extends StatefulWidget {
  const _Counter({required this.ctx});

  final SceneContext ctx;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: SimTarget(
      id: 'btn',
      child: FilledButton(
        onPressed: () {
          setState(() => taps++);
          if (taps >= 2) {
            widget.ctx.report(const UserAction('btn', GestureKind.tap));
          } else {
            widget.ctx.report(const UserAction('btn', GestureKind.progress));
          }
        },
        child: Text('Taps $taps'),
      ),
    ),
  );
}

/// Panel-presentation scene: tall filler, the target `far` at the bottom.
class FarTargetScene extends SceneSpec {
  const FarTargetScene({this.fillerHeight = 900});

  final double fillerHeight;

  @override
  Widget build(BuildContext context, SceneContext ctx) => Column(
    children: [
      SizedBox(height: fillerHeight),
      SimTarget(
        id: 'far',
        child: FilledButton(
          onPressed: () => ctx.report(const UserAction('far', GestureKind.tap)),
          child: const Text('Far'),
        ),
      ),
    ],
  );
}

/// A target taller than any viewport (a PIN-pad-like group).
class TallTargetScene extends SceneSpec {
  const TallTargetScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => SimTarget(
    id: 'pad',
    child: SizedBox(
      height: 2000,
      child: Center(
        child: FilledButton(
          onPressed: () => ctx.report(const UserAction('pad', GestureKind.tap)),
          child: const Text('Pad'),
        ),
      ),
    ),
  );
}
