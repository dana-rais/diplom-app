import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/validation.dart';
import 'package:kadam/core/content/voice_keys.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/sim_api/dashed_border.dart';
import 'package:kadam/modules/cyber/content/cases.dart';
import 'package:kadam/modules/cyber/content/cyber_case.dart';
import 'package:kadam/modules/cyber/cyber_module.dart';
import 'package:kadam/modules/cyber/screens/already_gave_code_screen.dart';
import 'package:kadam/modules/cyber/screens/memo_screen.dart';
import 'package:kadam/modules/cyber/widgets/marked_text.dart';
import 'package:kadam/modules/cyber/widgets/numbered_choice_button.dart';

import '../../support/support.dart';

const _ids = [
  'cyber.bank_call',
  'cyber.sms_link',
  'cyber.grandson_message',
  'cyber.prize',
  'cyber.police_call',
  'cyber.remote_app',
];

final _brands = RegExp(
  r'whatsapp|telegram|kaspi|halyk|egov|sber|viber|instagram|facebook|google|'
  r'apple|yandex|tiktok|jusan|ватсап|телеграм|каспи|халык|сбер|вайбер|'
  r'яндекс|гугл',
  caseSensitive: false,
);

Matcher _action(String id, GestureKind kind, {String? value}) =>
    isA<UserAction>()
        .having((a) => a.targetId, 'targetId', id)
        .having((a) => a.kind, 'kind', kind)
        .having((a) => a.value, 'value', value);

Lesson _lesson(String id) => cyberModule.lessons.firstWhere((l) => l.id == id);

CyberCase _case(Lesson l) => cyberCases.firstWhere((c) => c.lessonId == l.id);

Future<FakeSceneContext> _pump(
  WidgetTester tester,
  Lesson lesson,
  LessonStep step, {
  Size size = kSceneRegular,
  double scale = 1.0,
  AppThemeMode theme = AppThemeMode.light,
  AppLanguage lang = AppLanguage.ru,
  Map<String, String>? data,
}) async {
  final ctx = await pumpScene(
    tester,
    step.scene,
    lesson: lesson,
    step: step,
    sceneSize: size,
    scale: scale,
    theme: theme,
    lang: lang,
    data: data,
  );
  await settle(tester);
  return ctx;
}

