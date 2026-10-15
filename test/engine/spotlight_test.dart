import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/scene_context.dart';
import 'package:kadam/core/sim_api/scene_spec.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/engine/spotlight/finger_hint.dart';

import '../support/support.dart';
import 'harness.dart';

final ringFinder = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('ring-'),
);

/// Target `a` always; target `b` appears after tapping «Show».
class _SwapScene extends SceneSpec {
  const _SwapScene();

  @override
  Widget build(BuildContext context, SceneContext ctx) => _Swap(ctx: ctx);
}

class _Swap extends StatefulWidget {
  const _Swap({required this.ctx});

  final SceneContext ctx;

  @override
  State<_Swap> createState() => _SwapState();
}

class _SwapState extends State<_Swap> {
  bool show = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      SimTarget(
        id: 'a',
        child: FilledButton(
          onPressed: () =>
              widget.ctx.report(const UserAction('a', GestureKind.tap)),
          child: const Text('A'),
        ),
      ),
      TextButton(
        onPressed: () {
          setState(() => show = true);
          widget.ctx.report(const UserAction('show', GestureKind.progress));
        },
        child: const Text('Show'),
      ),
      if (show)
        SimTarget(
          id: 'b',
          child: FilledButton(
            onPressed: () =>
                widget.ctx.report(const UserAction('b', GestureKind.tap)),
            child: const Text('B'),
          ),
        ),
    ],
  );
}

Future<void> levelUp(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.text('Подсказка'));
    await settle(tester);
  }
}

Future<void> startStep(
  WidgetTester tester,
  LessonStep step, {
  bool reduceMotion = true,
  Size size = const Size(360, 800),
  double scale = 1.0,
}) async {
  await pumpLesson(
    tester,
    catalog: tcatalog([
      tlesson('t.one', [step]),
    ]),
    reduceMotion: reduceMotion,
    size: size,
    scale: scale,
  );
  await begin(tester);
}

