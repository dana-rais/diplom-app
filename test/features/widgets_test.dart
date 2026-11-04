import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/module.dart';
import 'package:kadam/core/settings/app_settings.dart';
import 'package:kadam/features/common/app_bottom_nav.dart';
import 'package:kadam/features/common/labeled_progress_bar.dart';
import 'package:kadam/features/common/module_card.dart';
import 'package:kadam/features/common/selectable_tile.dart';

import '../support/support.dart';
import 'helpers.dart';

LearningModule _longModule() {
  final base = testCatalog().modules.first;
  return LearningModule(
    id: base.id,
    title: const LocalizedText(
      kk: 'Мемлекеттік қызметтер және банк',
      ru: 'Госуслуги и банк, очень длинное название',
    ),
    shortTitle: base.shortTitle,
    description: base.description,
    icon: Icons.account_balance,
    lessons: base.lessons,
  );
}

void main() {
  final kk = strings(AppLanguage.kk);
  final ru = strings(AppLanguage.ru);

  group('AppBottomNav', () {
    testWidgets('320x640 @2.0 kk high contrast: short label, no errors', (
      tester,
    ) async {
      var selected = -1;
      await pumpApp(
        tester,
        Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 0,
            onSelected: (i) => selected = i,
          ),
        ),
        size: const Size(320, 640),
        scale: 2.0,
        lang: AppLanguage.kk,
        theme: AppThemeMode.highContrast,
      );
      expect(find.text(kk.navProgressShort), findsOneWidget);
      expect(find.text(kk.navProgress), findsNothing);
      expectNoLayoutErrors(tester);
      expectNoTruncatedText(tester);
      await expectA11y(tester);
      final h = tester.getSize(find.text(kk.navSettings)).height;
      expect(h, lessThanOrEqualTo(40), reason: 'label stays on one line');
      for (final item in [kk.navHome, kk.navProgressShort, kk.navSettings]) {
        final r = tester.getRect(find.text(item));
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(320));
      }
      await tester.tap(find.text(kk.navSettings));
      expect(selected, 2);
    });

    testWidgets('360x800 @1.0 ru: full labels', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          bottomNavigationBar: AppBottomNav(
            currentIndex: 1,
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text(ru.navProgress), findsOneWidget);
      expectNoLayoutErrors(tester);
      await expectA11y(tester);
    });
  });

  group('ModuleCard', () {
    for (final (size, scale, lang, theme) in [
      (const Size(320, 640), 2.0, AppLanguage.kk, AppThemeMode.highContrast),
      (const Size(360, 800), 1.0, AppLanguage.ru, AppThemeMode.light),
    ]) {
      testWidgets('long title at ${size.width}@$scale', (tester) async {
        var taps = 0;
        await pumpApp(
          tester,
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: ModuleCard(
                  module: _longModule(),
                  done: 1,
                  onTap: () => taps++,
                ),
              ),
            ),
          ),
          size: size,
          scale: scale,
          lang: lang,
          theme: theme,
        );
        expectNoLayoutErrors(tester);
        expectNoTruncatedText(tester);
        await expectA11y(tester);
        await tester.tap(find.byType(ModuleCard));
        expect(taps, 1);
        expect(find.text(strings(lang).moduleProgress(1, 3)), findsOneWidget);
      });
    }
  });

  testWidgets('LabeledProgressBar and SelectableTile semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      Scaffold(
        body: Column(
          children: [
            const LabeledProgressBar(label: '3 из 7 уроков', value: 3 / 7),
            SelectableTile(
              selected: true,
              semanticsLabel: 'Светлая',
              onTap: () {},
              child: const Text('Светлая'),
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('3 из 7 уроков'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Светлая')),
      matchesSemantics(
        label: 'Светлая',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