void main() {
  group('module shape', () {
    test('validateModule is empty', () {
      expect(validateModule(cyberModule), isEmpty);
    });

    test('six scenario lessons: situation / choice / breakdown', () {
      expect(cyberModule.id, 'cyber');
      expect(cyberModule.lessons.map((l) => l.id), _ids);
      for (final l in cyberModule.lessons) {
        expect(l.indicator, LessonIndicator.scenario);
        expect(l.steps.map((s) => s.id), ['situation', 'choice', 'breakdown']);
        expect(l.steps.map((s) => s.presentation), [
          StepPresentation.simulator,
          StepPresentation.panel,
          StepPresentation.explainer,
        ]);
        expect(l.steps[0].autoAdvance, isTrue);
        expect(l.steps[0].panelAction, isNotNull);
        expect(l.steps[1].autoAdvance, isTrue);
        expect(l.steps[1].expected.targetId, 'choices');
        expect(l.steps[1].expected.kind, GestureKind.choice);
      }
    });

    test('each choice has 3 options, at least one safe and one risky', () {
      expect(cyberCases, hasLength(6));
      for (final c in cyberCases) {
        expect(c.options, hasLength(3), reason: c.id);
        expect(c.options.where((o) => !o.risky), isNotEmpty, reason: c.id);
        expect(c.options.where((o) => o.risky), isNotEmpty, reason: c.id);
        expect(c.notes, hasLength(3));
        final markers = c.parts.map((p) => p.marker).whereType<int>().toList();
        expect([...markers, ?c.senderMarker]..sort(), [1, 2, 3], reason: c.id);
      }
    });

    test('extras and caller voice lines', () {
      expect(cyberModule.extras.map((e) => e.id), [
        'cyber.memo',
        'cyber.already_gave_code',
      ]);
      for (final l in cyberModule.lessons) {
        expect(l.extraVoice.map((v) => v.key), ['${l.id}.caller']);
        expect(kVoiceKeyPattern.hasMatch(l.extraVoice.single.key), isTrue);
      }
    });

    test('the situation accepts the panel button and hang_up only', () {
      for (final l in cyberModule.lessons) {
        final e = l.steps[0].expected;
        expect(
          e.matches(const UserAction(kPanelActionTarget, GestureKind.tap)),
          isTrue,
        );
        expect(e.matches(const UserAction('hang_up', GestureKind.tap)), isTrue);
        expect(
          e.matches(const UserAction('speaker', GestureKind.tap)),
          isFalse,
        );
        expect(
          e.matches(const UserAction('speaker', GestureKind.progress)),
          isFalse,
        );
      }
    });

    test('no real brand names in any string', () {
      final texts = <LocalizedText>[
        cyberModule.title,
        cyberModule.shortTitle,
        cyberModule.description,
        for (final e in cyberModule.extras) e.title,
        for (final l in cyberModule.lessons) ...[
          l.title,
          l.intro,
          l.summary,
          for (final v in l.extraVoice) v.text,
          for (final s in l.steps) ...[
            s.instruction,
            s.hint,
            s.outcomeLabel,
            ?s.panelAction,
          ],
        ],
        for (final c in cyberCases) ...[
          c.sender,
          c.senderSub,
          c.choiceInstruction,
          c.rule,
          ...c.notes,
          for (final p in c.parts) p.text,
          for (final o in c.options) ...[o.label, o.title, o.body],
        ],
      ];
      for (final t in texts) {
        expect(_brands.hasMatch(t.kk), isFalse, reason: t.kk);
        expect(_brands.hasMatch(t.ru), isFalse, reason: t.ru);
      }
    });
  });

  group('every scene renders cleanly', () {
    for (final id in _ids) {
      final lesson = _lesson(id);
      for (final step in lesson.steps) {
        testWidgets('$id/${step.id} compact @1.5 kk high contrast', (
          tester,
        ) async {
          final ctx = await _pump(
            tester,
            lesson,
            step,
            size: kSceneCompact,
            scale: 1.5,
            theme: AppThemeMode.highContrast,
            lang: AppLanguage.kk,
            data: step.id == 'breakdown' ? {'choice': '1'} : null,
          );
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
          expectUniqueTargets(ctx.registry);
        });

        testWidgets('$id/${step.id} regular @1.0 ru light', (tester) async {
          final ctx = await _pump(
            tester,
            lesson,
            step,
            data: step.id == 'breakdown' ? {'choice': '2'} : null,
          );
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
          expectUniqueTargets(ctx.registry);
        });
      }
    }
  });

  group('situation', () {
    testWidgets('hang up sets hung_up and matches via alsoAccept', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      final ctx = await _pump(tester, l, l.steps[0]);
      expect(ctx.registry.isMounted('hang_up'), isTrue);
      await tester.tap(find.bySemanticsLabel('Завершить'));
      await tester.pump();
      expect(ctx.dataMap['hung_up'], '1');
      expect(ctx.lastAction, _action('hang_up', GestureKind.tap));
      expect(l.steps[0].expected.matches(ctx.lastAction!), isTrue);
    });

    testWidgets('speaker reports progress only, caller line too', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      final ctx = await _pump(tester, l, l.steps[0]);
      await tester.tap(find.text('Динамик'));
      await tester.pump();
      expect(ctx.lastAction, _action('speaker', GestureKind.progress));
      expect(ctx.dataMap.containsKey('hung_up'), isFalse);

      final line = find.textContaining('назовите код из SMS');
      await tester.ensureVisible(line);
      await tester.tap(line);
      await tester.pump();
      expect(ctx.voicePlayed, ['cyber.bank_call.caller']);
      expect(ctx.actions.every((a) => a.kind == GestureKind.progress), isTrue);
      expect(
        ctx.actions.any((a) => l.steps[0].expected.matches(a)),
        isFalse,
        reason:
            'speaker / caller line must never count as the answer or a miss',
      );
    });

    testWidgets('sms and message scenes have no call buttons', (tester) async {
      for (final id in ['cyber.sms_link', 'cyber.grandson_message']) {
        final l = _lesson(id);
        final ctx = await _pump(tester, l, l.steps[0]);
        expect(ctx.registry.isMounted('hang_up'), isFalse, reason: id);
        expect(ctx.registry.isMounted('speaker'), isFalse, reason: id);
      }
    });

    testWidgets('call scenes show the sender and the caller line', (
      tester,
    ) async {
      final l = _lesson('cyber.police_call');
      await _pump(tester, l, l.steps[0], lang: AppLanguage.kk);
      expect(find.text('Полиция қызметкері'), findsOneWidget);
      expect(find.textContaining('ешкімге айтпаңыз'), findsOneWidget);
    });
  });

  group('choice', () {
    for (final id in _ids) {
      for (var i = 0; i < 3; i++) {
        testWidgets('$id: option ${i + 1} reports choice with its value', (
          tester,
        ) async {
          final l = _lesson(id);
          final c = _case(l);
          final step = l.steps[1];
          final ctx = await _pump(tester, l, step);
          expect(ctx.registry.isMounted('choices'), isTrue);
          expect(find.byType(NumberedChoiceButton), findsNWidgets(3));
          final button = find.byType(NumberedChoiceButton).at(i);
          expect(tester.getSize(button).height, greaterThanOrEqualTo(64));
          await tester.ensureVisible(button);
          await tester.tap(button);
          await tester.pump();
          expect(ctx.actions, hasLength(1));
          expect(
            ctx.lastAction,
            _action('choices', GestureKind.choice, value: '${i + 1}'),
          );
          expect(step.expected.matches(ctx.lastAction!), isTrue);
          expect(ctx.dataMap['choice'], '${i + 1}');
          expect(ctx.struggleCount, c.options[i].risky ? 1 : 0);
        });
      }
    }

    testWidgets('a hung-up call shows an affirming note', (tester) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[1], data: {'hung_up': '1'});
      expect(find.textContaining('Вы положили трубку'), findsOneWidget);
      await _pump(tester, l, l.steps[1]);
      expect(find.textContaining('Вы положили трубку'), findsNothing);
    });

    testWidgets('choice buttons are labelled for screen readers', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[1]);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel('1. Назвать код'), findsOneWidget);
      handle.dispose();
    });
  });

  group('breakdown', () {
    for (final id in _ids) {
      testWidgets('$id: reflects the chosen option and shows markers', (
        tester,
      ) async {
        final l = _lesson(id);
        final c = _case(l);
        for (var i = 0; i < 3; i++) {
          await _pump(
            tester,
            l,
            l.steps[2],
            lang: AppLanguage.kk,
            data: {'choice': '${i + 1}'},
          );
          final o = c.options[i];
          expect(find.text(o.title.kk), findsOneWidget, reason: '$id #$i');
          expect(find.text(o.body.kk), findsOneWidget, reason: '$id #$i');
          expect(
            find.text(
              o.risky ? 'Дұрыс әрекет еттіңіз' : 'Көпшілік осылай істейді',
            ),
            findsNothing,
          );
          // three dashed markers on the situation, a note per marker, the rule
          expect(
            find.descendant(
              of: find.byType(MarkedText),
              matching: find.byType(DashedBorder),
            ),
            findsNWidgets(3),
          );
          for (final n in c.notes) {
            expect(find.text(n.kk), findsOneWidget);
          }
          expect(find.textContaining(c.rule.kk), findsOneWidget);
          expect(
            find.text('Көпшілік осылай істейді').evaluate().length,
            o.risky ? 1 : 0,
          );
        }
      });
    }

    testWidgets('risky ru breakdown is respectful, never a punishment', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[2], data: {'choice': '1'});
      expect(find.text('Так поступают многие'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);
    });

    testWidgets('safe choice is affirmed', (tester) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[2], data: {'choice': '2'});
      expect(find.text('Вы поступили верно'), findsOneWidget);
      expect(find.text('Так поступают многие'), findsNothing);
    });

    testWidgets('missing choice falls back to a neutral header', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[2]);
      expectNoLayoutErrors(tester);
      expect(find.text('Разберём ситуацию'), findsOneWidget);
    });

    testWidgets('button opens «что делать, если уже отдали код»', (
      tester,
    ) async {
      final l = _lesson('cyber.bank_call');
      await _pump(tester, l, l.steps[2], data: {'choice': '1'});
      final button = find.text('Что делать, если уже отдали код');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle(tester);
      expect(find.byType(AlreadyGaveCodeScreen), findsOneWidget);
    });
  });

  group('extras', () {
    for (final lang in AppLanguage.values) {
      for (final (name, builder) in [
        ('memo', () => const CyberMemoScreen()),
        ('already_gave_code', () => const AlreadyGaveCodeScreen()),
      ]) {
        testWidgets('$name at 200% 320x640 $lang high contrast', (
          tester,
        ) async {
          await pumpApp(
            tester,
            builder(),
            size: const Size(320, 640),
            scale: 2.0,
            theme: AppThemeMode.highContrast,
            lang: lang,
          );
          await settle(tester);
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
        });
      }
    }

    testWidgets('memo lists every rule', (tester) async {
      await pumpApp(tester, const CyberMemoScreen());
      for (final c in cyberCases) {
        await tester.scrollUntilVisible(
          find.text(c.rule.ru),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(c.rule.ru), findsOneWidget);
      }
    });

    testWidgets('extras builders create their screens', (tester) async {
      await pumpApp(
        tester,
        Builder(builder: (c) => cyberModule.extras[1].builder(c)),
      );
      expect(find.byType(AlreadyGaveCodeScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('уточните у своего банка'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final texts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .join(' ');
      expect(_brands.hasMatch(texts), isFalse);
    });
  });

  group('widgets', () {
    testWidgets('MarkedText draws one dashed marker per marked part', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Scaffold(
          body: MarkedText(
            parts: const [
              MarkedPart('a '),
              MarkedPart('срочно', marker: 1),
              MarkedPart(' b '),
              MarkedPart('код', marker: 2),
            ],
            textColor: Colors.black,
            markerColor: Colors.amber,
            markerTextColor: Colors.black,
            markerLabel: (n) => 'Подвох $n',
          ),
        ),
      );
      expect(find.byType(DashedBorder), findsNWidgets(2));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(RegExp('Подвох 1.*срочно', dotAll: true)),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('NumberedChoiceButton reports on tap, is >= 64 dp', (
      tester,
    ) async {
      var taps = 0;
      await pumpApp(
        tester,
        Scaffold(
          body: NumberedChoiceButton(
            number: 3,
            label:
                'Очень длинный вариант ответа, который переносится на '
                'несколько строк без обрезания текста',
            onPressed: () => taps++,
          ),
        ),
        size: const Size(320, 640),
        scale: 2.0,
      );
      expectNoLayoutErrors(tester);
      expectNoTruncatedText(tester);
      expect(
        tester.getSize(find.byType(NumberedChoiceButton)).height,
        greaterThanOrEqualTo(64),
      );
      await tester.tap(find.byType(NumberedChoiceButton));
      expect(taps, 1);
    });
  });
}
