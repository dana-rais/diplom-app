import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/content/actions.dart';
import 'package:kadam/core/content/lesson.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/engine/lesson_screen.dart';

import '../support/support.dart';
import 'helpers.dart';

/// Full-catalog sweep: EVERY step of EVERY lesson is shown by the real
/// `LessonScreen` (resumed at that step) in the two reference configurations.
/// The step is checked at its initial help level and again at help level 3
/// (spotlight + finger).
class _Config {
  const _Config(this.name, this.size, this.scale, this.lang, this.theme);

  final String name;
  final Size size;
  final double scale;
  final AppLanguage lang;
  final AppThemeMode theme;
}

const _configs = [
  _Config(
    '320x640 @2.0 kk high-contrast',
    Size(320, 640),
    2.0,
    AppLanguage.kk,
    AppThemeMode.highContrast,
  ),
  _Config(
    '360x800 @1.0 ru light',
    Size(360, 800),
    1.0,
    AppLanguage.ru,
    AppThemeMode.light,
  ),
];

const _special = {kPanelActionTarget, kNextTarget, kBackgroundTarget};

/// Targets of which at least one must be mounted. Empty for steps driven by
/// chrome (panel button, «Дальше»).
List<String> _candidateTargets(LessonStep s) => [
  if (!_special.contains(s.expected.targetId)) ...[
    s.expected.targetId,
    for (final a in s.expected.alsoAccept) a.targetId,
  ],
  ?s.hintTargetId,
];

/// With the spotlight (help level 3) a dim scrim is drawn over the scene on
/// purpose, so scene text is intentionally below 4.5:1 there; only the tap
/// target and label guidelines run in that state.
Future<void> _checkScreen(
  WidgetTester tester,
  String where, {
  bool contrast = true,
}) async {
  await settle(tester);
  expectNoLayoutErrors(tester);
  expectNoTruncatedText(tester);
  if (contrast) {
    await expectA11y(tester);
  } else {
    final handle = tester.ensureSemantics();
    try {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  }
  final registry = sceneRegistry(tester);
  expect(registry, isNotNull, reason: '$where: no scene registry');
  expectUniqueTargets(registry!);
}

void main() {
  final catalog = buildCatalog();

  for (final cfg in _configs) {
    group('sweep ${cfg.name}', () {
      for (final lesson in catalog.allLessons) {
        testWidgets(lesson.id, (tester) async {
          for (var i = 0; i < lesson.steps.length; i++) {
            final step = lesson.steps[i];
            final where = '${lesson.id}/${step.id}';
            final services = servicesFor(lang: cfg.lang, theme: cfg.theme);
            // Cyber breakdowns depend on the earlier choice: try all three.
            final choices = lesson.id.startsWith('cyber.') && i == 2
                ? const ['1', '2', '3']
                : const ['1'];
            for (final choice in choices) {
              await services.progress.saveStep(lesson.id, i, step.id, {
                'choice': choice,
              }, const {});
              await pumpReal(
                tester,
                LessonScreen(lessonId: lesson.id, resume: true),
                services: services,
                size: cfg.size,
                scale: cfg.scale,
              );
              // Long explainers scroll under the pinned «Дальше». The text
              // contrast guideline mis-samples a row that is only partly
              // visible, so a scrolling explainer is checked scrolled to the
              // end for contrast (tap target / label checks run at both ends).
              final explainer = step.presentation == StepPresentation.explainer;
              final scrollable = find.byType(Scrollable);
              final scrolls = explainer && scrollable.evaluate().isNotEmpty;
              await _checkScreen(tester, where, contrast: !scrolls);
              if (scrolls) {
                await tester.drag(scrollable.first, const Offset(0, -3000));
                await _checkScreen(tester, '$where (scrolled)');
              }

              final candidates = _candidateTargets(step).toList();
              if (candidates.isNotEmpty) {
                final registry = sceneRegistry(tester)!;
                expect(
                  candidates.any(registry.isMounted),
                  isTrue,
                  reason: '$where: none of $candidates is mounted',
                );
              }

              // Help level 3 (hole + finger): press «Подсказка» twice.
              if (step.presentation != StepPresentation.explainer) {
                final hint = find.text(strings(cfg.lang).hint);
                expect(
                  hint,
                  findsAtLeastNWidgets(1),
                  reason: '$where: no hint',
                );
                for (var n = 0; n < 2; n++) {
                  await tester.tap(hint.first);
                  await settle(tester);
                }
                await _checkScreen(tester, '$where (help 3)', contrast: false);
              }
              await pumpReal(
                tester,
                const SizedBox(),
                services: services,
                size: cfg.size,
                scale: cfg.scale,
              );
            }
          }
        });
      }
    });
  }
}
