import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/progress/lesson_progress.dart';
import 'package:kadam/engine/lesson_controller.dart';

import '../support/support.dart';
import 'harness.dart';

LessonController make(
  AppServices s, {
  Lesson? lesson,
  Duration idle = const Duration(seconds: 15),
}) {
  final cat = threeStepCatalog();
  final l = lesson ?? cat.lessonById('t.one')!;
  return LessonController(
    lesson: l,
    module: cat.modules.first,
    catalog: cat,
    progress: s.progress,
    voice: s.voice,
    feedback: s.feedback,
    settings: s.settings,
    idleTimeout: idle,
  );
}

class _ThrowingStore extends InMemoryStore {
  @override
  Future<void> setString(String key, String value) async =>
      throw StateError('disk full');
}

const hit = UserAction('btn', GestureKind.tap);
const wrong = UserAction('other', GestureKind.tap);

void main() {
  late AppServices s;
  late LessonController c;

  /// testWidgets whose body gets a started controller at step 1; the
  /// controller is disposed before the pending-timer check.
  void ctest(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) async {
      s = testServices();
      c = make(s)
        ..start()
        ..beginSteps();
      try {
        await body(tester);
      } finally {
        c.dispose();
      }
    });
  }

  ctest('match -> success, record kept', (tester) async {
    c.report(hit);
    expect(c.status, StepStatus.success);
    expect(c.records['s1']!.misses, 0);
  });

  ctest('miss -> almost; 2 misses -> level 2; 4 misses -> level 3', (
    tester,
  ) async {
    c.report(wrong);
    expect(c.status, StepStatus.almost);
    expect(c.helpLevel, 1);
    c.report(wrong);
    expect(c.helpLevel, 2);
    c.report(wrong);
    expect(c.helpLevel, 2);
    c.report(wrong);
    expect(c.helpLevel, 3);
    c.report(wrong);
    c.report(wrong);
    expect(c.helpLevel, 3);
    expect(c.records['s1']!.misses, 6);
    expect(c.records['s1']!.maxHelpLevel, 3);
  });

  ctest('progress is activity only: no miss, no success', (tester) async {
    c.report(const UserAction('btn', GestureKind.progress));
    expect(c.status, StepStatus.awaiting);
    expect(c.records['s1']!.misses, 0);
  });

  ctest('requestHint: +1 level, at 3 bumps hintPulse', (tester) async {
    c.requestHint();
    expect(c.helpLevel, 2);
    c.requestHint();
    expect(c.helpLevel, 3);
    expect(c.hintPulse, 0);
    c.requestHint();
    expect(c.helpLevel, 3);
    expect(c.hintPulse, 1);
  });

  ctest('initialHelpLevel is applied', (tester) async {
    final l = tlesson('t.x', [
      tstep('a', const TapScene(), initialHelpLevel: 2),
    ]);
    final c2 = make(s, lesson: l)
      ..start()
      ..beginSteps();
    expect(c2.helpLevel, 2);
    c2.dispose();
  });

  ctest('repeatStep: fresh generation, awaiting again', (tester) async {
    c.report(wrong);
    final g = c.sceneGeneration;
    c.repeatStep();
    expect(c.sceneGeneration, g + 1);
    expect(c.status, StepStatus.awaiting);
  });

  testWidgets('resume restores the saved step, data and records', (
    tester,
  ) async {
    final s2 = testServices();
    await s2.progress.saveStep(
      't.one',
      1,
      's2',
      {'k': 'v'},
      {'s1': const StepRecord(misses: 3)},
    );
    final c2 = make(s2)..start();
    expect(c2.phase, LessonPhase.step);
    expect(c2.stepIndex, 1);
    expect(c2.data('k'), 'v');
    expect(c2.records['s1']!.misses, 3);
    c2.dispose();
  });

  ctest('markStruggle marks the step record', (tester) async {
    c.markStruggle();
    expect(c.records['s1']!.struggled, isTrue);
    expect(c.records['s1']!.difficult, isTrue);
  });

  group('R1 reports accepted only while accepting', () {
    ctest('ignored in success', (tester) async {
      c.report(hit);
      c.report(wrong);
      c.report(hit);
      expect(c.status, StepStatus.success);
      expect(c.records['s1']!.misses, 0);
      expect(c.stepIndex, 0);
    });

    ctest('ignored in intro', (tester) async {
      final c2 = make(s)..start();
      c2.report(hit);
      expect(c2.phase, LessonPhase.intro);
      expect(c2.status, StepStatus.awaiting);
      c2.requestHint();
      expect(c2.helpLevel, 1);
      c2.dispose();
    });

    ctest('ignored in summary', (tester) async {
      for (var i = 0; i < 3; i++) {
        c.report(hit);
        c.next();
      }
      expect(c.phase, LessonPhase.summary);
      c.report(wrong);
      c.report(hit);
      expect(c.phase, LessonPhase.summary);
      expect(c.records['s3']!.misses, 0);
    });

    ctest('ignored while paused (dialog open)', (tester) async {
      c.setPaused(true);
      c.report(wrong);
      c.report(hit);
      c.requestHint();
      expect(c.status, StepStatus.awaiting);
      expect(c.helpLevel, 1);
      c.setPaused(false);
      c.report(hit);
      expect(c.status, StepStatus.success);
    });

    ctest('next() only after success', (tester) async {
      c.next();
      expect(c.stepIndex, 0);
      c.report(hit);
      c.next();
      expect(c.stepIndex, 1);
    });
  });

  group('R2 idle timer', () {
    ctest('15 s idle -> level 2, 30 s -> level 3, then stops', (tester) async {
      await tester.pump(const Duration(seconds: 14));
      expect(c.helpLevel, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(c.helpLevel, 2);
      await tester.pump(const Duration(seconds: 15));
      expect(c.helpLevel, 3);
      await tester.pump(const Duration(seconds: 60));
      expect(c.helpLevel, 3);
      expect(c.hintPulse, 0);
    });

    ctest('activity and progress restart the timer', (tester) async {
      await tester.pump(const Duration(seconds: 10));
      c.onUserActivity();
      await tester.pump(const Duration(seconds: 10));
      expect(c.helpLevel, 1);
      c.report(const UserAction('btn', GestureKind.progress));
      await tester.pump(const Duration(seconds: 10));
      expect(c.helpLevel, 1);
      await tester.pump(const Duration(seconds: 5));
      expect(c.helpLevel, 2);
    });

    ctest('no escalation after 60 s in success', (tester) async {
      c.report(hit);
      await tester.pump(const Duration(seconds: 60));
      expect(c.helpLevel, 1);
    });

    ctest('no escalation in an explainer step', (tester) async {
      final l = tlesson('t.x', [
        tstep(
          'e',
          const TapScene(),
          presentation: StepPresentation.explainer,
          expected: const ExpectedAction(kNextTarget, GestureKind.next),
        ),
      ]);
      final c2 = make(s, lesson: l)
        ..start()
        ..beginSteps();
      await tester.pump(const Duration(seconds: 60));
      expect(c2.helpLevel, 1);
      c2.next();
      expect(c2.phase, LessonPhase.summary);
      c2.dispose();
    });

    ctest('no escalation while the dialog is open', (tester) async {
      c.setPaused(true);
      await tester.pump(const Duration(seconds: 60));
      expect(c.helpLevel, 1);
      c.setPaused(false);
      await tester.pump(const Duration(seconds: 15));
      expect(c.helpLevel, 2);
    });

    ctest('lifecycle paused stops the timer, resumed restarts it', (
      tester,
    ) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 60));
      expect(c.helpLevel, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 15));
      expect(c.helpLevel, 2);
    });

    testWidgets('dispose cancels the timer', (tester) async {
      final c2 = make(testServices())
        ..start()
        ..beginSteps();
      c2.dispose();
      await tester.pump(const Duration(seconds: 60));
    });
  });

  ctest('autoPlay voice plays the step key when available', (tester) async {
    final backend = FakeAudioBackend();
    final s2 = testServices(
      autoPlay: true,
      backend: backend,
      audioAssets: {'assets/audio/ru/t.one.s1.mp3'},
    );
    final c2 = make(s2)
      ..start()
      ..beginSteps();
    await tester.pump();
    expect(backend.lastPath, 'assets/audio/ru/t.one.s1.mp3');
    c2.dispose();
  });

  testWidgets('storage failures never surface as uncaught errors', (
    tester,
  ) async {
    s = AppServices.forTest(store: _ThrowingStore());
    c = make(s)
      ..start()
      ..beginSteps();
    try {
      c.setData('k', 'v');
      await tester.pump();
      c.report(hit);
      c.next();
      c.report(hit);
      c.next();
      c.report(hit);
      c.next();
      await tester.pump();
      expect(c.phase, LessonPhase.summary);
      await c.saveForExit();
      expect(tester.takeException(), isNull);
    } finally {
      c.dispose();
    }
  });

  testWidgets('saveForExit mid-lesson survives a failing store', (
    tester,
  ) async {
    s = AppServices.forTest(store: _ThrowingStore());
    c = make(s)
      ..start()
      ..beginSteps();
    try {
      c.setData('k', 'v');
      await tester.pump();
      expect(c.phase, LessonPhase.step);
      await c.saveForExit();
      expect(c.phase, LessonPhase.step);
      expect(tester.takeException(), isNull);
    } finally {
      c.dispose();
    }
  });
}
