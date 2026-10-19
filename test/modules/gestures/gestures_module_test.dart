import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/validation.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/sim_api/simulator_frame.dart';
import 'package:kadam/modules/gestures/gestures_module.dart';

import '../../support/support.dart';

const _lessonIds = [
  'gestures.tap',
  'gestures.double_tap',
  'gestures.long_press',
  'gestures.swipe',
  'gestures.scroll',
  'gestures.pinch_zoom',
  'gestures.drag',
];

Lesson _lesson(String id) =>
    gesturesModule.lessons.firstWhere((l) => l.id == id);

LessonStep _step(String lessonId, String stepId) =>
    _lesson(lessonId).steps.firstWhere((s) => s.id == stepId);

Future<FakeSceneContext> _load(
  WidgetTester tester,
  String lessonId,
  String stepId, {
  Size size = kSceneCompact,
  double scale = 1.5,
  AppThemeMode theme = AppThemeMode.light,
  AppLanguage lang = AppLanguage.ru,
}) {
  final step = _step(lessonId, stepId);
  return pumpScene(
    tester,
    step.scene,
    lesson: _lesson(lessonId),
    step: step,
    sceneSize: size,
    scale: scale,
    theme: theme,
    lang: lang,
  );
}

Finder _key(String k) => find.byKey(ValueKey(k));

/// The last reported action matches what the step expects.
void _expectMatch(FakeSceneContext ctx, {bool matches = true}) {
  expect(ctx.actions, isNotEmpty);
  expect(
    ctx.step.expected.matches(ctx.lastAction!),
    matches,
    reason:
        'last action: ${ctx.lastAction?.targetId} ${ctx.lastAction?.kind} '
        '${ctx.lastAction?.value}',
  );
}

List<UserAction> _finals(FakeSceneContext ctx) =>
    ctx.actions.where((a) => a.kind != GestureKind.progress).toList();

