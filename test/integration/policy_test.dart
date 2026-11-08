import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/modules.dart';

List<File> _dartFiles(String dir) => [
  for (final f in Directory(dir).listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart')) f,
];

// Real brands that must never appear (kk/ru/latin spellings).
final _brands = RegExp(
  r'whatsapp|telegram|kaspi|halyk|egov|sberbank|viber|instagram|facebook|'
  r'yandex|tiktok|jusan|ватсап|вотсап|телеграм|каспи|халык|егов|сбербанк|'
  r'вайбер|яндекс|инстаграм|фейсбук|тикток|жусан',
  caseSensitive: false,
);

void main() {
  group('offline policy', () {
    test('no INTERNET permission in the main Android manifest', () {
      final m = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(m, isNot(contains('android.permission.INTERNET')));
    });

    test('no network packages in pubspec or imports', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final p in ['http:', 'dio:', 'google_fonts:', 'firebase']) {
        expect(pubspec, isNot(contains(p)), reason: p);
      }
      final bad = RegExp(
        r'''import\s+['"](package:(http|dio|google_fonts)/|dart:(io|html)['"])''',
      );
      for (final f in _dartFiles('lib')) {
        expect(
          bad.hasMatch(f.readAsStringSync()),
          isFalse,
          reason: 'network/IO import in ${f.path}',
        );
      }
    });

    test('no http(s):// URLs in lib', () {
      for (final f in _dartFiles('lib')) {
        expect(
          RegExp(r'https?://').hasMatch(f.readAsStringSync()),
          isFalse,
          reason: f.path,
        );
      }
      for (final arb in Directory('lib/l10n').listSync().whereType<File>()) {
        if (arb.path.endsWith('.arb')) {
          expect(arb.readAsStringSync(), isNot(contains('http')));
        }
      }
    });
  });

  group('brand policy', () {
    test('no real brand in any lesson or module text', () {
      final texts = <String>[];
      for (final m in allModules) {
        for (final t in [m.title, m.shortTitle, m.description]) {
          texts.addAll([t.kk, t.ru]);
        }
        for (final e in m.extras) {
          texts.addAll([e.title.kk, e.title.ru]);
        }
        for (final l in m.lessons) {
          for (final t in [l.title, l.intro, l.summary]) {
            texts.addAll([t.kk, t.ru]);
          }
          for (final v in l.extraVoice) {
            texts.addAll([v.text.kk, v.text.ru]);
          }
          for (final s in l.steps) {
            for (final t in [s.instruction, s.hint, s.outcomeLabel]) {
              texts.addAll([t.kk, t.ru]);
            }
            if (s.panelAction != null) {
              texts.addAll([s.panelAction!.kk, s.panelAction!.ru]);
            }
          }
        }
      }
      expect(texts.length, greaterThan(200));
      for (final t in texts) {
        expect(_brands.hasMatch(t), isFalse, reason: t);
      }
    });

    test('no real brand in ARB strings', () {
      for (final lang in ['kk', 'ru']) {
        final arb = jsonDecode(
          File('lib/l10n/app_$lang.arb').readAsStringSync(),
        ) as Map<String, dynamic>;
        for (final e in arb.entries) {
          if (e.value is String) {
            expect(_brands.hasMatch(e.value as String), isFalse, reason: e.key);
          }
        }
      }
    });

    test('no real brand in scene / screen sources', () {
      for (final dir in ['lib/modules', 'lib/features', 'lib/engine']) {
        for (final f in _dartFiles(dir)) {
          final src = f.readAsStringSync();
          expect(
            _brands.hasMatch(src),
            isFalse,
            reason: '${f.path}: ${_brands.firstMatch(src)?.group(0)}',
          );
        }
      }
    });
  });
}
