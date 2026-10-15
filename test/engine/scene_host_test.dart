import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/progress/lesson_progress.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';

import '../support/support.dart';
import 'harness.dart';

/// Reports `progress` on pointer-down of the target (first tap of a double tap).
class _ProgressTapScene extends SceneSpec {
  const _ProgressTapScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => Center(
    child: SimTarget(
      id: 'btn',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ctx.report(const UserAction('btn', GestureKind.progress)),
        child: const SizedBox(width: 120, height: 120),
      ),
    ),
  );
}

Offset _corner(WidgetTester tester) =>
    tester.getTopLeft(find.byType(Scaffold)) + const Offset(40, 130);

Future<void> startAt(
  WidgetTester tester,
  LessonStep step, {
  StepPresentation? p,
}) async {
  await pumpLesson(
    tester,
    catalog: tcatalog([
      tlesson('t.one', [step]),
    ]),
  );
  await begin(tester);
}

void main() {
  group('R4 background-miss detector', () {
    testWidgets('a background tap is a miss after 350 ms (simulator)', (
      tester,
    ) async {
      final s = await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      // inside the scene frame, away from the button
      final frame = tester.getRect(find.byType(Scaffold));
      final p = Offset(frame.left + 40, frame.top + 150);
      await tester.tapAt(p);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Почти получилось'), findsNothing);
      await tester.pump(const Duration(milliseconds: 60));
      await settle(tester);
      expect(find.text('Почти получилось'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(s.progress.of('t.one')!.steps['s1']!.misses, 1);
    });

    testWidgets('a tap on the target is not a miss', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tapScene(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Отлично!'), findsOneWidget);
      expect(find.text('Почти получилось'), findsNothing);
    });

    testWidgets('a drag (>18 dp) is not a tap', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      final p = _corner(tester);
      await tester.dragFrom(p, const Offset(60, 0));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Почти получилось'), findsNothing);
    });

    testWidgets('a long press (>500 ms) is not a tap', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      final g = await tester.startGesture(_corner(tester));
      await tester.pump(const Duration(milliseconds: 600));
      await g.up();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Почти получилось'), findsNothing);
    });

    testWidgets('progress on the first tap prevents the miss', (tester) async {
      await startAt(tester, tstep('s1', const _ProgressTapScene()));
      final scene = find.byType(SimTarget);
      await tester.tap(scene);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Почти получилось'), findsNothing);
    });

    testWidgets('no miss in the panel presentation', (tester) async {
      await startAt(
        tester,
        tstep('s1', const TapScene(), presentation: StepPresentation.panel),
      );
      await tester.tapAt(_corner(tester) + const Offset(0, 60));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Почти получилось'), findsNothing);
    });

    testWidgets('the miss timer is cancelled on dispose', (tester) async {
      await pumpLesson(tester, catalog: threeStepCatalog());
      await begin(tester);
      await tester.tapAt(_corner(tester));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  testWidgets('a report from a stale scene (after Дальше) is dropped', (
    tester,
  ) async {
    final s = await pumpLesson(tester, catalog: threeStepCatalog());
    await begin(tester);
    await tapScene(tester);
    await tapText(tester, 'Дальше');
    expect(
      s.progress.of('t.one')!.steps['s1'],
      isA<StepRecord>().having((r) => r.misses, 'misses', 0),
    );
  });
}
