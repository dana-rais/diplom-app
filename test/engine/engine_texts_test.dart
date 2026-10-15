import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/engine/engine_texts.dart';

void main() {
  test('engine_texts: kk and ru are non-empty and differ', () {
    expect(EngineTexts.all, isNotEmpty);
    for (final t in EngineTexts.all) {
      expect(t.kk.trim(), isNotEmpty);
      expect(t.ru.trim(), isNotEmpty);
      expect(t.kk, isNot(t.ru));
    }
  });
}
