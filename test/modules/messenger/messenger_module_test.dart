import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/core.dart';
import 'package:kadam/modules/messenger/messenger_module.dart';

import '../../support/support.dart';

Finder _target(String id) =>
    find.byWidgetPredicate((w) => w is SimTarget && w.id == id);

/// Real gesture for a step, using the language-independent target ids.
Future<void> _perform(WidgetTester tester, LessonStep step) async {
  final e = step.expected;
  if (e.targetId == 'suggestions') {
    await tester.tap(find.text('Как дела?'));
  } else if (e.targetId == 'mic' && e.kind == GestureKind.holdToRecord) {
    final g = await tester.startGesture(tester.getCenter(_target('mic')));
    await tester.pump(const Duration(milliseconds: 1100));
    await g.up();
  } else if (e.targetId == 'mic' && e.kind == GestureKind.swipeLeft) {
    final g = await tester.startGesture(tester.getCenter(_target('mic')));
    await g.moveBy(const Offset(-40, 0));
    await g.moveBy(const Offset(-40, 0));
    await g.up();
  } else {
    await tester.tap(_target(e.targetId));
  }
  await tester.pump();
}

const _configs =
    <
      ({
        String name,
        Size size,
        double scale,
        AppThemeMode theme,
        AppLanguage lang,
      })
    >[
      (
        name: 'compact 1.5 kk high-contrast',
        size: kSceneCompact,
        scale: 1.5,
        theme: AppThemeMode.highContrast,
        lang: AppLanguage.kk,
      ),
      (
        name: 'regular 1.0 ru light',
        size: kSceneRegular,
        scale: 1.0,
        theme: AppThemeMode.light,
        lang: AppLanguage.ru,
      ),
      (
        name: 'compact 1.5 ru light',
        size: kSceneCompact,
        scale: 1.5,
        theme: AppThemeMode.light,
        lang: AppLanguage.ru,
      ),
      (
        name: 'regular 1.5 kk high-contrast',
        size: kSceneRegular,
        scale: 1.5,
        theme: AppThemeMode.highContrast,
        lang: AppLanguage.kk,
      ),
    ];

