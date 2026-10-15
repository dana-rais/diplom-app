import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/catalog.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/simulator_frame.dart';

import '../support/support.dart';
import 'harness.dart';

const compactSize = Size(320, 640);

/// kk strings from ARB.
const kkAlmost = 'Дерлік болды';
const kkNext = 'Әрі қарай';
const kkVoice = 'Тыңдау';
const kkBegin = 'Бастау';

Future<void> pumpKk(
  WidgetTester tester, {
  required ModuleCatalog catalog,
  String lessonId = 't.one',
  Set<String> audio = const {},
}) async {
  await pumpLesson(
    tester,
    catalog: catalog,
    lessonId: lessonId,
    size: compactSize,
    scale: 2.0,
    lang: AppLanguage.kk,
    theme: AppThemeMode.highContrast,
    audioAssets: audio,
  );
  await begin(tester, label: kkBegin);
}

Offset sceneSpot(WidgetTester tester) {
  final r = tester.getRect(find.byType(SimulatorFrame));
  return Offset(r.left + 24, r.top + 70);
}

Future<void> miss(WidgetTester tester) async {
  await tester.tapAt(sceneSpot(tester));
  await tester.pump(const Duration(milliseconds: 400));
  await settle(tester);
}

int lines(WidgetTester tester, String label) {
  final rich = find
      .descendant(of: find.text(label), matching: find.byType(RichText))
      .first;
  final ro = tester.renderObject<RenderParagraph>(rich);
  final boxes = ro.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: label.length),
  );
  return boxes.map((b) => b.top.round()).toSet().length;
}

