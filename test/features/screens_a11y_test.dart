import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/core/widgets/primary_button.dart';
import 'package:kadam/features/difficult/difficult_screen.dart';
import 'package:kadam/features/module_lessons/module_lessons_screen.dart';
import 'package:kadam/features/root_gate.dart';
import 'package:kadam/features/shell/home_shell.dart';

import '../support/support.dart';
import 'helpers.dart';

typedef _Config = ({
  String name,
  Size size,
  double scale,
  AppLanguage lang,
  AppThemeMode theme,
});

const _configs = <_Config>[
  (
    name: '320x640 @2.0 kk high-contrast',
    size: Size(320, 640),
    scale: 2.0,
    lang: AppLanguage.kk,
    theme: AppThemeMode.highContrast,
  ),
  (
    name: '360x800 @1.0 ru light',
    size: Size(360, 800),
    scale: 1.0,
    lang: AppLanguage.ru,
    theme: AppThemeMode.light,
  ),
];

Future<void> _check(WidgetTester tester) async {
  await settle(tester);
  expectNoLayoutErrors(tester);
  expectNoTruncatedText(tester);
  await expectA11y(tester);
  for (final b in find.byType(PrimaryButton).evaluate()) {
    expect(b.size!.height, greaterThanOrEqualTo(64));
  }
}

void main() {
  for (final c in _configs) {
    final l = strings(c.lang);
    group(c.name, () {
      Future<AppServices> pump(
        WidgetTester tester,
        Widget home, {
        bool seeded = true,
        bool onboarded = true,
      }) async {
        final services = servicesFor(
          lang: c.lang,
          theme: c.theme,
          onboardingCompleted: onboarded,
        );
        if (seeded) await seedProgress(services);
        await pumpApp(
          tester,
          home,
          size: c.size,
          scale: c.scale,
          services: services,
          catalog: catalogWithExtra(),
        );
        return services;
      }

      for (final seeded in [false, true]) {
        testWidgets('Home ${seeded ? 'in progress' : 'empty'}', (tester) async {
          await pump(tester, const RootGate(), seeded: seeded);
          await _check(tester);
        });
      }

      testWidgets('Progress tab', (tester) async {
        await pump(tester, const HomeShell(initialIndex: 1));
        await _check(tester);
      });

      testWidgets('Settings tab', (tester) async {
        await pump(tester, const HomeShell(initialIndex: 2));
        await _check(tester);
      });

      testWidgets('Reset dialog', (tester) async {
        await pump(tester, const HomeShell(initialIndex: 2));
        await tapText(tester, find.text(l.resetProgress));
        await _check(tester);
      });

      testWidgets('Module lessons with extras', (tester) async {
        await pump(tester, const ModuleLessonsScreen(moduleId: 'test_a'));
        await _check(tester);
      });

      testWidgets('Difficult list', (tester) async {
        await pump(tester, const DifficultScreen());
        await _check(tester);
      });

      testWidgets('Difficult list empty', (tester) async {
        await pump(tester, const DifficultScreen(), seeded: false);
        await _check(tester);
      });

      testWidgets('Onboarding, all 6 screens', (tester) async {
        await pump(tester, const RootGate(), seeded: false, onboarded: false);
        await _check(tester); // 0 language
        await tapText(tester, find.text(_lang(c)));
        await _check(tester); // 1 text size
        await tapText(tester, find.text(l.onbTextYes));
        await _check(tester); // 2 voice
        await tapText(tester, find.text(l.onbVoiceNo));
        await _check(tester); // 3 theme
        await tapText(tester, find.text(l.next));
        await _check(tester); // 4 safe
        await tapText(tester, find.text(l.next));
        await _check(tester); // 5 first tap
        await tester.tap(find.byIcon(Icons.arrow_downward));
        await _check(tester); // calm miss
        await tapText(tester, find.text(l.onbFirstTapButton));
        await _check(tester); // done
      });
    });
  }
}

String _lang(_Config c) {
  final l = strings(c.lang);
  return c.lang == AppLanguage.kk ? l.langKk : l.langRu;
}
