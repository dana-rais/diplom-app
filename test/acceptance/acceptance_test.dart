// Acceptance-level checks that drive the REAL app (production catalog, real
// engine launcher) for the gaps called out by the test phase:
// idle escalation + no visible countdown, text scale 125/150, voice
// play/stop inside a lesson, app-wide High-contrast, semantics on every
// screen of the real catalog, persistence across restarts.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/audio/voice_service.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/sim_api/simulator_frame.dart';
import 'package:kadam/core/sim_api/training_badge.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/settings/settings_repository.dart';
import 'package:kadam/core/theme/app_tokens.dart';
import 'package:kadam/core/widgets/labeled_back_button.dart';
import 'package:kadam/engine/lesson_screen.dart';
import 'package:kadam/engine/spotlight/finger_hint.dart';
import 'package:kadam/l10n/generated/app_localizations.dart';
import 'package:kadam/features/common/module_card.dart';
import 'package:kadam/features/root_gate.dart';
import 'package:kadam/features/shell/home_shell.dart';

import '../integration/driver.dart';
import '../integration/helpers.dart';
import '../support/support.dart';

final _catalog = buildCatalog();
final _ru = strings(AppLanguage.ru);

final _ring = find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('ring-'),
);

/// Any trace of a visible timer / countdown / lives.
void _expectNoTimerUi(WidgetTester tester) {
  expect(find.byType(CircularProgressIndicator), findsNothing);
  expect(find.byType(LinearProgressIndicator), findsNothing);
  final texts = [
    for (final e in find.byType(Text).evaluate())
      (e.widget as Text).data ??
          (e.widget as Text).textSpan?.toPlainText() ??
          '',
  ].join(' | ');
  expect(
    RegExp(r'\d+\s*(с\b|сек|s\b|sec|:\d\d)|осталось|қалды').hasMatch(texts),
    isFalse,
    reason: 'timer-like text: $texts',
  );
}

/// Bottom-nav "progress" tab (the label is short at large text sizes).
Finder _progressTab(AppLocalizations l) => find.byWidgetPredicate(
  (w) => w is Text && (w.data == l.navProgress || w.data == l.navProgressShort),
);