Future<void> _pinch(
  WidgetTester tester,
  FakeSceneContext ctx, {
  required double fromGap,
  required double toGap,
  bool release = true,
}) async {
  final c = tester.getCenter(_key('receipt'));
  final g1 = await tester.startGesture(c - Offset(fromGap / 2, 0));
  final g2 = await tester.startGesture(c + Offset(fromGap / 2, 0));
  await tester.pump();
  const steps = 12;
  final d = (toGap - fromGap) / 2 / steps;
  for (var i = 0; i < steps; i++) {
    await g1.moveBy(Offset(-d, 0));
    await g2.moveBy(Offset(d, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  if (!release) return;
  await g1.up();
  await tester.pump();
  // The first finger going up is not the end of the gesture.
  expect(_finals(ctx), isEmpty);
  await g2.up();
  await tester.pump();
}

void main() {
  test('module is valid and complete', () {
    expect(validateModule(gesturesModule), isEmpty);
    expect(gesturesModule.id, 'gestures');
    expect([for (final l in gesturesModule.lessons) l.id], _lessonIds);
    for (final l in gesturesModule.lessons) {
      expect(l.steps.length, inInclusiveRange(3, 3), reason: l.id);
    }
  });

  group('every scene renders and is accessible', () {
    final configs = <(String, Size, double, AppThemeMode, AppLanguage)>[
      (
        'compact 1.5 kk high contrast',
        kSceneCompact,
        1.5,
        AppThemeMode.highContrast,
        AppLanguage.kk,
      ),
      (
        'regular 1.0 ru light',
        kSceneRegular,
        1.0,
        AppThemeMode.light,
        AppLanguage.ru,
      ),
    ];
    for (final lesson in gesturesModule.lessons) {
      for (final step in lesson.steps) {
        for (final (name, size, scale, theme, lang) in configs) {
          testWidgets('${lesson.id}/${step.id} $name', (tester) async {
            final ctx = await _load(
              tester,
              lesson.id,
              step.id,
              size: size,
              scale: scale,
              theme: theme,
              lang: lang,
            );
            await settle(tester);
            expectNoLayoutErrors(tester);
            expectNoTruncatedText(tester);
            await expectA11y(tester);
            expectUniqueTargets(ctx.registry);

            final frame = tester.renderObject<RenderBox>(
              find.byType(SimulatorFrame),
            );
            expect(frame.size, size);
            final id = step.hintTargetId ?? step.expected.targetId;
            expect(
              ctx.registry.isMounted(step.expected.targetId) ||
                  ctx.registry.isMounted(id),
              isTrue,
            );
            final rect = ctx.registry.rectOf(id, frame);
            expect(rect, isNotNull, reason: 'target $id not laid out');
            expect(
              (Offset.zero & frame.size).contains(rect!.topLeft) &&
                  (Offset.zero & frame.size).contains(rect.bottomRight),
              isTrue,
              reason: 'target $id $rect is outside ${frame.size}',
            );
            expect(ctx.actions, isEmpty, reason: 'nothing reported on build');
          });
        }
      }
    }
  });

  group('tap', () {
    testWidgets('a single tap is reported at once, without a delay', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.tap', 'big');
      await tester.tap(_key('circle'));
      await tester.pump(); // one frame, no double-tap timeout
      expect(ctx.actions, hasLength(1));
      expect(ctx.lastAction!.kind, GestureKind.tap);
      _expectMatch(ctx);
    });

    testWidgets('pointer-down alone reports nothing', (tester) async {
      final ctx = await _load(tester, 'gestures.tap', 'big');
      final g = await tester.startGesture(tester.getCenter(_key('circle')));
      await tester.pump();
      expect(ctx.actions, isEmpty);
      await g.up();
      await tester.pump();
      expect(ctx.actions, hasLength(1));
    });

    for (final id in ['medium', 'small']) {
      testWidgets('$id: decoy reports its own id, target matches', (
        tester,
      ) async {
        final ctx = await _load(tester, 'gestures.tap', id);
        await tester.tap(_key('decoy_1'));
        await tester.pump();
        expect(ctx.lastAction!.targetId, 'decoy_1');
        _expectMatch(ctx, matches: false);
        await tester.tap(_key('decoy_2'));
        await tester.pump();
        _expectMatch(ctx, matches: false);
        await tester.tap(_key('circle'));
        await tester.pump();
        _expectMatch(ctx);
      });
    }

    testWidgets('the smallest target is at least 56 dp', (tester) async {
      await _load(tester, 'gestures.tap', 'small');
      expect(tester.getSize(_key('circle_shape')), const Size(56, 56));
    });
  });

  group('double tap', () {
    testWidgets('two quick taps: progress, then doubleTap on up', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'zoom_in');
      await tester.tap(_key('photo'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
      await tester.tap(_key('photo'));
      await tester.pump();
      expect(ctx.actions.map((a) => a.kind), [
        GestureKind.progress,
        GestureKind.doubleTap,
      ]);
      _expectMatch(ctx);
      expect(find.text('Увеличено'), findsOneWidget);
    });

    testWidgets('a single tap only reports progress', (tester) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'zoom_in');
      await tester.tap(_key('photo'));
      await tester.pump(const Duration(seconds: 2));
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
    });

    testWidgets('two taps too far apart in time are two first taps', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'zoom_in');
      await tester.tap(_key('photo'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(_key('photo'));
      await tester.pump();
      expect(_finals(ctx), isEmpty);
      expect(ctx.actions, hasLength(2));
    });

    testWidgets('pointer-down alone reports nothing', (tester) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'zoom_in');
      final g = await tester.startGesture(tester.getCenter(_key('photo')));
      await tester.pump();
      expect(ctx.actions, isEmpty);
      await g.up();
    });

    testWidgets('zoom out starts zoomed and double tap shrinks the photo', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'zoom_out');
      final before = tester.getSize(_key('photo'));
      await tester.tap(_key('photo'));
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(_key('photo'));
      await tester.pump();
      _expectMatch(ctx);
      expect(tester.getSize(_key('photo')).width, lessThan(before.width));
    });

    testWidgets('the other photo reports a plain tap', (tester) async {
      final ctx = await _load(tester, 'gestures.double_tap', 'flowers');
      await tester.tap(_key('photo_other'));
      await tester.pump();
      expect(ctx.lastAction, isNotNull);
      expect(ctx.lastAction!.targetId, 'photo_other');
      _expectMatch(ctx, matches: false);
    });
  });

  group('long press', () {
    testWidgets('hold until full, release reports longPress', (tester) async {
      final ctx = await _load(tester, 'gestures.long_press', 'hold');
      final g = await tester.startGesture(tester.getCenter(_key('circle')));
      await tester.pump();
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
      await tester.pump(const Duration(milliseconds: 1300));
      expect(_finals(ctx), isEmpty, reason: 'nothing final before pointer-up');
      expect(find.text('Отпустите'), findsOneWidget);
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
      expect(ctx.lastAction!.kind, GestureKind.longPress);
    });

    testWidgets('releasing early is a soft miss', (tester) async {
      final ctx = await _load(tester, 'gestures.long_press', 'hold');
      final g = await tester.startGesture(tester.getCenter(_key('circle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await g.up();
      await tester.pump();
      expect(ctx.lastAction!.kind, GestureKind.tap);
      _expectMatch(ctx, matches: false);
      // the ring is empty again
      expect(find.text('Держите палец'), findsOneWidget);
    });

    testWidgets('a quick tap on the decoy reports its own id', (tester) async {
      final ctx = await _load(tester, 'gestures.long_press', 'filled');
      await tester.tap(_key('decoy'));
      await tester.pump();
      expect(ctx.lastAction!.targetId, 'decoy');
      _expectMatch(ctx, matches: false);
    });

    testWidgets('small circle can be held', (tester) async {
      final ctx = await _load(tester, 'gestures.long_press', 'small');
      expect(tester.getSize(_key('circle')).width, greaterThanOrEqualTo(56));
      final g = await tester.startGesture(tester.getCenter(_key('circle')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1300));
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
    });
  });

  group('swipe', () {
    testWidgets('swipe left reports swipeLeft on pointer-up', (tester) async {
      final ctx = await _load(tester, 'gestures.swipe', 'left');
      final g = await tester.startGesture(tester.getCenter(_key('pager')));
      await g.moveBy(const Offset(-30, 0));
      await tester.pump();
      await g.moveBy(const Offset(-90, 0));
      await tester.pump();
      expect(_finals(ctx), isEmpty, reason: 'only progress while moving');
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
      expect(find.textContaining('2 / 3'), findsWidgets);
    });

    testWidgets('fling left matches, fling right does not', (tester) async {
      final ctx = await _load(tester, 'gestures.swipe', 'left');
      await tester.fling(_key('pager'), const Offset(200, 0), 800);
      await tester.pump();
      expect(ctx.lastAction!.kind, GestureKind.swipeRight);
      _expectMatch(ctx, matches: false);
      await tester.fling(_key('pager'), const Offset(-200, 0), 800);
      await tester.pump();
      _expectMatch(ctx);
    });

    testWidgets('right step starts on page 2 and swipe right matches', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.swipe', 'right');
      expect(find.textContaining('2 / 3'), findsWidgets);
      await tester.fling(_key('pager'), const Offset(200, 0), 800);
      await tester.pump();
      _expectMatch(ctx);
      expect(find.textContaining('1 / 3'), findsWidgets);
    });

    testWidgets('a short touch is a plain tap', (tester) async {
      final ctx = await _load(tester, 'gestures.swipe', 'left');
      await tester.tap(_key('pager'));
      await tester.pump();
      expect(ctx.lastAction!.kind, GestureKind.tap);
      _expectMatch(ctx, matches: false);
    });

    testWidgets('pointer-down alone reports nothing', (tester) async {
      final ctx = await _load(tester, 'gestures.swipe', 'left');
      final g = await tester.startGesture(tester.getCenter(_key('pager')));
      await tester.pump();
      expect(ctx.actions, isEmpty);
      await g.up();
    });

    for (final dx in [-200.0, 200.0]) {
      testWidgets('notification is dismissed by a swipe ($dx)', (tester) async {
        final ctx = await _load(tester, 'gestures.swipe', 'dismiss');
        await tester.fling(_key('notification'), Offset(dx, 0), 800);
        await tester.pump();
        _expectMatch(ctx);
        expect(find.text('Готово. Уведомлений нет'), findsOneWidget);
      });
    }

    testWidgets('a vertical swipe on the notification does not match', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.swipe', 'dismiss');
      await tester.fling(_key('notification'), const Offset(0, -150), 800);
      await tester.pump();
      expect(ctx.lastAction!.kind, GestureKind.swipeUp);
      _expectMatch(ctx, matches: false);
    });
  });

  group('scroll', () {
    testWidgets('scrolling the list down reports scroll/down once', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.scroll', 'down');
      final g = await tester.startGesture(tester.getCenter(_key('list')));
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(0, -25));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(_finals(ctx), isEmpty, reason: 'progress while scrolling');
      expect(ctx.actions, isNotEmpty);
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
      expect(ctx.lastAction!.value, 'down');
      await settle(tester);
      expect(_finals(ctx), hasLength(1));
    });

    testWidgets('a tap on an item is not a scroll', (tester) async {
      final ctx = await _load(tester, 'gestures.scroll', 'down');
      await tester.tap(_key('row_apple'));
      await tester.pump();
      expect(ctx.actions.single.targetId, 'item_apple');
      _expectMatch(ctx, matches: false);
    });

    testWidgets('find step: scrolling only reports progress, then tap pear', (
      tester,
    ) async {
      final step = _step('gestures.scroll', 'find');
      expect(step.hintTargetId, 'list');
      expect(step.hintKind, GestureKind.swipeUp);
      final ctx = await _load(tester, 'gestures.scroll', 'find');
      await tester.drag(_key('list'), const Offset(0, -120));
      await settle(tester);
      expect(ctx.actions, isNotEmpty);
      expect(_finals(ctx), isEmpty);
      await tester.dragUntilVisible(
        _key('row_pear'),
        _key('list'),
        const Offset(0, -80),
      );
      await settle(tester);
      expect(_finals(ctx), isEmpty);
      await tester.tap(_key('row_pear'));
      await tester.pump();
      expect(ctx.lastAction!.targetId, 'item_pear');
      _expectMatch(ctx);
    });

    testWidgets('find step: a wrong item is a miss', (tester) async {
      final ctx = await _load(tester, 'gestures.scroll', 'find');
      await tester.tap(_key('row_bread'));
      await tester.pump();
      expect(ctx.lastAction!.targetId, 'item_bread');
      _expectMatch(ctx, matches: false);
    });

    testWidgets('up step starts scrolled; dragging down reports scroll/up', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.scroll', 'up');
      expect(_key('row_apple').hitTestable(), findsNothing);
      await tester.drag(_key('list'), const Offset(0, 150));
      await tester.pump();
      _expectMatch(ctx);
      expect(ctx.lastAction!.value, 'up');
    });

    testWidgets('up step: scrolling further down is not reported', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.scroll', 'up');
      await tester.drag(_key('list'), const Offset(0, -150));
      await settle(tester);
      expect(_finals(ctx), isEmpty);
    });
  });

  group('pinch zoom', () {
    testWidgets('spreading two fingers reports in on the last pointer-up', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'zoom_in');
      await _pinch(tester, ctx, fromGap: 40, toGap: 240);
      _expectMatch(ctx);
      expect(ctx.lastAction!.value, 'in');
      expect(ctx.actions.first.kind, GestureKind.progress);
    });

    testWidgets('a small spread is a soft miss', (tester) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'zoom_in');
      await _pinch(tester, ctx, fromGap: 80, toGap: 100);
      expect(ctx.lastAction!.kind, GestureKind.pinchZoom);
      _expectMatch(ctx, matches: false);
    });

    testWidgets('one finger does not report a pinch', (tester) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'zoom_in');
      await tester.drag(_key('receipt'), const Offset(30, 0));
      await tester.pump();
      expect(ctx.actions, isEmpty);
    });

    testWidgets('pointer-down of two fingers only reports progress', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'zoom_in');
      final c = tester.getCenter(_key('receipt'));
      final g1 = await tester.startGesture(c - const Offset(20, 0));
      final g2 = await tester.startGesture(c + const Offset(20, 0));
      await tester.pump();
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
      await g1.up();
      await g2.up();
    });

    testWidgets('zoom out starts zoomed and pinching in reports out', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'zoom_out');
      await _pinch(tester, ctx, fromGap: 200, toGap: 20);
      _expectMatch(ctx);
      expect(ctx.lastAction!.value, 'out');
    });

    testWidgets('recipe step reports in', (tester) async {
      final ctx = await _load(tester, 'gestures.pinch_zoom', 'recipe');
      await _pinch(tester, ctx, fromGap: 40, toGap: 240);
      _expectMatch(ctx);
    });
  });

  group('drag', () {
    Future<TestGesture> grab(WidgetTester tester) async {
      final g = await tester.startGesture(tester.getCenter(_key('item')));
      await g.moveBy(const Offset(24, 0));
      await tester.pump();
      return g;
    }

    Future<void> dropAt(WidgetTester tester, TestGesture g, Offset to) async {
      final from = tester.getCenter(_key('item'));
      const steps = 8;
      for (var i = 1; i <= steps; i++) {
        await g.moveTo(Offset.lerp(from, to, i / steps)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    testWidgets('drag start reports progress, drop on the bin matches', (
      tester,
    ) async {
      final ctx = await _load(tester, 'gestures.drag', 'photo');
      final to = tester.getCenter(_key('bin_zone'));
      final g = await grab(tester);
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
      await dropAt(tester, g, to);
      expect(_finals(ctx), isEmpty, reason: 'nothing final before the drop');
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
      expect(ctx.lastAction!.value, 'bin');
      expect(_key('item'), findsNothing);
    });

    testWidgets('dropping nowhere reports none (a miss)', (tester) async {
      final ctx = await _load(tester, 'gestures.drag', 'photo');
      final g = await grab(tester);
      await dropAt(
        tester,
        g,
        tester.getCenter(_key('item')) + const Offset(0, 60),
      );
      await g.up();
      await tester.pump();
      expect(ctx.lastAction!.value, 'none');
      _expectMatch(ctx, matches: false);
      expect(_key('item'), findsOneWidget);
    });

    testWidgets('dropping on the decoy folder is not a match', (tester) async {
      final ctx = await _load(tester, 'gestures.drag', 'letter');
      expect(_key('box'), findsOneWidget);
      final to = tester.getCenter(_key('box'));
      final g = await grab(tester);
      await dropAt(tester, g, to);
      await g.up();
      await tester.pump();
      expect(ctx.lastAction!.value, 'box');
      _expectMatch(ctx, matches: false);
      // the correct drop still works afterwards
      final g2 = await grab(tester);
      await dropAt(tester, g2, tester.getCenter(_key('bin_zone')));
      await g2.up();
      await tester.pump();
      _expectMatch(ctx);
    });

    testWidgets('bin-first layout: drop on the bin matches', (tester) async {
      final ctx = await _load(tester, 'gestures.drag', 'file');
      final to = tester.getCenter(_key('bin_zone'));
      expect(to.dx, lessThan(tester.getCenter(_key('item')).dx));
      final g = await grab(tester);
      await dropAt(tester, g, to);
      await g.up();
      await tester.pump();
      _expectMatch(ctx);
    });

    testWidgets('pointer-down alone reports nothing final', (tester) async {
      final ctx = await _load(tester, 'gestures.drag', 'photo');
      final g = await tester.startGesture(tester.getCenter(_key('item')));
      await tester.pump();
      expect(_finals(ctx), isEmpty);
      await g.up();
    });
  });
}