void main() {
  group('spotlight levels', () {
    testWidgets(
      'level 1: nothing; level 2: ring on the target; level 3: finger',
      (tester) async {
        await startStep(tester, tstep('s1', const TapScene()));
        expect(ringFinder, findsNothing);
        await levelUp(tester, 1);
        expect(ringFinder, findsOneWidget);
        final ring = tester.getCenter(ringFinder);
        final btn = tester.getCenter(find.text('Tap'));
        expect((ring - btn).distance, lessThan(30));
        expect(find.byType(FingerHint), findsNothing);
        await levelUp(tester, 1);
        expect(find.byType(FingerHint), findsOneWidget);
        expectNoLayoutErrors(tester);
      },
    );

    testWidgets('a miss twice reaches level 2 and shows the ring', (
      tester,
    ) async {
      await startStep(tester, tstep('s1', const TapScene()));
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(const Offset(60, 190));
        await tester.pump(const Duration(milliseconds: 400));
        await settle(tester);
      }
      expect(ringFinder, findsOneWidget);
    });

    testWidgets('initialHelpLevel 2 shows the ring from the start', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep('s1', const TapScene(), initialHelpLevel: 2),
      );
      expect(ringFinder, findsOneWidget);
    });

    testWidgets('spotlight is hidden in the success state', (tester) async {
      await startStep(tester, tstep('s1', const TapScene()));
      await levelUp(tester, 2);
      await tapScene(tester);
      expect(ringFinder, findsNothing);
      expect(find.byType(FingerHint), findsNothing);
    });
  });

  group('R6 target resolution', () {
    testWidgets(
      'hintTargetId is used when the expected target is not mounted',
      (tester) async {
        await startStep(
          tester,
          tstep(
            's1',
            const _SwapScene(),
            expected: const ExpectedAction('b', GestureKind.tap),
            hintTargetId: 'a',
            initialHelpLevel: 2,
          ),
        );
        expect(ringFinder, findsOneWidget);
        expect(
          (tester.getCenter(ringFinder) - tester.getCenter(find.text('A')))
              .distance,
          lessThan(30),
        );
        // B appears -> the spotlight switches to the expected target
        await tapText(tester, 'Show');
        expect(find.text('B'), findsOneWidget);
        expect(
          (tester.getCenter(ringFinder) - tester.getCenter(find.text('B')))
              .distance,
          lessThan(30),
        );
      },
    );

    testWidgets('no hole and a centred finger when nothing is mounted', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep(
          's1',
          const TapScene(),
          expected: const ExpectedAction('ghost', GestureKind.tap),
          initialHelpLevel: 3,
        ),
      );
      expect(ringFinder, findsNothing);
      expect(find.byType(FingerHint), findsOneWidget);
      expectNoLayoutErrors(tester);
    });

    testWidgets('panel: ensureVisible scrolls to the target at level 2', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep(
          's1',
          const FarTargetScene(),
          expected: const ExpectedAction('far', GestureKind.tap),
          presentation: StepPresentation.panel,
        ),
      );
      final sc = tester.state<ScrollableState>(find.byType(Scrollable).first);
      expect(sc.position.pixels, 0);
      await levelUp(tester, 1);
      expect(sc.position.pixels, greaterThan(300));
      expect(ringFinder, findsOneWidget);
      expectNoLayoutErrors(tester);
    });

    testWidgets('a target taller than the viewport does not throw', (
      tester,
    ) async {
      for (final p in [StepPresentation.panel, StepPresentation.simulator]) {
        await startStep(
          tester,
          tstep(
            's1',
            const TallTargetScene(),
            expected: const ExpectedAction('pad', GestureKind.tap),
            presentation: p,
          ),
        );
        await levelUp(tester, 2);
        expectNoLayoutErrors(tester);
        await levelUp(tester, 1);
        expectNoLayoutErrors(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('panel action target: ring on «Выбрать», tap completes', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep(
          's1',
          const TapScene(),
          expected: const ExpectedAction(kPanelActionTarget, GestureKind.tap),
          panelAction: const LocalizedText(kk: 'Таңдау', ru: 'Выбрать'),
          initialHelpLevel: 3,
        ),
      );
      expect(find.text('Выбрать'), findsOneWidget);
      expect(ringFinder, findsNothing); // the overlay leaves it to the panel
      expect(find.byType(FingerHint), findsOneWidget);
      await tapText(tester, 'Выбрать');
      expect(find.text('Отлично!'), findsOneWidget);
    });
  });

  group('R7 animation and settle', () {
    testWidgets('reduce-motion at level 3 settles with pumpAndSettle', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep('s1', const TapScene(), initialHelpLevel: 3),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FingerHint), findsOneWidget);
    });

    testWidgets('with motion, pumpAndSettle still terminates (3 cycles)', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep('s1', const TapScene(), initialHelpLevel: 3),
        reduceMotion: false,
      );
      await tester.pumpAndSettle();
      await levelUp(tester, 1); // hintPulse replays the cycles
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
    });

    testWidgets('unmounting at level 3 with motion leaves nothing pending', (
      tester,
    ) async {
      await startStep(
        tester,
        tstep('s1', const TapScene(), initialHelpLevel: 3),
        reduceMotion: false,
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('#2: level 3 then Повторить does not throw', (tester) async {
      await startStep(
        tester,
        tstep('s1', const TapScene(), initialHelpLevel: 3),
        reduceMotion: false,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Повторить'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      expect(ringFinder, findsOneWidget);
      expect(find.text('Tap'), findsOneWidget);
    });

    testWidgets('#2 with reduce-motion at levels 2 and 3', (tester) async {
      await startStep(tester, tstep('s1', const TapScene()));
      await levelUp(tester, 2);
      await tapText(tester, 'Повторить');
      await tapText(tester, 'Повторить');
      expectNoLayoutErrors(tester);
    });

    testWidgets(
      'success card appears without a transition under reduce-motion',
      (tester) async {
        await startStep(tester, tstep('s1', const TapScene()));
        await tester.tap(find.text('Tap'));
        await tester.pump();
        await tester.pump();
        expect(find.text('Дальше').hitTestable(), findsOneWidget);
      },
    );
  });
}