void main() {
  group('AC5 idle escalation through the real app', () {
    for (final lang in AppLanguage.values) {
      testWidgets('15 s idle -> ring, 30 s -> finger, no countdown ($lang)', (
        tester,
      ) async {
        final l = strings(lang);
        await pumpReal(
          tester,
          const LessonScreen(lessonId: 'gestures.tap'),
          lang: lang,
        );
        await tapText(tester, l.start);
        expect(_ring, findsNothing);
        _expectNoTimerUi(tester);

        await tester.pump(const Duration(seconds: 14));
        expect(_ring, findsNothing, reason: 'must not escalate before 15 s');
        _expectNoTimerUi(tester);

        await tester.pump(const Duration(seconds: 1, milliseconds: 100));
        await settle(tester);
        expect(_ring, findsOneWidget, reason: 'level 2 after 15 s idle');
        expect(find.byType(FingerHint), findsNothing);
        _expectNoTimerUi(tester);

        await tester.pump(const Duration(seconds: 15));
        await settle(tester);
        expect(find.byType(FingerHint), findsOneWidget, reason: 'level 3');
        _expectNoTimerUi(tester);
        expect(find.byIcon(Icons.close), findsNothing);
        expectNoLayoutErrors(tester);
      });
    }

    testWidgets('two real misses escalate; no red cross / error icon', (
      tester,
    ) async {
      await pumpReal(tester, const LessonScreen(lessonId: 'gestures.tap'));
      await tapText(tester, _ru.start);
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(const Offset(20, 300)); // empty area -> miss
        await tester.pump(const Duration(milliseconds: 400));
        await settle(tester);
        expect(find.byIcon(Icons.close), findsNothing);
        expect(find.byIcon(Icons.cancel), findsNothing);
        expect(find.byIcon(Icons.error), findsNothing);
      }
      expect(_ring, findsOneWidget);
      _expectNoTimerUi(tester);
    });
  });

  group('AC11 text scale 100/125/150/200 in the real app', () {
    final scales = [
      (TextScaleStep.s100, 1.0),
      (TextScaleStep.s125, 1.25),
      (TextScaleStep.s150, 1.5),
      (TextScaleStep.s200, 2.0),
    ];
    for (final (step, factor) in scales) {
      for (final theme in AppThemeMode.values) {
        testWidgets('Home/Progress/Settings/lesson @${factor}x $theme', (
          tester,
        ) async {
          final services = AppServices.forTest(
            settings: AppSettings(
              language: AppLanguage.kk,
              theme: theme,
              textScale: step,
              onboardingCompleted: true,
            ),
          );
          await pumpReal(
            tester,
            const RootGate(),
            services: services,
            size: const Size(320, 640),
          );
          final l = strings(AppLanguage.kk);
          await settle(tester);
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          for (final tab in [
            _progressTab(l),
            find.text(l.navSettings),
            find.text(l.navHome),
          ]) {
            await tapFinder(tester, tab);
            expectNoLayoutErrors(tester);
            expectNoTruncatedText(tester);
          }
          // lesson intro + first step
          await tapText(tester, l.start);
          expect(find.byType(LessonScreen), findsOneWidget);
          expectNoLayoutErrors(tester);
          await tapText(tester, l.start);
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          await expectA11y(tester);
        });
      }
    }

    testWidgets('onboarding @1.25 and @1.5 system scale, no overflow', (
      tester,
    ) async {
      for (final f in [1.25, 1.5]) {
        await pumpReal(
          tester,
          const RootGate(),
          services: servicesFor(onboardingCompleted: false),
          scale: f,
          size: const Size(320, 640),
        );
        await settle(tester);
        expectNoLayoutErrors(tester);
        await tapText(tester, _ru.langRu);
        await tapText(tester, _ru.onbTextYes);
        expectNoLayoutErrors(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('AC12 voice in the real lesson screen (fake backend)', () {
    testWidgets('intro and step: play -> stop -> play -> completes -> idle', (
      tester,
    ) async {
      final backend = FakeAudioBackend();
      final services = AppServices.forTest(
        settings: const AppSettings(
          language: AppLanguage.ru,
          onboardingCompleted: true,
        ),
        backend: backend,
        audioAssets: {
          'assets/audio/ru/gestures.tap.intro.mp3',
          'assets/audio/ru/gestures.tap.${_catalog.lessonById('gestures.tap')!.steps.first.id}.mp3',
        },
      );
      await pumpReal(
        tester,
        const LessonScreen(lessonId: 'gestures.tap'),
        services: services,
      );
      await settle(tester);

      Future<void> cycle(String key) async {
        expect(services.voice.stateOf(key), VoiceState.idle);
        await tapFinder(tester, find.text(_ru.voicePlay));
        expect(services.voice.stateOf(key), VoiceState.playing);
        expect(find.text(_ru.voiceStop), findsOneWidget);
        expect(find.text(_ru.voicePlay), findsNothing);
        final stops = backend.stopCount;
        await tapFinder(tester, find.text(_ru.voiceStop));
        expect(backend.stopCount, greaterThan(stops));
        expect(services.voice.stateOf(key), VoiceState.idle);
        expect(find.text(_ru.voicePlay), findsOneWidget);
        await tapFinder(tester, find.text(_ru.voicePlay));
        expect(find.text(_ru.voiceStop), findsOneWidget);
        backend.complete();
        await settle(tester);
        expect(find.text(_ru.voicePlay), findsOneWidget);
      }

      await cycle('gestures.tap.intro');
      expect(
        backend.played.last.path,
        'assets/audio/ru/gestures.tap.intro.mp3',
      );
      await tapText(tester, _ru.start);
      final stepId = _catalog.lessonById('gestures.tap')!.steps.first.id;
      await cycle('gestures.tap.$stepId');
      expectNoLayoutErrors(tester);
    });

    testWidgets('missing file -> unavailable (no play), never throws', (
      tester,
    ) async {
      final backend = FakeAudioBackend();
      final services = AppServices.forTest(
        settings: const AppSettings(
          language: AppLanguage.kk,
          onboardingCompleted: true,
        ),
        backend: backend,
        // only the ru file exists; the app speaks kk
        audioAssets: {'assets/audio/ru/gestures.tap.intro.mp3'},
      );
      await pumpReal(
        tester,
        const LessonScreen(lessonId: 'gestures.tap'),
        services: services,
      );
      await settle(tester);
      final l = strings(AppLanguage.kk);
      expect(find.text(l.voiceUnavailable), findsWidgets);
      expect(find.text(l.voicePlay), findsNothing);
      expect(backend.played, isEmpty);
    });
  });

  group('AC2/AC11 High-contrast is applied app-wide', () {
    testWidgets('every main screen resolves High-contrast tokens', (
      tester,
    ) async {
      final services = servicesFor(theme: AppThemeMode.highContrast);
      await pumpReal(tester, const RootGate(), services: services);
      const hc = AppTokens.highContrast;

      void expectHc() {
        final ctx = tester.element(find.byType(Scaffold).first);
        expect(ctx.tokens, hc);
        expect(Theme.of(ctx).colorScheme.surface, hc.surface);
        expect(Theme.of(ctx).brightness, Brightness.dark);
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        final bg =
            scaffold.backgroundColor ?? Theme.of(ctx).scaffoldBackgroundColor;
        expect(bg, isNot(AppTokens.light.surface));
      }

      expect(find.byType(HomeShell), findsOneWidget);
      expectHc();
      await tapFinder(tester, _progressTab(_ru));
      expectHc();
      await tapFinder(tester, find.text(_ru.navSettings));
      expectHc();
      await tapFinder(tester, find.text(_ru.navHome));
      await tapFinder(tester, find.text(_ru.start));
      expect(find.byType(LessonScreen), findsOneWidget);
      expectHc();
      await tapText(tester, _ru.start);
      expectHc();
      await expectA11y(tester);
    });

    testWidgets('onboarding theme step switches the whole app at once', (
      tester,
    ) async {
      final services = servicesFor(onboardingCompleted: false);
      await pumpReal(tester, const RootGate(), services: services);
      await tapText(tester, _ru.langRu);
      await tapText(tester, _ru.onbTextYes);
      await tapText(tester, _ru.onbVoiceNo);
      await tapText(tester, _ru.themeHighContrast);
      expect(services.settings.value.theme, AppThemeMode.highContrast);
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(ctx.tokens, AppTokens.highContrast);
    });

    testWidgets('Settings tile switches theme live and persists', (
      tester,
    ) async {
      final services = servicesFor();
      await pumpReal(tester, const RootGate(), services: services);
      await tapFinder(tester, find.text(_ru.navSettings));
      await tapFinder(tester, find.text(_ru.themeHighContrast));
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(ctx.tokens, AppTokens.highContrast);
      expect(
        SettingsRepository(services.store).load().theme,
        AppThemeMode.highContrast,
      );
    });
  });

  group('AC11 semantics / tap targets on real-catalog screens', () {
    final configs = [
      (
        name: 'ru light 360x800',
        lang: AppLanguage.ru,
        theme: AppThemeMode.light,
        size: const Size(360, 800),
        scale: 1.0,
      ),
      (
        name: 'kk hc 320x640 @2',
        lang: AppLanguage.kk,
        theme: AppThemeMode.highContrast,
        size: const Size(320, 640),
        scale: 2.0,
      ),
    ];
    for (final c in configs) {
      testWidgets('shell tabs and module screens: ${c.name}', (tester) async {
        final l = strings(c.lang);
        await pumpReal(
          tester,
          const RootGate(),
          lang: c.lang,
          theme: c.theme,
          size: c.size,
          scale: c.scale,
        );
        await settle(tester);
        await expectA11y(tester);
        for (final tab in [
          _progressTab(l),
          find.text(l.navSettings),
          find.text(l.navHome),
        ]) {
          await tapFinder(tester, tab);
          await expectA11y(tester);
          expectNoLayoutErrors(tester);
        }
        for (final m in _catalog.modules) {
          await tapFinder(
            tester,
            find.widgetWithText(ModuleCard, m.title.resolve(c.lang)),
          );
          await expectA11y(tester);
          expectNoLayoutErrors(tester);
          await tapFinder(tester, find.byType(LabeledBackButton));
          await settle(tester);
        }
      });

      testWidgets('first step of every lesson: ${c.name}', (tester) async {
        final l = strings(c.lang);
        for (final lesson in [for (final m in _catalog.modules) ...m.lessons]) {
          await pumpReal(
            tester,
            LessonScreen(lessonId: lesson.id),
            lang: c.lang,
            theme: c.theme,
            size: c.size,
            scale: c.scale,
          );
          await settle(tester);
          await expectA11y(tester);
          await tapText(tester, l.start);
          await expectA11y(tester);
          expectNoLayoutErrors(tester);
          expectNoTruncatedText(tester);
          // help bar always visible on a step
          expect(find.text(l.hint), findsOneWidget, reason: lesson.id);
          expect(find.text(l.repeat), findsOneWidget, reason: lesson.id);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    testWidgets('every icon-only control exposes a semantics label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpReal(tester, const RootGate());
      await settle(tester);
      final problems = <String>[];
      void scan(String where) {
        for (final e in find.byType(Icon).evaluate()) {
          final icon = e.widget as Icon;
          if (icon.semanticLabel != null) continue;
          // an icon is acceptable when excluded from semantics or when an
          // ancestor Semantics/Tooltip supplies a label.
          var labelled = false;
          var excluded = false;
          e.visitAncestorElements((a) {
            final w = a.widget;
            if (w is ExcludeSemantics && w.excluding) excluded = true;
            if (w is Semantics &&
                ((w.properties.label ?? '').isNotEmpty || w.excludeSemantics)) {
              labelled = true;
            }
            if (w is Tooltip && (w.message ?? '').isNotEmpty) labelled = true;
            if (w is Text) labelled = true;
            // a button that also contains a Text sibling is labelled by it
            if (w is ButtonStyleButton || w is InkResponse) {
              final hasText = find
                  .descendant(of: find.byWidget(w), matching: find.byType(Text))
                  .evaluate()
                  .isNotEmpty;
              if (hasText) labelled = true;
            }
            return !(labelled || excluded);
          });
          if (!labelled && !excluded) {
            problems.add('$where: ${icon.icon}');
          }
        }
      }

      scan('home');
      await tapFinder(tester, _progressTab(_ru));
      scan('progress');
      await tapFinder(tester, find.text(_ru.navSettings));
      scan('settings');
      await tapFinder(tester, find.text(_ru.navHome));
      await tapFinder(tester, find.text(_ru.start));
      scan('lesson intro');
      await tapText(tester, _ru.start);
      scan('lesson step');
      handle.dispose();
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });

  group('AC13 persistence across a restart', () {
    testWidgets('settings changed in the UI survive a restart', (tester) async {
      final first = servicesFor();
      await pumpReal(tester, const RootGate(), services: first);
      await tapFinder(tester, find.text(_ru.navSettings));
      await tapFinder(tester, find.text(_ru.langKk));
      await tapFinder(tester, find.text('А').at(2)); // 150 %
      await tapFinder(
        tester,
        find.text(strings(AppLanguage.kk).themeHighContrast),
      );
      await tester.pumpWidget(const SizedBox());

      final second = AppServices.forTest(store: first.store);
      final s = second.settings.value;
      expect(s.language, AppLanguage.kk);
      expect(s.textScale, TextScaleStep.s150);
      expect(s.theme, AppThemeMode.highContrast);
      expect(s.onboardingCompleted, isTrue);
      await pumpReal(tester, const RootGate(), services: second);
      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.text(strings(AppLanguage.kk).navHome), findsWidgets);
    });

    testWidgets('mid-lesson exit -> restart -> Continue resumes same step', (
      tester,
    ) async {
      final first = servicesFor(lang: AppLanguage.kk);
      final kk = strings(AppLanguage.kk);
      final lesson = _catalog.lessonById('messenger.call_contact')!;
      await pumpReal(
        tester,
        LessonScreen(lessonId: lesson.id),
        services: first,
      );
      await settle(tester);
      await tapText(tester, kk.start);
      await actStep(tester, lesson, lesson.steps[0], AppLanguage.kk);
      await tapText(tester, kk.next);
      expect(find.text(kk.stepOf(2, lesson.steps.length)), findsOneWidget);
      await tapText(tester, kk.back);
      await tapText(tester, kk.exitLeave);
      await tester.pumpWidget(const SizedBox());

      final second = AppServices.forTest(
        store: first.store,
        settings: first.settings.value,
      );
      expect(second.progress.of(lesson.id)!.resumeStep, 1);
      await pumpReal(tester, const RootGate(), services: second);
      await tapText(tester, kk.continueLesson);
      expect(find.text(kk.stepOf(2, lesson.steps.length)), findsOneWidget);
    });
  });

  group('AC4 simulator frame + training badge, explainer without help bar', () {
    testWidgets('every step of the real catalog', (tester) async {
      for (final m in _catalog.modules) {
        for (final lesson in m.lessons) {
          for (var i = 0; i < lesson.steps.length; i++) {
            final step = lesson.steps[i];
            final where = '${lesson.id}/${step.id}';
            final services = servicesFor();
            await services.progress.saveStep(lesson.id, i, step.id, {
              'choice': '1',
            }, const {});
            await pumpReal(
              tester,
              LessonScreen(lessonId: lesson.id),
              services: services,
            );
            await settle(tester);
            final isSim = step.presentation == StepPresentation.simulator;
            expect(
              find.byType(SimulatorFrame),
              isSim ? findsOneWidget : findsNothing,
              reason: where,
            );
            if (isSim) {
              // (panel scenes may carry their own badge; only simulators must)
              expect(find.byType(TrainingBadge), findsOneWidget, reason: where);
            }
            final explainer = step.presentation == StepPresentation.explainer;
            expect(
              find.text(_ru.hint),
              explainer ? findsNothing : findsOneWidget,
              reason: where,
            );
            expect(
              find.text(_ru.repeat),
              explainer ? findsNothing : findsOneWidget,
              reason: where,
            );
            if (lesson.indicator == LessonIndicator.steps) {
              expect(
                find.text(_ru.stepOf(i + 1, lesson.steps.length)),
                findsOneWidget,
                reason: where,
              );
            }
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    });
  });
}
