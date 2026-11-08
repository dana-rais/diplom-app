import 'package:flutter_test/flutter_test.dart';
import 'package:kadam/app/audio_manifest.dart';
import 'package:kadam/app/modules.dart';
import 'package:kadam/core/app/app_services.dart';
import 'package:kadam/core/content/localized_text.dart';
import 'package:kadam/core/settings/app_settings.dart';

void main() {
  test('every manifest file path is exactly what VoiceService plays', () {
    final entries = buildAudioEntries(buildCatalog());
    for (final lang in AppLanguage.values) {
      final paths = {
        for (final e in entries)
          kAudioPathPattern
              .replaceAll('{lang}', lang.name)
              .replaceAll('{key}', e['key']! as String),
      };
      final s = AppServices.forTest(
        settings: AppSettings(language: lang),
        audioAssets: paths,
      );
      addTearDown(s.dispose);
      for (final e in entries) {
        final key = e['key']! as String;
        expect(s.voice.isAvailable(key), isTrue, reason: '${lang.name} $key');
      }
    }
  });

  test('with no audio files every voice key is unavailable', () {
    final s = AppServices.forTest(
      settings: const AppSettings(language: AppLanguage.kk),
    );
    addTearDown(s.dispose);
    for (final e in buildAudioEntries(buildCatalog())) {
      expect(s.voice.isAvailable(e['key']! as String), isFalse);
    }
  });
}
