import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/validation.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/sim_api/sim_target.dart';
import 'package:kadam/modules/govbank/govbank_module.dart';
import 'package:kadam/modules/govbank/scenes/login_scenes.dart';
import 'package:kadam/modules/govbank/widgets/gb_widgets.dart';

import '../../support/support.dart';

Lesson lessonById(String id) =>
    govBankModule.lessons.firstWhere((l) => l.id == id);

LessonStep stepById(String lesson, String step) =>
    lessonById(lesson).steps.firstWhere((s) => s.id == step);

Finder targetFinder(String id) =>
    find.byWidgetPredicate((w) => w is SimTarget && w.id == id);

Finder padKey(String d) => find.widgetWithText(GbPinKey, d);

/// Taps [finder] after scrolling it into view of the scene.
Future<void> tapIt(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> typeDigits(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tapIt(tester, padKey(d));
  }
}

const _configs = <(String, Size, double, AppThemeMode, AppLanguage)>[
  (
    'compact 1.5 kk high-contrast',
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

void main() {
  group('module', () {
    test('validateModule is clean', () {
      expect(validateModule(govBankModule), isEmpty);
    });

    test('lessons, ids and step shapes', () {
      expect(govBankModule.id, 'govbank');
      expect(govBankModule.lessons.map((l) => l.id), [
        'govbank.bank_login',
        'govbank.pay_utilities',
        'govbank.order_certificate',
      ]);
      for (final l in govBankModule.lessons) {
        expect(l.steps.length, inInclusiveRange(3, 8), reason: l.id);
        expect(
          l.steps.every((s) => s.presentation == StepPresentation.simulator),
          isTrue,
        );
      }
    });

    test('fictional brands only, ₸ sums', () {
      final texts = StringBuffer();
      for (final l in govBankModule.lessons) {
        for (final x in [l.title, l.intro, l.summary]) {
          texts.write('${x.kk} ${x.ru} ');
        }
        for (final s in l.steps) {
          for (final x in [s.instruction, s.hint, s.outcomeLabel]) {
            texts.write('${x.kk} ${x.ru} ');
          }
        }
      }
      final all = texts.toString().toLowerCase();
      for (final real in ['kaspi', 'halyk', 'egov', 'каспи', 'халык']) {
        expect(all.contains(real), isFalse, reason: real);
      }
      expect(all, contains('4 520 ₸'));
      expect(all, contains('демо банк'));
      expect(all, contains('госуслуг'));
    });
  });

  for (final cfg in _configs) {
    final (name, size, scale, theme, lang) = cfg;
    group('scenes at $name', () {
      for (final lesson in govBankModule.lessons) {
        for (final step in lesson.steps) {
          testWidgets('${lesson.id}/${step.id}', (tester) async {
            final ctx = await pumpScene(
              tester,
              step.scene,
              lesson: lesson,
              step: step,
              sceneSize: size,
              scale: scale,
              theme: theme,
              lang: lang,
              data: {'pin': '2580'},
            );
            await settle(tester);
            expectNoLayoutErrors(tester);
            expectNoTruncatedText(tester);
            await expectA11y(tester);
            expectUniqueTargets(ctx.registry);
            expect(
              ctx.registry.isMounted(step.expected.targetId),
              isTrue,
              reason: 'expected target is mounted',
            );
          });
        }
      }
    });
  }

  group('each scene reports its expected action', () {
    for (final lesson in govBankModule.lessons) {
      for (final step in lesson.steps) {
        testWidgets('${lesson.id}/${step.id}', (tester) async {
          final ctx = await pumpScene(
            tester,
            step.scene,
            lesson: lesson,
            step: step,
            sceneSize: kSceneCompact,
            data: {'pin': '2580'},
          );
          await settle(tester);
          final e = step.expected;
          if (e.targetId == 'code_pad') {
            await typeDigits(tester, kGbSmsCode);
          } else if (e.targetId == 'pin_pad') {
            await typeDigits(tester, '2580');
          } else {
            await tapIt(tester, targetFinder(e.targetId));
          }
          expect(
            ctx.actions.any(e.matches),
            isTrue,
            reason: 'got ${ctx.actions}',
          );
          // Reported on pointer-up, one final action.
          expect(ctx.lastAction!.kind, isNot(GestureKind.progress));
          expectNoLayoutErrors(tester);
        });
      }
    }
  });

  group('misses are gentle', () {
    testWidgets('decoys report their own id and never match', (tester) async {
      const decoys = {
        ('pay_utilities', 'payments'): 'transfers',
        ('pay_utilities', 'utilities'): 'mobile',
        ('pay_utilities', 'service'): 'service_water',
        ('pay_utilities', 'confirm'): 'edit',
        ('order_certificate', 'pick'): 'svc_pension',
        ('order_certificate', 'confirm'): 'edit',
        ('bank_login', 'sms'): 'notif_weather',
      };
      for (final entry in decoys.entries) {
        final step = stepById('govbank.${entry.key.$1}', entry.key.$2);
        final ctx = await pumpScene(
          tester,
          step.scene,
          lesson: lessonById('govbank.${entry.key.$1}'),
          step: step,
        );
        await tapIt(tester, targetFinder(entry.value));
        expect(ctx.lastAction!.targetId, entry.value);
        expect(step.expected.matches(ctx.lastAction!), isFalse);
      }
    });

    testWidgets('wrong SMS code: non-matching action, gentle notice', (
      tester,
    ) async {
      final step = stepById('govbank.bank_login', 'code');
      final ctx = await pumpScene(tester, step.scene, step: step);
      await typeDigits(tester, '1111');
      expect(ctx.lastAction!.kind, GestureKind.enterText);
      expect(ctx.lastAction!.value, '1111');
      expect(step.expected.matches(ctx.lastAction!), isFalse);
      expect(find.byType(GbNotice), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);
      // The entry was cleared: the right code now works.
      await typeDigits(tester, kGbSmsCode);
      expect(step.expected.matches(ctx.lastAction!), isTrue);
    });

    testWidgets('PIN create stores the PIN; repeat mismatch is gentle', (
      tester,
    ) async {
      final create = stepById('govbank.bank_login', 'pin_create');
      final c1 = await pumpScene(tester, create.scene, step: create);
      await typeDigits(tester, '1357');
      expect(c1.dataMap['pin'], '1357');
      expect(create.expected.matches(c1.lastAction!), isTrue);

      final repeat = stepById('govbank.bank_login', 'pin_repeat');
      final c2 = await pumpScene(
        tester,
        repeat.scene,
        step: repeat,
        data: {'pin': '1357'},
      );
      await typeDigits(tester, '1358');
      expect(c2.lastAction!.value, 'mismatch');
      expect(repeat.expected.matches(c2.lastAction!), isFalse);
      expect(find.byType(GbNotice), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(c2.struggled, isFalse);
      await typeDigits(tester, '1357');
      expect(c2.lastAction!.value, 'match');
      expect(repeat.expected.matches(c2.lastAction!), isTrue);
    });

    testWidgets('keypad digits report progress, backspace edits', (
      tester,
    ) async {
      final step = stepById('govbank.bank_login', 'pin_create');
      final ctx = await pumpScene(tester, step.scene, step: step);
      await typeDigits(tester, '12');
      expect(
        ctx.actions.map((a) => a.kind),
        everyElement(GestureKind.progress),
      );
      await tapIt(tester, find.byType(GbPinKey).last);
      await typeDigits(tester, '345');
      expect(ctx.dataMap['pin'], '1345');
    });

    testWidgets('fingerprint can be skipped', (tester) async {
      final step = stepById('govbank.bank_login', 'fingerprint');
      final ctx = await pumpScene(tester, step.scene, step: step);
      await tapIt(tester, targetFinder('fp_skip'));
      expect(step.expected.matches(ctx.lastAction!), isTrue);
    });
  });

  group('details', () {
    testWidgets('PIN keys are at least 72 dp', (tester) async {
      final step = stepById('govbank.bank_login', 'pin_create');
      await pumpScene(tester, step.scene, step: step);
      final keys = find.byType(GbPinKey);
      expect(keys, findsNWidgets(11));
      for (final k in keys.evaluate()) {
        final r = tester.getRect(find.byElementPredicate((e) => e == k));
        expect(r.width, greaterThanOrEqualTo(72));
        expect(r.height, greaterThanOrEqualTo(72));
      }
    });

    testWidgets('keypad scene has no overflow at 288x260, 200% clamp', (
      tester,
    ) async {
      for (final id in ['code', 'pin_create', 'pin_repeat']) {
        final step = stepById('govbank.bank_login', id);
        await pumpScene(
          tester,
          step.scene,
          step: step,
          scale: 2.0,
          lang: AppLanguage.kk,
          data: {'pin': '2580'},
        );
        await settle(tester);
        expectNoLayoutErrors(tester);
        expectNoTruncatedText(tester);
      }
    });

    testWidgets('SMS shade shows the training code', (tester) async {
      final step = stepById('govbank.bank_login', 'sms');
      await pumpScene(tester, step.scene, step: step);
      expect(find.textContaining(kGbSmsCode), findsOneWidget);
      expect(step.badge, TrainingBadgeKind.sms);
    });

    testWidgets('bank confirmation shows recipient and amount markers', (
      tester,
    ) async {
      final step = stepById('govbank.pay_utilities', 'confirm');
      await pumpScene(tester, step.scene, step: step);
      expect(find.text('Проверьте перед оплатой'), findsOneWidget);
      expect(find.text('Свет · ЭнергоСбыт-Демо'), findsOneWidget);
      expect(find.text('4 520 ₸'), findsOneWidget);
      expect(find.text('Оплатить 4 520 ₸'), findsOneWidget);
      expect(find.widgetWithText(GbMarker, '1'), findsOneWidget);
      expect(find.widgetWithText(GbMarker, '2'), findsOneWidget);
    });

    testWidgets('gov confirmation has markers too (kk)', (tester) async {
      final step = stepById('govbank.order_certificate', 'confirm');
      await pumpScene(tester, step.scene, step: step, lang: AppLanguage.kk);
      expect(find.widgetWithText(GbMarker, '1'), findsOneWidget);
      expect(find.widgetWithText(GbMarker, '2'), findsOneWidget);
      expect(find.text('Өтінімді жіберу'), findsOneWidget);
    });

    test('every localized string has kk and ru', () {
      void check(LocalizedText x) {
        expect(x.kk.trim(), isNotEmpty);
        expect(x.ru.trim(), isNotEmpty);
        expect(x.kk == x.ru && x.ru.contains(RegExp('[а-яА-Я]')), isFalse);
      }

      for (final l in govBankModule.lessons) {
        for (final s in l.steps) {
          check(s.instruction);
          check(s.hint);
          check(s.outcomeLabel);
        }
      }
    });
  });
}
