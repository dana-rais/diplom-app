import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/content/voice_keys.dart';
import 'package:kadam/features/shell_texts.dart';
import 'package:kadam/features/shell_voice_lines.dart';

import 'helpers.dart';

void main() {
  test('shell_texts: kk and ru are non-empty and kk differs from ru', () {
    expect(ShellTexts.all, isNotEmpty);
    for (final t in ShellTexts.all) {
      expect(t.kk.trim(), isNotEmpty);
      expect(t.ru.trim(), isNotEmpty);
      expect(t.kk, isNot(t.ru));
    }
  });

  test('placeholders are present in both languages and filled', () {
    for (final lang in AppLanguage.values) {
      final s = ShellTexts.progressSummary.resolve(lang);
      expect(s, contains('{done}'));
      expect(s, contains('{total}'));
      final f = ShellTexts.fill(s, {'done': 2, 'total': 5});
      expect(f, allOf(contains('2'), contains('5'), isNot(contains('{'))));
    }
  });

  test('shell voice lines: valid unique keys, non-empty text in kk and ru', () {
    final keys = shellVoiceLines.map((v) => v.key).toList();
    expect(keys.toSet().length, keys.length);
    for (final v in shellVoiceLines) {
      expect(kVoiceKeyPattern.hasMatch(v.key), isTrue, reason: v.key);
      for (final lang in AppLanguage.values) {
        expect(v.text(strings(lang), lang).trim(), isNotEmpty);
      }
    }
  });
}
