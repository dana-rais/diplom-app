import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/audio_manifest.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/content/voice_keys.dart';

const _path = 'tool/audio/audio_manifest.json';

void main() {
  final catalog = buildCatalog();

  test('manifest file equals the keys computed from the catalog', () {
    final fresh = encodeAudioManifest(catalog);
    if (Platform.environment['UPDATE_AUDIO_MANIFEST'] == '1') {
      File(_path).writeAsStringSync(fresh);
    }
    expect(
      File(_path).readAsStringSync(),
      fresh,
      reason:
          'Stale manifest. Regenerate: '
          'UPDATE_AUDIO_MANIFEST=1 flutter test test/audio/manifest_test.dart',
    );
  });

  test('keys are unique, match the pattern, and carry kk + ru text', () {
    final m = jsonDecode(File(_path).readAsStringSync()) as Map;
    expect(m['version'], 1);
    expect(m['pathPattern'], kAudioPathPattern);
    expect(m['languages'], ['kk', 'ru']);
    final entries = (m['entries'] as List).cast<Map>();
    expect(entries.length, greaterThan(100));
    final keys = entries.map((e) => e['key'] as String).toList();
    expect(keys.toSet().length, keys.length, reason: 'duplicate voice keys');
    for (final e in entries) {
      expect(kVoiceKeyPattern.hasMatch(e['key'] as String), isTrue);
      final t = e['text'] as Map;
      expect((t['kk'] as String).trim(), isNotEmpty, reason: '${e['key']}');
      expect((t['ru'] as String).trim(), isNotEmpty, reason: '${e['key']}');
    }
  });

  test('covers every engine key function', () {
    final keys = (buildAudioEntries(catalog)).map((e) => e['key']).toSet();
    for (final l in catalog.allLessons) {
      expect(keys, contains(introKey(l)));
      expect(keys, contains(summaryKey(l)));
      for (final s in l.steps) {
        expect(keys, contains(stepKey(l, s)));
        expect(keys, contains(hintKey(l, s)));
      }
      for (final v in l.extraVoice) {
        expect(keys, contains(v.key));
      }
    }
    expect(keys, containsAll(['common.success', 'shell.home', 'onb.welcome']));
  });
}
