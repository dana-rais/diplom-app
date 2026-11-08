import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/modules/cyber/widgets/numbered_choice_button.dart';

import '../support/support.dart';
import 'helpers.dart';

/// Scrolls [f] into view (when scrollable) and taps it with a real pointer.
Future<void> tapFinder(WidgetTester tester, Finder f) async {
  expect(f, findsAtLeastNWidgets(1), reason: 'nothing to tap: $f');
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapFinder(tester, find.text(text));

Future<void> tapTarget(WidgetTester tester, String id) =>
    tapFinder(tester, simTarget(id));

/// Digits on a pad that lives inside the SimTarget [padId].
Future<void> typeDigits(
  WidgetTester tester,
  String padId,
  String digits,
) async {
  for (final d in digits.split('')) {
    await tapFinder(
      tester,
      find.descendant(of: simTarget(padId), matching: find.text(d)),
    );
  }
}

/// Performs the correct action of [step] with real gestures (taps, pad keys,
/// choices). Used for lessons whose steps are all tap-like.
Future<void> actStep(
  WidgetTester tester,
  Lesson lesson,
  LessonStep step,
  AppLanguage lang,
) async {
  final e = step.expected;
  if (step.presentation == StepPresentation.explainer) {
    await tapText(tester, strings(lang).next);
    return;
  }
  if (e.targetId == kPanelActionTarget) {
    await tapText(tester, step.panelAction!.resolve(lang));
  } else if (e.kind == GestureKind.choice) {
    await tapFinder(tester, find.byType(NumberedChoiceButton).at(1));
  } else if (e.kind == GestureKind.enterText && e.targetId == 'code_pad') {
    await typeDigits(tester, 'code_pad', e.value!);
  } else if (e.kind == GestureKind.enterText && e.targetId == 'pin_pad') {
    await typeDigits(tester, 'pin_pad', '1234');
  } else if (e.kind == GestureKind.enterText && e.targetId == 'suggestions') {
    await tapText(
      tester,
      lang == AppLanguage.ru ? 'Как дела?' : 'Қалыңыз қалай?',
    );
  } else if (e.kind == GestureKind.tap) {
    await tapTarget(tester, e.targetId);
  } else {
    fail('no driver for ${lesson.id}/${step.id} (${e.kind})');
  }
}

/// From the intro to the summary: «Начать», every step, success cards.
Future<void> driveLesson(
  WidgetTester tester,
  Lesson lesson,
  AppLanguage lang, {
  Future<void> Function(LessonStep step)? custom,
}) async {
  final l = strings(lang);
  await tapText(tester, l.start);
  for (final step in lesson.steps) {
    final explainer = step.presentation == StepPresentation.explainer;
    if (!explainer) {
      expect(
        find.text(step.instruction.resolve(lang)),
        findsAtLeastNWidgets(1),
        reason: '${lesson.id}/${step.id}: instruction not shown',
      );
    }
    if (custom != null) {
      await custom(step);
    } else {
      await actStep(tester, lesson, step, lang);
    }
    if (!explainer && !step.autoAdvance) {
      expect(find.text(l.feedbackSuccessTitle), findsOneWidget);
      await tapText(tester, l.next);
    }
  }
  expect(find.text(l.summaryTitle), findsOneWidget);
}
