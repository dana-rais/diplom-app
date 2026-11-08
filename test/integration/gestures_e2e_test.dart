import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/simulator_frame.dart';
import 'package:kadam/engine/lesson_screen.dart';

import '../support/support.dart';
import 'driver.dart';
import 'helpers.dart';

final _ru = strings(AppLanguage.ru);
final _catalog = buildCatalog();

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _pinch(
  WidgetTester tester,
  Finder target, {
  required double fromGap,
  required double toGap,
}) async {
  final c = tester.getCenter(target);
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
  await g1.up();
  await tester.pump();
  await g2.up();
  await settle(tester);
}

/// Real-pointer gestures of every gestures lesson step.
Future<void> _perform(WidgetTester tester, Lesson l, LessonStep s) async {
  switch ('${l.id}/${s.id}') {
    case 'gestures.double_tap/zoom_in' ||
        'gestures.double_tap/zoom_out' ||
        'gestures.double_tap/flowers':
      final photo = simTarget('photo');
      // A single tap must NOT be counted as a miss by the engine.
      await tester.tap(photo);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(photo);
      await settle(tester);
    case 'gestures.long_press/hold' ||
        'gestures.long_press/filled' ||
        'gestures.long_press/small':
      final g = await tester.startGesture(
        tester.getCenter(simTarget('circle')),
      );
      // Hold long enough for the ring to fill; the finger is still down, so
      // the engine must not treat any of this as a tap.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await g.up();
      await settle(tester);
    case 'gestures.pinch_zoom/zoom_in' || 'gestures.pinch_zoom/recipe':
      await _pinch(tester, simTarget('receipt'), fromGap: 40, toGap: 240);
    case 'gestures.pinch_zoom/zoom_out':
      await _pinch(tester, simTarget('receipt'), fromGap: 200, toGap: 20);
    case 'gestures.swipe/left':
      await tester.fling(simTarget('pager'), const Offset(-200, 0), 800);
      await settle(tester);
    case 'gestures.swipe/right':
      await tester.fling(simTarget('pager'), const Offset(200, 0), 800);
      await settle(tester);
    case 'gestures.swipe/dismiss':
      await tester.fling(simTarget('notification'), const Offset(-200, 0), 800);
      await settle(tester);
    case 'gestures.scroll/down':
      await tester.drag(simTarget('list'), const Offset(0, -150));
      await settle(tester);
    case 'gestures.scroll/find':
      await tester.dragUntilVisible(
        _key('row_pear'),
        simTarget('list'),
        const Offset(0, -80),
      );
      await settle(tester);
      await tester.tap(_key('row_pear'));
      await settle(tester);
    case 'gestures.scroll/up':
      await tester.drag(simTarget('list'), const Offset(0, 150));
      await settle(tester);
    case 'gestures.drag/photo' ||
        'gestures.drag/letter' ||
        'gestures.drag/file':
      final g = await tester.startGesture(tester.getCenter(_key('item')));
      await g.moveBy(const Offset(24, 0));
      await tester.pump();
      final from = tester.getCenter(_key('item'));
      final to = tester.getCenter(_key('bin_zone'));
      for (var i = 1; i <= 8; i++) {
        await g.moveTo(Offset.lerp(from, to, i / 8)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await settle(tester);
    default:
      fail('no gesture for ${l.id}/${s.id}');
  }
}

void main() {
  // gestures.tap is driven in e2e_test.dart.
  for (final lesson in _catalog.modules.first.lessons.skip(1)) {
    testWidgets('${lesson.id}: real pointers, no step counts a miss', (
      tester,
    ) async {
      final services = servicesFor();
      await pumpReal(
        tester,
        LessonScreen(lessonId: lesson.id),
        services: services,
      );
      await tapText(tester, _ru.start);
      for (final step in lesson.steps) {
        // A first tap / the first finger of a pinch / a hold is not a
        // background miss: the almost banner must never appear.
        await _perform(tester, lesson, step);
        expect(
          find.text(_ru.feedbackAlmostTitle),
          findsNothing,
          reason: '${lesson.id}/${step.id} showed «almost»',
        );
        expect(
          find.text(_ru.feedbackSuccessTitle),
          findsOneWidget,
          reason: '${lesson.id}/${step.id} did not succeed',
        );
        await tapText(tester, _ru.next);
      }
      expect(find.text(_ru.summaryTitle), findsOneWidget);
      final steps = services.progress.of(lesson.id)!.steps;
      for (final e in steps.entries) {
        expect(e.value.misses, 0, reason: '${lesson.id}/${e.key} misses');
      }
      expect(services.progress.of(lesson.id)!.difficult, isFalse);
    });
  }

  testWidgets('a lone first tap of a double-tap is not a miss, even after '
      'the background-miss delay', (tester) async {
    final lesson = _catalog.lessonById('gestures.double_tap')!;
    final services = servicesFor();
    await pumpReal(
      tester,
      LessonScreen(lessonId: lesson.id),
      services: services,
    );
    await tapText(tester, _ru.start);
    await tester.tap(simTarget('photo'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.text(_ru.feedbackAlmostTitle), findsNothing);
    // A tap on empty scene background IS a miss (detector still works).
    final frame = tester.getRect(find.byType(SimulatorFrame));
    await tester.tapAt(frame.bottomLeft + const Offset(10, -10));
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(find.text(_ru.feedbackAlmostTitle), findsOneWidget);
  });
}