void main() {
  group('#1 compact layout at 320x640 @2.0 kk high-contrast', () {
    testWidgets('(a) after a miss the feedback is in the viewport', (
      tester,
    ) async {
      await pumpKk(tester, catalog: threeStepCatalog());
      await miss(tester);
      expectInViewport(tester, find.text(kkAlmost));
      expectNoLayoutErrors(tester);
    });

    testWidgets('A1: zero audio files, first hint line is in the viewport', (
      tester,
    ) async {
      await pumpKk(tester, catalog: threeStepCatalog());
      await miss(tester);
      expectInViewport(tester, find.text('Тағы көріңіз'));
      expectNoLayoutErrors(tester);
    });

    testWidgets('A1: a long hint still shows its first line unscrolled', (
      tester,
    ) async {
      const long = LessonStep(
        id: 's1',
        scene: TapScene(),
        expected: tapBtn,
        instruction: LocalizedText(kk: 'Басыңыз', ru: 'Нажмите'),
        hint: LocalizedText(
          kk: 'Үлкен көк дөңгелекті бір рет басыңыз. Саусақ қайда басу керегін көрсетеді.',
          ru: 'Нажмите на большой круг один раз. Палец показывает куда нажать.',
        ),
        outcomeLabel: LocalizedText(kk: 'Басу', ru: 'Нажать'),
      );
      await pumpKk(
        tester,
        catalog: tcatalog([
          tlesson('t.one', [long]),
        ]),
      );
      await miss(tester);
      final panel = find.byType(Scrollable).first;
      final top = tester.getRect(panel).top;
      final hint = find.textContaining('Үлкен көк');
      expect(tester.getRect(hint).top, greaterThanOrEqualTo(top - 0.5));
      expect(tester.getRect(hint).top, lessThan(top + 120));
      expectNoLayoutErrors(tester);
    });

    testWidgets('(b) after a match «Дальше» is in the viewport and advances', (
      tester,
    ) async {
      await pumpKk(tester, catalog: threeStepCatalog());
      await tapText(tester, 'Tap');
      expectInViewport(tester, find.text(kkNext));
      await tester.tap(find.text(kkNext));
      await settle(tester);
      expect(find.text('3 қадамның 2-қадамы'), findsOneWidget);
    });

    testWidgets('(c) the inner ListView scrolls and its progress arrives', (
      tester,
    ) async {
      final cat = tcatalog([
        tlesson('t.one', [
          tstep(
            's1',
            const ListScene(),
            expected: const ExpectedAction('list', GestureKind.scroll),
          ),
        ]),
      ]);
      await pumpKk(tester, catalog: cat);
      final list = find.byType(ListView);
      final before = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)),
          )
          .position
          .pixels;
      await tester.pump(const Duration(seconds: 10));
      await tester.drag(list, const Offset(0, -100));
      await tester.pump();
      final after = tester
          .state<ScrollableState>(
            find.descendant(of: list, matching: find.byType(Scrollable)),
          )
          .position
          .pixels;
      expect(after, greaterThan(before));
      // the drag is not a miss, and its progress report restarted the idle timer
      await tester.pump(const Duration(seconds: 10));
      expect(find.text(kkAlmost), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('ring-'),
        ),
        findsNothing,
      );
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('ring-'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '(d) at step start target, first line, voice and a >=260 scene',
      (tester) async {
        await pumpKk(
          tester,
          catalog: threeStepCatalog(),
          audio: {'assets/audio/kk/t.one.s1.mp3'},
        );
        expectInViewport(tester, find.text('Tap'));
        expectInViewport(tester, find.text('Басыңыз'));
        expectInViewport(tester, find.text(kkVoice));
        final scene = tester.getSize(find.byType(SimulatorFrame));
        expect(scene.height, greaterThanOrEqualTo(260));
        expect(scene.width, greaterThanOrEqualTo(288));
        expectNoLayoutErrors(tester);
      },
    );

    testWidgets('(d) scene >= 260 also with a long instruction and an action', (
      tester,
    ) async {
      final step = tstep(
        's1',
        const TapScene(),
        expected: const ExpectedAction(kPanelActionTarget, GestureKind.tap),
        panelAction: const LocalizedText(kk: 'Таңдау', ru: 'Таңдау'),
        instructionKk:
            'Қоңырауды тыңдаңыз. Сіз қалай әрекет етер едіңіз осындай жағдайда',
      );
      await pumpKk(
        tester,
        catalog: tcatalog([
          tlesson('t.one', [step]),
        ]),
      );
      final scene = tester.getSize(find.byType(SimulatorFrame));
      expect(scene.height, greaterThanOrEqualTo(260));
      expectInViewport(tester, find.text('Таңдау'));
      final first = tester.getRect(find.textContaining('Қоңырауды'));
      expect(first.top, lessThan(640));
      expect(first.top, greaterThan(0));
      expectNoLayoutErrors(tester);
    });
  });

  group('A2 labels never break mid-word', () {
    for (final lang in AppLanguage.values) {
      for (final compact in [true, false]) {
        testWidgets(
          'help bar and top bar labels: ${lang.name} ${compact ? 'compact' : 'regular'}',
          (tester) async {
            final kk = lang == AppLanguage.kk;
            await pumpLesson(
              tester,
              catalog: threeStepCatalog(),
              size: compact ? compactSize : const Size(360, 800),
              scale: compact ? 2.0 : 1.0,
              lang: lang,
              theme: compact ? AppThemeMode.highContrast : AppThemeMode.light,
              audioAssets: {'assets/audio/${lang.name}/t.one.s1.mp3'},
            );
            await begin(tester, label: kk ? kkBegin : 'Начать');
            final labels = kk
                ? ['Артқа', 'Кеңес', 'Қайталау', kkVoice]
                : ['Назад', 'Подсказка', 'Повторить', 'Озвучить'];
            for (final label in labels) {
              if (!compact && (label == 'Тыңдау' || label == 'Озвучить')) {
                continue; // the voice button lives in the panel, checked below
              }
              expect(
                lines(tester, label),
                lessThanOrEqualTo(label.split(' ').length),
                reason: label,
              );
            }
            expect(
              lines(tester, kk ? kkVoice : 'Озвучить'),
              lessThanOrEqualTo(1),
            );
            if (compact) {
              final scene = tester.getSize(find.byType(SimulatorFrame));
              expect(scene.height, greaterThanOrEqualTo(260));
            }
            expectNoLayoutErrors(tester);
          },
        );
      }
    }

    testWidgets('unavailable voice in the compact top bar keeps words whole', (
      tester,
    ) async {
      await pumpKk(tester, catalog: threeStepCatalog());
      expect(find.text('Дыбыстау қолжетімсіз'), findsNothing); // icon-only tile
      final h = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Дыбыстау қолжетімсіз'), findsOneWidget);
      h.dispose();
    });
  });

  group('every presentation', () {
    final configs = [
      (
        name: '320x640 @2.0 kk high-contrast',
        size: compactSize,
        scale: 2.0,
        lang: AppLanguage.kk,
        theme: AppThemeMode.highContrast,
      ),
      (
        name: '360x800 @1.0 ru light',
        size: const Size(360, 800),
        scale: 1.0,
        lang: AppLanguage.ru,
        theme: AppThemeMode.light,
      ),
    ];
    for (final cfg in configs) {
      testWidgets('layouts: ${cfg.name}', (tester) async {
        final kk = cfg.lang == AppLanguage.kk;
        final cat = tcatalog([
          tlesson('t.one', [
            tstep('s1', const TapScene()),
            tstep('s2', const TapScene(), presentation: StepPresentation.panel),
            tstep(
              's3',
              const TapScene(),
              presentation: StepPresentation.explainer,
              expected: const ExpectedAction(kNextTarget, GestureKind.next),
            ),
          ]),
        ]);
        await pumpLesson(
          tester,
          catalog: cat,
          size: cfg.size,
          scale: cfg.scale,
          lang: cfg.lang,
          theme: cfg.theme,
        );
        final hint = kk ? 'Кеңес' : 'Подсказка';
        final repeat = kk ? 'Қайталау' : 'Повторить';
        final next = kk ? kkNext : 'Дальше';

        Future<void> check(String what, {required bool helpBar}) async {
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
          expect(
            find.text(hint),
            helpBar ? findsOneWidget : findsNothing,
            reason: what,
          );
          expect(
            find.text(repeat),
            helpBar ? findsOneWidget : findsNothing,
            reason: what,
          );
        }

        await check('intro', helpBar: false);
        await begin(tester, label: kk ? kkBegin : 'Начать');
        await check('simulator', helpBar: true);
        await tapText(tester, 'Tap');
        await check('simulator success', helpBar: true);
        await tapText(tester, next);
        await check('panel', helpBar: true);
        await tapText(tester, 'Tap');
        await check('panel success', helpBar: true);
        await tapText(tester, next);
        await check('explainer', helpBar: false);
        await tapText(tester, next);
        await check('summary', helpBar: false);
      });

      testWidgets('almost state and spotlight levels: ${cfg.name}', (
        tester,
      ) async {
        await pumpLesson(
          tester,
          catalog: threeStepCatalog(),
          size: cfg.size,
          scale: cfg.scale,
          lang: cfg.lang,
          theme: cfg.theme,
        );
        await begin(
          tester,
          label: cfg.lang == AppLanguage.kk ? kkBegin : 'Начать',
        );
        await miss(tester);
        expectNoLayoutErrors(tester);
        expectNoTruncatedText(tester);
        await expectA11y(tester);
        await tester.tap(
          find.text(cfg.lang == AppLanguage.kk ? 'Кеңес' : 'Подсказка'),
        );
        await settle(tester);
        await tester.tap(
          find.text(cfg.lang == AppLanguage.kk ? 'Кеңес' : 'Подсказка'),
        );
        await settle(tester);
        expectNoLayoutErrors(tester);
        expectNoTruncatedText(tester);
      });
    }
  });
}