void main() {
  test('module is valid and has the fixed lesson ids', () {
    expect(validateModule(messengerModule), isEmpty);
    expect(messengerModule.id, 'messenger');
    expect(messengerModule.lessons.map((l) => l.id), [
      'messenger.call_contact',
      'messenger.incoming_call',
      'messenger.send_text',
      'messenger.send_photo',
      'messenger.voice_message',
    ]);
  });

  test('call screens use the call badge', () {
    final call = messengerModule.lessons[1].steps.first;
    expect(call.badge, TrainingBadgeKind.call);
  });

  for (final lesson in messengerModule.lessons) {
    for (final step in lesson.steps) {
      for (final cfg in _configs) {
        testWidgets('${step.id} (${lesson.id}) renders: ${cfg.name}', (
          tester,
        ) async {
          final ctx = await pumpScene(
            tester,
            step.scene,
            lesson: lesson,
            step: step,
            sceneSize: cfg.size,
            scale: cfg.scale,
            theme: cfg.theme,
            lang: cfg.lang,
          );
          await settle(tester);
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
          expectUniqueTargets(ctx.registry);
          final id = step.hintTargetId ?? step.expected.targetId;
          expect(ctx.registry.isMounted(id), isTrue, reason: 'target $id');
          expect(ctx.actions, isEmpty);
          // The expected target is fully inside the scene frame.
          final frame = tester.getRect(find.byType(SimulatorFrame));
          final r = tester.getRect(_target(step.expected.targetId));
          expect(
            frame.inflate(0.5).contains(r.topLeft) &&
                frame.inflate(0.5).contains(r.bottomRight),
            isTrue,
            reason: 'target $r outside scene $frame',
          );
        });
      }

      testWidgets('${step.id} (${lesson.id}) reports its expected action', (
        tester,
      ) async {
        final ctx = await pumpScene(
          tester,
          step.scene,
          lesson: lesson,
          step: step,
        );
        await settle(tester);
        await _perform(tester, step);
        expect(ctx.actions.where(step.expected.matches), isNotEmpty);
        expect(
          ctx.actions.where((a) => a.kind != GestureKind.progress),
          hasLength(1),
          reason: 'exactly one final action',
        );
      });
    }
  }

  LessonStep step(String lesson, String id) => messengerModule.lessons
      .firstWhere((l) => l.id == lesson)
      .steps
      .firstWhere((s) => s.id == id);

  Future<FakeSceneContext> pump(
    WidgetTester tester,
    LessonStep s, {
    Map<String, String>? data,
  }) async {
    final l = messengerModule.lessons.firstWhere((l) => l.steps.contains(s));
    final ctx = await pumpScene(
      tester,
      s.scene,
      lesson: l,
      step: s,
      data: data,
    );
    await settle(tester);
    return ctx;
  }

  group('decoys and soft misses', () {
    testWidgets('wrong contact is a non-matching tap', (tester) async {
      final s = step('messenger.call_contact', 'pick_contact');
      final ctx = await pump(tester, s);
      await tester.tap(_target('contact_arman'));
      expect(ctx.lastAction?.targetId, 'contact_arman');
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('«Написать» does not match «Позвонить»', (tester) async {
      final s = step('messenger.call_contact', 'press_call');
      final ctx = await pump(tester, s);
      await tester.tap(_target('write'));
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('decline and speaker do not accept the call', (tester) async {
      final s = step('messenger.incoming_call', 'accept');
      final ctx = await pump(tester, s);
      await tester.tap(_target('decline'));
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('accept by swipe up (alsoAccept) and by tap', (tester) async {
      final s = step('messenger.incoming_call', 'accept');
      final ctx = await pump(tester, s);
      await tester.drag(_target('accept'), const Offset(0, -90));
      await tester.pump();
      expect(ctx.lastAction?.kind, GestureKind.swipeUp);
      expect(s.expected.matches(ctx.lastAction!), isTrue);
    });

    testWidgets('a tiny upward drag is not a swipe', (tester) async {
      final s = step('messenger.incoming_call', 'accept');
      final ctx = await pump(tester, s);
      await tester.drag(_target('accept'), const Offset(0, -25));
      await tester.pump();
      expect(ctx.actions.where((a) => a.kind == GestureKind.swipeUp), isEmpty);
    });

    testWidgets('speaker state is stored and shown at the end step', (
      tester,
    ) async {
      final s = step('messenger.incoming_call', 'speaker');
      final ctx = await pump(tester, s);
      await tester.tap(_target('speaker'));
      await tester.pump();
      expect(ctx.data('speaker'), '1');
      expect(find.text('Динамик включён'), findsOneWidget);
    });

    testWidgets('«Привет» chip is a non-matching enterText', (tester) async {
      final s = step('messenger.send_text', 'pick_text');
      final ctx = await pump(tester, s);
      await tester.tap(find.text('Привет'));
      expect(ctx.lastAction?.kind, GestureKind.enterText);
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('chip sets typed data', (tester) async {
      final s = step('messenger.send_text', 'pick_text');
      final ctx = await pump(tester, s);
      await tester.tap(find.text('Как дела?'));
      expect(ctx.data('typed'), '1');
    });

    testWidgets('wrong attach option', (tester) async {
      final s = step('messenger.send_photo', 'pick_gallery');
      final ctx = await pump(tester, s);
      await tester.tap(_target('pick_doc'));
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('wrong photo', (tester) async {
      final s = step('messenger.send_photo', 'pick_flowers');
      final ctx = await pump(tester, s);
      await tester.tap(_target('photo_garden'));
      expect(s.expected.matches(ctx.lastAction!), isFalse);
    });

    testWidgets('mic: pointer down alone reports only progress', (
      tester,
    ) async {
      final s = step('messenger.voice_message', 'record');
      final ctx = await pump(tester, s);
      final g = await tester.startGesture(tester.getCenter(_target('mic')));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(ctx.actions.map((a) => a.kind), [GestureKind.progress]);
      expect(find.text('Отпустите — отправится'), findsOneWidget);
      await g.up();
      await tester.pump();
    });

    testWidgets('mic: early release is a soft miss, no recording', (
      tester,
    ) async {
      final s = step('messenger.voice_message', 'record');
      final ctx = await pump(tester, s);
      final g = await tester.startGesture(tester.getCenter(_target('mic')));
      await tester.pump(const Duration(milliseconds: 300));
      await g.up();
      await tester.pump();
      expect(ctx.lastAction?.kind, GestureKind.tap);
      expect(s.expected.matches(ctx.lastAction!), isFalse);
      expect(find.text('Держите дольше'), findsOneWidget);
    });

    testWidgets('mic: sliding left cancels instead of sending', (tester) async {
      final s = step('messenger.voice_message', 'record');
      final ctx = await pump(tester, s);
      final g = await tester.startGesture(tester.getCenter(_target('mic')));
      await tester.pump(const Duration(milliseconds: 1200));
      await g.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(find.text('Отпустите — отмена'), findsOneWidget);
      await g.up();
      await tester.pump();
      expect(ctx.lastAction?.kind, GestureKind.swipeLeft);
      expect(s.expected.matches(ctx.lastAction!), isFalse);
      expect(find.text('Запись отменена'), findsOneWidget);
    });

    testWidgets('mic: leaving the scene while holding leaves no timer', (
      tester,
    ) async {
      final s = step('messenger.voice_message', 'record');
      await pump(tester, s);
      await tester.startGesture(tester.getCenter(_target('mic')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      // no pending timers => the framework would fail the test
    });

    testWidgets('mic semantic long press sends the voice message', (
      tester,
    ) async {
      final s = step('messenger.voice_message', 'record');
      final ctx = await pump(tester, s);
      final h = tester.ensureSemantics();
      tester.semantics.longPress(find.semantics.byLabel('Микрофон'));
      await tester.pump();
      expect(ctx.lastAction?.kind, GestureKind.holdToRecord);
      h.dispose();
    });
  });

  group('icon-only buttons have semantics labels', () {
    for (final (lang, labels) in [
      (AppLanguage.ru, ['Отправить', 'Прикрепить']),
      (AppLanguage.kk, ['Жіберу', 'Қосу']),
    ]) {
      testWidgets('send and attach (${lang.name})', (tester) async {
        final h = tester.ensureSemantics();
        final s = step('messenger.send_photo', 'attach');
        final l = messengerModule.lessons[3];
        await pumpScene(tester, s.scene, lesson: l, step: s, lang: lang);
        await settle(tester);
        for (final label in labels) {
          expect(find.bySemanticsLabel(label), findsOneWidget);
        }
        h.dispose();
      });
    }

    testWidgets('mic and play', (tester) async {
      final h = tester.ensureSemantics();
      await pump(tester, step('messenger.voice_message', 'record'));
      expect(find.bySemanticsLabel('Микрофон'), findsOneWidget);
      await pump(tester, step('messenger.voice_message', 'play'));
      expect(find.bySemanticsLabel('Слушать'), findsOneWidget);
      h.dispose();
    });
  });

  testWidgets('expected targets are at least 48 dp', (tester) async {
    for (final l in messengerModule.lessons) {
      for (final s in l.steps) {
        await pumpScene(tester, s.scene, lesson: l, step: s);
        await settle(tester);
        final r = tester.getRect(_target(s.expected.targetId));
        expect(r.height, greaterThanOrEqualTo(48), reason: '${l.id}.${s.id}');
        expect(r.width, greaterThanOrEqualTo(48), reason: '${l.id}.${s.id}');
      }
    }
  });
}
